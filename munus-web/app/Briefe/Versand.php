<?php

namespace App\Briefe;

use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Brieftext;
use App\Models\Mailversand;
use App\Models\Ressource;
use App\Online\Bestaetigungslink;
use App\Online\OnlineFehler;
use App\Online\Verbindung;
use App\Versand\Anschrift;
use App\Versand\Empfaenger;
use App\Versand\Empfaengerauswahl;
use App\Versand\Fuehrungszeugnisanforderung;
use App\Versand\Serienmail;
use Dompdf\Dompdf;
use Dompdf\Options;
use Illuminate\Support\Collection;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

/**
 * Ausgabe der Schreiben: als PDF (ein Brief je Seite, zum Drucken und für den Postweg) oder per
 * Mail mit dem Brief als PDF-Anhang. Auf Wunsch wird an der Anmeldung vermerkt, was verschickt
 * wurde (Teilnahmebestätigung, Elternbestätigung angefordert, Stornierung bestätigt).
 */
final class Versand
{
    /** @param  Collection<int, Anmeldung>  $anmeldungen */
    public static function pdf(Collection $anmeldungen, string $schluessel, Benutzer $benutzer): string
    {
        $briefe = $anmeldungen->map(fn (Anmeldung $a): Brief => Bestaetigung::erstellen($a, $schluessel, $benutzer))->values();
        $verband = Fuehrungszeugnisanforderung::verband();
        $optionen = new Options;
        $optionen->setDefaultFont('DejaVu Sans');
        $optionen->setIsRemoteEnabled(false);
        $optionen->setTempDir(sys_get_temp_dir());
        $pdf = new Dompdf($optionen);
        $pdf->loadHtml(view('versand.bestaetigung', [
            'briefe' => $briefe, 'verband' => $verband, 'verbandZeilen' => $verband ? Anschrift::zeilen($verband) : null,
            'benutzer' => $benutzer, 'unterschrift' => Fuehrungszeugnisanforderung::unterschrift($benutzer),
            'anschriften' => $briefe->map(fn (Brief $b): Empfaenger => Empfaengerauswahl::person($b->anmeldung->person))->all(),
        ])->render());
        $pdf->setPaper('A4');
        $pdf->render();

        return (string) $pdf->output();
    }

    /** @param  Collection<int, Anmeldung>  $anmeldungen */
    public static function dateiname(Collection $anmeldungen, string $schluessel): string
    {
        $erste = $anmeldungen->first();
        $zusatz = $anmeldungen->count() === 1 && $erste
            ? trim(($erste->person->vorname ?? '').' '.$erste->person->nachname).' '.$erste->id
            : $anmeldungen->count().' Anmeldungen';

        return Str::slug(Schreiben::bezeichnung($schluessel).' '.$zusatz, '-', 'de').'.pdf';
    }

    /** @param  Collection<int, Anmeldung>  $anmeldungen @return array{mit: Collection<int, Anmeldung>, ohne: Collection<int, Anmeldung>} */
    public static function nachMailadresse(Collection $anmeldungen): array
    {
        [$mit, $ohne] = $anmeldungen->partition(fn (Anmeldung $a): bool => filled(Empfaengerauswahl::person($a->person)->email));

        return ['mit' => $mit->values(), 'ohne' => $ohne->values()];
    }

    /**
     * Legt einen Mailversand an: je Anmeldung mit E-Mail-Adresse eine Mail mit dem Brief als PDF.
     *
     * @param  Collection<int, Anmeldung>  $anmeldungen
     */
    /**
     * Passende Bestätigung zu einer übernommenen Onlineanmeldung anlegen und gleich senden.
     * Liefert die Meldung für die Zusammenfassung.
     */
    public static function bestaetigungSenden(Anmeldung $anmeldung, Benutzer $benutzer): string
    {
        $anmeldung->load(['person', 'freizeit']);
        $schluessel = Schreiben::vorschlag($anmeldung);
        try {
            $versand = self::mailAnlegen(collect([$anmeldung]), $schluessel, $benutzer, true);
        } catch (ValidationException $v) {
            return 'Keine Mail verschickt: '.collect($v->errors())->flatten()->first();
        }
        $fehler = Serienmail::sofortSenden($versand);

        return $fehler === null
            ? Schreiben::bezeichnung($schluessel).' per Mail verschickt.'
            : Schreiben::bezeichnung($schluessel).' nicht verschickt: '.$fehler.' Im Versandprotokoll lässt sich die Mail erneut senden.';
    }

    public static function mailAnlegen(Collection $anmeldungen, string $schluessel, Benutzer $benutzer, bool $vermerken, bool $kopieGruppenleiter = false): Mailversand
    {
        $anmeldungen = self::nachMailadresse($anmeldungen)['mit'];
        if ($anmeldungen->isEmpty()) {
            throw ValidationException::withMessages(['anmeldungen' => 'Keine der ausgewählten Personen hat eine E-Mail-Adresse.']);
        }
        $vorlage = Brieftext::fuer($schluessel);
        $mailtext = $vorlage->mailtext;
        // Bestätigungslink (Stufe A4): nur mit eingerichteter Onlinekomponente, sonst entfällt er.
        $mitLink = Bestaetigungslink::verlangt($mailtext) && Verbindung::eingerichtet();
        if (! $mitLink) {
            $mailtext = Bestaetigungslink::entfernen($mailtext);
        }
        $links = [];
        $empfaenger = collect();
        $werte = [];
        $dateien = [];
        $kopien = [];
        foreach ($anmeldungen->unique('person_id') as $anmeldung) {
            $e = Empfaengerauswahl::person($anmeldung->person);
            if ($kopieGruppenleiter && ($leiter = self::gruppenleiterMail($anmeldung)) !== null) {
                $kopien[$e->schluessel()] = $leiter;
            }
            $brief = Bestaetigung::erstellen($anmeldung, $schluessel, $benutzer);
            $empfaenger->push($e);
            $werte[$e->schluessel()] = $brief->werte;
            if ($mitLink) {
                try {
                    $link = app(Bestaetigungslink::class)->werte($anmeldung, $vorlage->anrede);
                } catch (OnlineFehler $f) {
                    throw ValidationException::withMessages(['anmeldungen' => 'Der Bestätigungslink ließ sich nicht anlegen. '.$f->getMessage()]);
                }
                $werte[$e->schluessel()] += $link;
                $links[$e->schluessel()] = $link[Bestaetigungslink::PLATZHALTER_LINK];
            }
            $dateien[$e->schluessel()] = [['name' => self::dateiname(collect([$anmeldung]), $schluessel), 'mime' => 'application/pdf',
                'daten' => self::pdf(collect([$anmeldung]), $schluessel, $benutzer)]];
        }
        $freizeiten = $anmeldungen->pluck('freizeit_id')->unique();
        $kreis = Schreiben::bezeichnung($schluessel).': '.($empfaenger->count() === 1 ? $empfaenger->first()->name : $empfaenger->count().' Personen');
        $versand = Serienmail::versandAnlegen($empfaenger, $vorlage->betreff, $mailtext, [], $benutzer, $kreis,
            Mailversand::BESTAETIGUNG, $freizeiten->count() === 1 ? (int) $freizeiten->first() : null, $werte, $dateien, $kopien);
        foreach ($versand->empfaenger as $zeile) {
            if (isset($links[$zeile->empfaenger_typ.':'.$zeile->empfaenger_id])) {
                $zeile->update(['link' => $links[$zeile->empfaenger_typ.':'.$zeile->empfaenger_id]]);
            }
        }
        if ($vermerken) {
            $anmeldungen->each(fn (Anmeldung $a) => self::vermerken($a, $schluessel, false));
        }

        return $versand;
    }

    /** E-Mail-Adresse des Gruppenleiters (Person der Gruppe, in der die Anmeldung ist), falls vorhanden */
    public static function gruppenleiterMail(Anmeldung $anmeldung): ?string
    {
        $leiter = $anmeldung->ressourcen->firstWhere('kategorie', Ressource::KATEGORIE_GRUPPE)?->person;
        if ($leiter === null || $leiter->is($anmeldung->person)) {
            return null;
        }

        return Empfaengerauswahl::person($leiter)->email ?: null;
    }

    /** Vermerkt an der Anmeldung, dass das Schreiben verschickt wurde (Munus 1: beim Drucken oder Senden). */
    public static function vermerken(Anmeldung $anmeldung, string $schluessel, bool $perPost): void
    {
        $felder = match ($schluessel) {
            Schreiben::ANMELDUNG, Schreiben::MITARBEITER => ['teilnahmebestaetigung' => true, 'teilnahmebestaetigung_am' => today(),
                'teilnahmebestaetigung_per_post' => $perPost],
            Schreiben::ELTERN_ANFORDERN, Schreiben::ELTERN_MAHNEN => ['elternbestaetigung_angefordert_am' => today()],
            Schreiben::STORNIERUNG => $anmeldung->stornierung ? ['stornierung_bestaetigt_am' => today()] : [],
            Schreiben::ERINNERUNG, Schreiben::MAHNUNG => ['mahnstufe' => max((int) $anmeldung->mahnstufe, Schreiben::MAHNSTUFE[$schluessel]),
                'angemahnt_am' => today()],
            default => [],
        };
        if ($felder !== []) {
            $anmeldung->update($felder);
        }
    }

    /** Schreiben mit Vermerk an der Anmeldung */
    public static function vermerkt(string $schluessel): bool
    {
        return in_array($schluessel, [Schreiben::ANMELDUNG, Schreiben::MITARBEITER, Schreiben::ELTERN_ANFORDERN,
            Schreiben::ELTERN_MAHNEN, Schreiben::STORNIERUNG, Schreiben::ERINNERUNG, Schreiben::MAHNUNG], true);
    }
}

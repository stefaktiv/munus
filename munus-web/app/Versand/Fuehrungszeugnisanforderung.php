<?php

namespace App\Versand;

use App\Models\Benutzer;
use App\Models\Einstellung;
use App\Models\Fuehrungszeugnis;
use App\Models\Mailversand;
use App\Models\MailversandEmpfaenger;
use App\Models\Person;
use App\Models\Verband;
use Dompdf\Dompdf;
use Dompdf\Options;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

/**
 * Führungszeugnis per Mail anfordern (Munus 1: Bericht 304 mit Mailtext). Jede Person erhält
 * eine Mail mit einem persönlichen PDF: Anschreiben mit dem Ablauf und die Bescheinigung für die
 * kostenfreie Beantragung bei der Meldebehörde. Wer schon ein gültiges Führungszeugnis hat, das
 * bald abläuft, erhält den Hinweis, rechtzeitig ein neues zu beantragen.
 *
 * Verband ist der Absender-Verband aus den Einstellungen; unterschrieben wird mit Name, Funktion
 * und (falls hinterlegt) der Unterschrift des Benutzers.
 */
class Fuehrungszeugnisanforderung
{
    public const BETREFF = 'Anforderung eines erweiterten Führungszeugnisses';

    public const TEXT = "{Anrede},\n\n{Absatz}\n\n"
        ."Alle Einzelheiten und eine Bescheinigung, mit der Du das erweiterte Führungszeugnis kostenfrei beantragen kannst, findest Du im Anhang.\n\n"
        .'Viele Grüße';

    public static function verband(): ?Verband
    {
        return Verband::query()->find(Einstellung::wert(Druck::EINSTELLUNG_ABSENDER));
    }

    /** Das jüngste noch gültige Führungszeugnis ohne eingetragene Verurteilung */
    public static function letztes(Person $person): ?Fuehrungszeugnis
    {
        return $person->fuehrungszeugnisse()->get()
            ->first(fn (Fuehrungszeugnis $f): bool => ! in_array($f->stand(), ['abgelaufen', 'gesperrt'], true));
    }

    /** Erster Absatz der Mail, je nachdem, ob schon ein gültiges Führungszeugnis vorliegt */
    public static function absatz(Person $person): string
    {
        $verband = self::verband()?->name ?? config('app.name');
        $letztes = self::letztes($person);

        return $letztes
            ? 'vielen Dank für Deine Mitarbeit! Du hast uns schon ein erweitertes Führungszeugnis vorgelegt (ausgestellt am '
                .$letztes->ausgestellt_am->format('d.m.Y').'). Es gilt noch für alle Veranstaltungen bis '.$letztes->gueltigBis()->format('d.m.Y')
                .'. Da es danach abläuft, ist es sinnvoll, dass Du schon jetzt ein neues für die Mitarbeit bei künftigen Veranstaltungen beantragst.'
            : 'für Deine Mitarbeit im '.$verband.' benötigen wir von Dir ein erweitertes Führungszeugnis.';
    }

    /** Anschreiben mit Bescheinigung als PDF */
    public static function pdf(Person $person, Benutzer $benutzer): string
    {
        $verband = self::verband();
        $empfaenger = Empfaengerauswahl::person($person);
        $optionen = new Options;
        $optionen->setDefaultFont('DejaVu Sans');
        $optionen->setIsRemoteEnabled(false);
        $optionen->setTempDir(sys_get_temp_dir());
        $pdf = new Dompdf($optionen);
        $pdf->loadHtml(view('versand.fuehrungszeugnis', [
            'person' => $person, 'benutzer' => $benutzer, 'verband' => $verband,
            'verbandZeilen' => $verband ? Anschrift::zeilen($verband) : null,
            'personZeilen' => $empfaenger->anschrift, 'name' => trim(($person->vorname ?? '').' '.$person->nachname),
            'anrede' => $empfaenger->anrede(), 'letztes' => self::letztes($person),
            'briefanrede' => match ($person->geschlecht) {
                Person::GESCHLECHT_MAENNLICH => 'Herr ', Person::GESCHLECHT_WEIBLICH => 'Frau ', default => '',
            },
            'unterschrift' => self::unterschrift($benutzer),
        ])->render());
        $pdf->setPaper('A4');
        $pdf->render();

        return (string) $pdf->output();
    }

    /** Unterschrift als data-URL, nur PNG oder JPEG */
    public static function unterschrift(Benutzer $benutzer): ?string
    {
        $bild = $benutzer->unterschrift;

        return is_string($bild) && preg_match('#^data:image/(png|jpeg);base64,[A-Za-z0-9+/=]+$#', $bild) ? $bild : null;
    }

    public static function dateiname(Person $person): string
    {
        return Str::slug('Fuehrungszeugnis '.$person->vorname.' '.$person->nachname, '-', 'de').'.pdf';
    }

    /** @param  Collection<int, Person>  $personen @return Collection<int, Empfaenger> */
    public static function empfaenger(Collection $personen): Collection
    {
        return $personen->map(fn (Person $p): Empfaenger => Empfaengerauswahl::person($p))->values();
    }

    /**
     * Legt den Versand an: eine Mail je Person mit E-Mail-Adresse, mit persönlichem PDF.
     *
     * @param  Collection<int, Person>  $personen
     */
    public static function anlegen(Collection $personen, Benutzer $benutzer): Mailversand
    {
        $empfaenger = Serienmail::mitMailadresse(self::empfaenger($personen));
        if ($empfaenger->isEmpty()) {
            throw ValidationException::withMessages(['personen' => 'Keine der ausgewählten Personen hat eine E-Mail-Adresse.']);
        }
        $nachId = $personen->keyBy('id');
        $werte = [];
        $dateien = [];
        foreach ($empfaenger as $e) {
            $person = $nachId[$e->id];
            $werte[$e->schluessel()] = ['Absatz' => self::absatz($person)];
            $dateien[$e->schluessel()] = [['name' => self::dateiname($person), 'mime' => 'application/pdf', 'daten' => self::pdf($person, $benutzer)]];
        }
        $kreis = $empfaenger->count() === 1 ? 'Führungszeugnis: '.$empfaenger->first()->name : 'Führungszeugnis: '.$empfaenger->count().' Personen';

        return Serienmail::versandAnlegen($empfaenger, self::BETREFF, self::TEXT, [], $benutzer, $kreis,
            Mailversand::FUEHRUNGSZEUGNIS, null, $werte, $dateien);
    }

    /**
     * Wann wurde zuletzt ein Führungszeugnis per Mail angefordert (gesendet)?
     *
     * @param  list<int>  $personIds
     * @return array<int, Carbon>
     */
    public static function zuletztAngefordert(array $personIds): array
    {
        if ($personIds === []) {
            return [];
        }

        return MailversandEmpfaenger::query()
            ->join('mailversaende', 'mailversaende.id', '=', 'mailversand_empfaenger.mailversand_id')
            ->where('mailversaende.anlass', Mailversand::FUEHRUNGSZEUGNIS)
            ->where('mailversand_empfaenger.empfaenger_typ', 'person')
            ->whereIn('mailversand_empfaenger.empfaenger_id', $personIds)
            ->where('mailversand_empfaenger.stand', MailversandEmpfaenger::GESENDET)
            ->groupBy('mailversand_empfaenger.empfaenger_id')
            ->selectRaw('mailversand_empfaenger.empfaenger_id as person_id, max(mailversand_empfaenger.gesendet_am) as zuletzt')
            ->toBase()->get()
            ->mapWithKeys(fn ($z): array => [(int) $z->person_id => Carbon::parse($z->zuletzt)])->all();
    }

    /** Für die Anzeige, z. B. „03.12.2026“ */
    public static function zuletztText(int $personId): ?string
    {
        return (self::zuletztAngefordert([$personId])[$personId] ?? null)?->format('d.m.Y');
    }
}

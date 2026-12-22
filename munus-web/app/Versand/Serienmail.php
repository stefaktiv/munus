<?php

namespace App\Versand;

use App\Mail\SerienmailNachricht;
use App\Models\Benutzer;
use App\Models\Einstellung;
use App\Models\Mailversand;
use App\Models\MailversandEmpfaenger;
use App\Models\Verband;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Throwable;

/**
 * Serienmail (Munus 1: Newsletter-Modul). Immer Einzelversand, nie BCC. Ohne Cron: Die geöffnete
 * Seite schickt die Mails paketweise (paket()); was liegen bleibt, lässt sich im Protokoll
 * fortsetzen. In der Testumgebung leitet MAIL_UMLEITUNG alle Mails an eine Adresse um.
 */
class Serienmail
{
    public const PLATZHALTER = ['Anrede', 'Vorname', 'Nachname', 'Name', 'Freizeit'];

    public const PAKET = 20;

    /** Höchstgröße aller Anhänge zusammen in Byte */
    public const ANHAENGE_MAX = 10 * 1024 * 1024;

    /** Text und Anhänge bleiben so viele Monate im Protokoll */
    public const AUFBEWAHRUNG_MONATE = 12;

    /** Anhänge mit Personenlisten (Mails aus der Freizeit) bleiben nur so viele Monate */
    public const AUFBEWAHRUNG_LISTEN_MONATE = 3;

    /** Absendername (Absender-Verband, sonst Name der Anwendung) und -adresse (SMTP-Konto aus der .env) @return array{string, string} */
    public static function absender(): array
    {
        $verband = Verband::query()->find(Einstellung::wert(Druck::EINSTELLUNG_ABSENDER));

        return [$verband?->name ?? (string) config('mail.from.name'), (string) config('mail.from.address')];
    }

    /**
     * Legt den Versand mit allen Empfängern an, die eine E-Mail-Adresse haben (jede Adresse einmal).
     *
     * @param  array<string, mixed>  $auswahl  Daten der Empfängerauswahl
     * @param  list<array{name: string, mime: string, daten: string}>  $dateien
     */
    public static function anlegen(array $auswahl, string $betreff, string $text, array $dateien, Benutzer $benutzer): Mailversand
    {
        self::pruefen($betreff, $text, $dateien);

        return self::versandAnlegen(Empfaengerauswahl::empfaenger($auswahl), $betreff, $text, $dateien, $benutzer,
            Empfaengerauswahl::beschreibung($auswahl), newsletter: Empfaengerauswahl::istNewsletter($auswahl));
    }

    /**
     * Legt einen Versand an: nur Empfänger mit E-Mail-Adresse, jede Adresse einmal. Zusätzliche
     * Platzhalter und Anhänge je Empfänger gehen über den Schlüssel des Empfängers (typ:id).
     *
     * @param  Collection<int, Empfaenger>  $empfaenger
     * @param  list<array{name: string, mime: string, daten: string}>  $dateien
     * @param  array<string, array<string, string|null>>  $zusatzwerte
     * @param  array<string, list<array{name: string, mime: string, daten: string}>>  $einzeldateien
     */
    public static function versandAnlegen(Collection $empfaenger, string $betreff, string $text, array $dateien, Benutzer $benutzer,
        string $kreis, string $anlass = Mailversand::SERIENMAIL, ?int $freizeitId = null, array $zusatzwerte = [], array $einzeldateien = [],
        array $kopien = [], bool $newsletter = false): Mailversand
    {
        $empfaenger = self::mitMailadresse($empfaenger);
        if ($empfaenger->isEmpty()) {
            throw ValidationException::withMessages(['kreis' => 'Keiner der ausgewählten Empfänger hat eine E-Mail-Adresse.']);
        }
        [$name, $adresse] = self::absender();

        return DB::transaction(function () use ($betreff, $text, $dateien, $benutzer, $kreis, $anlass, $freizeitId, $zusatzwerte, $einzeldateien, $kopien, $empfaenger, $name, $adresse, $newsletter): Mailversand {
            $versand = Mailversand::query()->create(['benutzer_id' => $benutzer->id, 'anlass' => $anlass, 'newsletter' => $newsletter, 'freizeit_id' => $freizeitId,
                'betreff' => $betreff, 'text' => $text, 'signatur' => $benutzer->signatur, 'empfaengerkreis' => mb_substr($kreis, 0, 250),
                'absender_name' => $name, 'absender_adresse' => $adresse, 'antwort_adresse' => $benutzer->emailadresse]);
            foreach ($empfaenger as $e) {
                $zeile = $versand->empfaenger()->create(['empfaenger_typ' => $e->typ, 'empfaenger_id' => $e->id, 'name' => $e->name,
                    'adresse' => $e->email, 'kopie_an' => $kopien[$e->schluessel()] ?? null, 'platzhalter' => [...$e->platzhalter(), ...($zusatzwerte[$e->schluessel()] ?? [])],
                    'stand' => MailversandEmpfaenger::WARTEND]);
                foreach ($einzeldateien[$e->schluessel()] ?? [] as $d) {
                    self::anhangAnlegen($versand, $d, $zeile->id);
                }
            }
            foreach ($dateien as $d) {
                self::anhangAnlegen($versand, $d);
            }

            return $versand;
        });
    }

    /** @param  array{name: string, mime: string, daten: string}  $datei */
    private static function anhangAnlegen(Mailversand $versand, array $datei, ?int $empfaengerId = null): void
    {
        $versand->anhaenge()->create(['mailversand_empfaenger_id' => $empfaengerId, 'name' => $datei['name'], 'mime' => $datei['mime'],
            'groesse' => strlen($datei['daten']), 'inhalt' => base64_encode($datei['daten'])]);
    }

    /** Empfänger mit E-Mail-Adresse, jede Adresse einmal (ohne Groß-/Kleinschreibung). @param  Collection<int, Empfaenger>  $empfaenger @return Collection<int, Empfaenger> */
    public static function mitMailadresse(Collection $empfaenger): Collection
    {
        return $empfaenger->filter(fn (Empfaenger $e) => filled($e->email))
            ->unique(fn (Empfaenger $e) => mb_strtolower((string) $e->email))->values();
    }

    /** @param  list<array{name: string, mime: string, daten: string}>  $dateien */
    public static function pruefen(string $betreff, string $text, array $dateien): void
    {
        if (blank($betreff) || blank($text)) {
            throw ValidationException::withMessages(['betreff' => 'Bitte Betreff und Text eingeben.']);
        }
        if (array_sum(array_map(fn (array $d): int => strlen($d['daten']), $dateien)) > self::ANHAENGE_MAX) {
            throw ValidationException::withMessages(['anhaenge' => 'Die Anhänge sind zusammen größer als 10 MB.']);
        }
    }

    /** Ersetzt {Platzhalter} (die üblichen und zusätzliche je Empfänger); im HTML maskiert. @param  array<string, string|null>  $werte */
    public static function ersetzen(string $text, array $werte, bool $html): string
    {
        foreach ([...array_fill_keys(self::PLATZHALTER, null), ...$werte] as $p => $wert) {
            $wert = (string) $wert;
            // Links (z. B. Bestätigungs- oder Rückmeldelink) sind im HTML anklickbar.
            $ersatz = ! $html ? $wert : (preg_match('#^https?://\S+$#', $wert) ? '<a href="'.e($wert).'">'.e($wert).'</a>' : e($wert));
            $text = str_replace('{'.$p.'}', $ersatz, $text);
        }

        return $text;
    }

    /**
     * Betreff, HTML und Text für einen Empfänger. Bei Newslettern ($abmelden = E-Mail-Adresse des
     * Empfängers) folgt der Hinweis mit dem Abmeldelink.
     *
     * @param  array<string, string|null>  $werte
     * @return array{string, string, string}
     */
    public static function inhalt(string $betreff, string $text, ?string $signatur, array $werte, ?string $abmelden = null): array
    {
        $html = self::ersetzen(self::html($text), $werte, true);
        $klartext = self::ersetzen($text, $werte, false);
        if (filled($signatur)) {
            $html .= '<p style="color:#4b5563">-- <br>'.nl2br(e($signatur)).'</p>';
            $klartext .= "\n\n-- \n".$signatur;
        }
        if (filled($abmelden)) {
            [$fussHtml, $fussText] = Abmeldung::fuss((string) $abmelden, self::absender()[0]);
            $html .= $fussHtml;
            $klartext .= $fussText;
        }

        return [self::ersetzen($betreff, $werte, false), $html, $klartext];
    }

    /** Markdown nach HTML; HTML im Text wird maskiert, einfache Zeilenumbrüche bleiben erhalten. */
    public static function html(string $text): string
    {
        return Str::markdown($text, ['html_input' => 'escape', 'allow_unsafe_links' => false, 'renderer' => ['soft_break' => "<br>\n"]]);
    }

    public static function umleitung(): ?string
    {
        $adresse = config('munus.mail_umleitung');

        return filled($adresse) ? (string) $adresse : null;
    }

    /**
     * Sendet eine Mail, auf Wunsch mit Kopie (CC). Mit Umleitung geht sie nur an die
     * Umleitungsadresse; der Betreff nennt dann den eigentlichen Empfänger und die Kopie.
     */
    public static function senden(string $an, SerienmailNachricht $nachricht, ?string $kopie = null): void
    {
        if ($umleitung = self::umleitung()) {
            $nachricht->betreffzeile = '[Test, an '.$an.($kopie ? ', Kopie an '.$kopie : '').'] '.$nachricht->betreffzeile;
            $an = $umleitung;
            $kopie = null;
        }
        $mail = Mail::to($an);
        if (filled($kopie) && mb_strtolower((string) $kopie) !== mb_strtolower($an)) {
            $mail->cc($kopie);
        }
        $mail->send($nachricht);
    }

    /** Sendet das nächste Paket; liefert die Zahl der bearbeiteten Empfänger (0 = fertig). */
    public static function paket(Mailversand $versand, int $anzahl = self::PAKET): int
    {
        $ids = DB::transaction(function () use ($versand, $anzahl): array {
            $ids = $versand->empfaenger()->where(fn ($q) => $q->where('stand', MailversandEmpfaenger::WARTEND)
                ->orWhere(fn ($q) => $q->where('stand', MailversandEmpfaenger::IN_ARBEIT)->where('geaendert_am', '<', now()->subMinutes(5))))
                ->orderBy('id')->limit($anzahl)->lockForUpdate()->pluck('id')->all();
            MailversandEmpfaenger::query()->whereKey($ids)->update(['stand' => MailversandEmpfaenger::IN_ARBEIT, 'geaendert_am' => now()]);

            return $ids;
        });
        if ($ids === []) {
            return 0;
        }
        $anhaenge = $versand->anhaenge()->get();
        $datei = fn ($a): array => ['name' => $a->name, 'mime' => $a->mime, 'daten' => (string) $a->daten()];
        $dateien = $anhaenge->whereNull('mailversand_empfaenger_id')->map($datei)->values()->all();
        foreach (MailversandEmpfaenger::query()->whereKey($ids)->orderBy('id')->get() as $empfaenger) {
            /** @var MailversandEmpfaenger $empfaenger */
            $eigene = $anhaenge->where('mailversand_empfaenger_id', $empfaenger->id)->map($datei)->values()->all();
            $abmelden = $versand->newsletter ? $empfaenger->adresse : null;
            [$betreff, $html, $klartext] = self::inhalt($versand->betreff, (string) $versand->text, $versand->signatur, $empfaenger->platzhalter ?? [], $abmelden);
            try {
                self::senden($empfaenger->adresse, new SerienmailNachricht($betreff, $html, $klartext,
                    $versand->absender_name, $versand->absender_adresse, $versand->antwort_adresse, [...$eigene, ...$dateien],
                    $abmelden !== null ? Abmeldung::link($abmelden) : null), $empfaenger->kopie_an);
                $empfaenger->update(['stand' => MailversandEmpfaenger::GESENDET, 'gesendet_am' => now(), 'fehler' => null]);
            } catch (Throwable $fehler) {
                $empfaenger->update(['stand' => MailversandEmpfaenger::FEHLER, 'fehler' => mb_substr($fehler->getMessage(), 0, 1000)]);
            }
        }

        return count($ids);
    }

    /**
     * Sendet einen kleinen Versand sofort ganz (z. B. eine Bestätigung). Liefert null, wenn alles
     * hinausging, sonst die erste Fehlermeldung.
     */
    public static function sofortSenden(Mailversand $versand): ?string
    {
        while (self::paket($versand) > 0) {
            // weiter, bis alle Empfänger bearbeitet sind
        }
        $fehler = $versand->empfaenger()->where('stand', MailversandEmpfaenger::FEHLER)->orderBy('id')->first();

        return $fehler === null ? null : ($fehler->fehler ?: 'Unbekannter Fehler');
    }

    /** Fehlgeschlagene Empfänger wieder auf „wartet“ setzen. */
    public static function erneut(Mailversand $versand): int
    {
        if ($versand->inhalt_geloescht_am !== null || $versand->anhaenge()->whereNull('inhalt')->exists()) {
            throw ValidationException::withMessages(['versand' => 'Text oder Anhänge dieses Versands sind schon gelöscht.']);
        }

        return $versand->empfaenger()->where('stand', MailversandEmpfaenger::FEHLER)->update(['stand' => MailversandEmpfaenger::WARTEND, 'fehler' => null]);
    }

    /**
     * Testmail an den Benutzer selbst, mit den Werten des ersten Empfängers.
     *
     * @param  list<array{name: string, mime: string, daten: string}>  $dateien
     */
    public static function testmail(string $betreff, string $text, array $dateien, ?Empfaenger $beispiel, Benutzer $benutzer, bool $newsletter = false): void
    {
        self::pruefen($betreff, $text, $dateien);
        [$name, $adresse] = self::absender();
        // Der Abmeldelink gilt für den Benutzer selbst: Ein Klick zum Ausprobieren sperrt so nicht den ersten Empfänger.
        [$b, $html, $klartext] = self::inhalt($betreff, $text, $benutzer->signatur, $beispiel?->platzhalter() ?? [],
            $newsletter ? $benutzer->emailadresse : null);
        self::senden($benutzer->emailadresse, new SerienmailNachricht('[Testmail] '.$b, $html, $klartext, $name, $adresse, $benutzer->emailadresse, $dateien));
    }

    /**
     * Löscht Text, Signatur und Anhänge von Versänden, die älter als ein Jahr sind, und die
     * Anhänge (Personenlisten) von Mails aus der Freizeit nach drei Monaten. Liefert die Zahl der
     * Versände, deren Text gelöscht wurde.
     */
    public static function aufraeumen(): int
    {
        Mailversand::query()->where('anlass', Mailversand::FREIZEIT)->where('angelegt_am', '<', now()->subMonths(self::AUFBEWAHRUNG_LISTEN_MONATE))
            ->each(fn (Mailversand $versand) => $versand->anhaenge()->whereNotNull('inhalt')->update(['inhalt' => null]));

        $alt = Mailversand::query()->whereNull('inhalt_geloescht_am')->where('angelegt_am', '<', now()->subMonths(self::AUFBEWAHRUNG_MONATE))->get();
        foreach ($alt as $versand) {
            DB::transaction(function () use ($versand): void {
                $versand->anhaenge()->update(['inhalt' => null]);
                $versand->forceFill(['text' => null, 'signatur' => null, 'inhalt_geloescht_am' => now()])->save();
            });
        }

        return $alt->count();
    }
}

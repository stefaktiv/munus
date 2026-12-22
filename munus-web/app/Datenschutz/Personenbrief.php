<?php

namespace App\Datenschutz;

use App\Briefe\Bestaetigung;
use App\Briefe\Schreiben;
use App\Models\Benutzer;
use App\Models\Brieftext;
use App\Models\Mailversand;
use App\Models\Person;
use App\Models\Protokolleintrag;
use App\Versand\Anschrift;
use App\Versand\Empfaengerauswahl;
use App\Versand\Fuehrungszeugnisanforderung;
use App\Versand\Serienmail;
use Dompdf\Dompdf;
use Dompdf\Options;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

/**
 * Schreiben an eine Person ohne Bezug zu einer Anmeldung: Infoschreiben vor der Aussonderung
 * (Munus 1: Bericht 307) und Anschreiben der Datenauskunft (Bericht 308). Die Texte stehen unter
 * „Brieftexte“. Ausgabe als PDF oder per Mail mit dem PDF als Anhang; jede Ausgabe wird im
 * Protokoll der Person vermerkt.
 */
final class Personenbrief
{
    /** Frist im Infoschreiben, bis zu der die Person widersprechen kann */
    public const FRIST_MONATE = 2;

    /**
     * Platzhalter und Absätze eines Schreibens.
     *
     * @return array{betreff: string, anrede: string, absaetze: list<string>, werte: array<string, string>}
     */
    public static function erstellen(Person $person, string $schluessel, ?Benutzer $benutzer): array
    {
        $vorlage = Brieftext::fuer($schluessel);
        $werte = self::werte($person, $schluessel, $vorlage->anrede, $benutzer);
        $absaetze = [];
        foreach (preg_split('/\n\s*\n/', str_replace("\r", '', Bestaetigung::ersetzen($vorlage->text, $werte))) as $absatz) {
            if (trim($absatz) !== '') {
                $absaetze[] = trim($absatz);
            }
        }

        return ['betreff' => Bestaetigung::ersetzen($vorlage->betreff, $werte), 'anrede' => $werte['Anrede'], 'absaetze' => $absaetze, 'werte' => $werte];
    }

    /** @return array<string, string> */
    public static function werte(Person $person, string $schluessel, string $anrede, ?Benutzer $benutzer): array
    {
        $vorname = $person->rufname ?: $person->vorname;
        $briefanrede = $anrede === 'sie'
            ? match ($person->geschlecht) {
                Person::GESCHLECHT_MAENNLICH => 'Sehr geehrter Herr '.$person->nachname,
                Person::GESCHLECHT_WEIBLICH => 'Sehr geehrte Frau '.$person->nachname,
                default => 'Guten Tag '.trim(($person->vorname ?? '').' '.$person->nachname),
            }
        : Empfaengerauswahl::person($person)->anrede();

        return [
            'Anrede' => $briefanrede,
            'Vorname' => (string) $vorname,
            'Nachname' => (string) $person->nachname,
            'Name' => trim($vorname.' '.$person->nachname),
            'Verband' => (string) (Fuehrungszeugnisanforderung::verband()?->name ?? config('app.name')),
            'Benutzer' => (string) $benutzer?->name(),
            'Schreiben' => Schreiben::PERSONENSCHREIBEN[$schluessel][2] ?? Schreiben::bezeichnung($schluessel),
            'Frist' => today()->addMonthsNoOverflow(self::FRIST_MONATE)->format('d.m.Y'),
            'Datum' => today()->format('d.m.Y'),
        ];
    }

    /**
     * PDF mit einem Schreiben je Person; bei der Datenauskunft folgen die gespeicherten Daten.
     *
     * @param  Collection<int, Person>  $personen
     */
    public static function pdf(Collection $personen, string $schluessel, Benutzer $benutzer, bool $vermerken = true): string
    {
        $verband = Fuehrungszeugnisanforderung::verband();
        $briefe = $personen->map(fn (Person $p): array => [
            ...self::erstellen($p, $schluessel, $benutzer),
            'empfaenger' => Empfaengerauswahl::person($p),
            'auskunft' => $schluessel === Schreiben::AUSKUNFT ? Datenauskunft::abschnitte($p) : null,
        ])->values()->all();
        $optionen = new Options;
        $optionen->setDefaultFont('DejaVu Sans');
        $optionen->setIsRemoteEnabled(false);
        $optionen->setTempDir(sys_get_temp_dir());
        $pdf = new Dompdf($optionen);
        $pdf->loadHtml(view('datenschutz.brief', [
            'briefe' => $briefe, 'verband' => $verband, 'verbandZeilen' => $verband ? Anschrift::zeilen($verband) : null,
            'benutzer' => $benutzer, 'unterschrift' => Fuehrungszeugnisanforderung::unterschrift($benutzer),
        ])->render());
        $pdf->setPaper('A4');
        $pdf->render();
        if ($vermerken) {
            $personen->each(fn (Person $p) => self::vermerken($p, $schluessel, 'als PDF'));
        }

        return (string) $pdf->output();
    }

    /** @param  Collection<int, Person>  $personen */
    public static function dateiname(Collection $personen, string $schluessel): string
    {
        $erste = $personen->first();
        $zusatz = $personen->count() === 1 && $erste ? trim(($erste->vorname ?? '').' '.$erste->nachname) : $personen->count().' Personen';

        return Str::slug(Schreiben::bezeichnung($schluessel).' '.$zusatz, '-', 'de').'.pdf';
    }

    /**
     * Je Person mit E-Mail-Adresse eine Mail mit dem Schreiben als PDF.
     *
     * @param  Collection<int, Person>  $personen
     */
    public static function mailAnlegen(Collection $personen, string $schluessel, Benutzer $benutzer): Mailversand
    {
        $vorlage = Brieftext::fuer($schluessel);
        $empfaenger = collect();
        $werte = [];
        $dateien = [];
        foreach ($personen as $person) {
            $e = Empfaengerauswahl::person($person);
            if (blank($e->email)) {
                continue;
            }
            $empfaenger->push($e);
            $werte[$e->schluessel()] = self::werte($person, $schluessel, $vorlage->anrede, $benutzer);
            $dateien[$e->schluessel()] = [['name' => self::dateiname(collect([$person]), $schluessel), 'mime' => 'application/pdf',
                'daten' => self::pdf(collect([$person]), $schluessel, $benutzer, false)]];
        }
        if ($empfaenger->isEmpty()) {
            throw ValidationException::withMessages(['personen' => 'Keine der ausgewählten Personen hat eine E-Mail-Adresse.']);
        }
        $kreis = Schreiben::bezeichnung($schluessel).': '.($empfaenger->count() === 1 ? $empfaenger->first()->name : $empfaenger->count().' Personen');
        $versand = Serienmail::versandAnlegen($empfaenger, $vorlage->betreff, $vorlage->mailtext, [], $benutzer, $kreis,
            Mailversand::DATENSCHUTZ, null, $werte, $dateien);
        $mitMail = $empfaenger->pluck('id')->all();
        $personen->filter(fn (Person $p): bool => in_array($p->id, $mitMail, true))->each(fn (Person $p) => self::vermerken($p, $schluessel, 'per Mail'));

        return $versand;
    }

    /** Vermerkt die Ausgabe im Protokoll der Person (ohne Inhalte). */
    public static function vermerken(Person $person, string $schluessel, string $wie): void
    {
        Protokolleintrag::query()->create([
            'zeitpunkt' => now(), 'benutzer_id' => Auth::id(), 'aktion' => Protokolleintrag::AUSGEGEBEN,
            'tabelle' => 'personen', 'datensatz_id' => $person->id, 'aenderungen' => null,
            'hinweis' => Schreiben::bezeichnung($schluessel).' '.$wie,
        ]);
    }

    /** Wann wurde das Schreiben zuletzt ausgegeben? @param  list<int>  $personIds @return array<int, string> */
    public static function zuletzt(array $personIds, string $schluessel): array
    {
        return Protokolleintrag::query()->where('tabelle', 'personen')->where('aktion', Protokolleintrag::AUSGEGEBEN)
            ->whereIn('datensatz_id', $personIds)->where('hinweis', 'like', Schreiben::bezeichnung($schluessel).'%')
            ->groupBy('datensatz_id')->selectRaw('datensatz_id, max(zeitpunkt) as zuletzt')->toBase()->get()
            ->mapWithKeys(fn ($z): array => [(int) $z->datensatz_id => Carbon::parse($z->zuletzt)->format('d.m.Y')])->all();
    }
}

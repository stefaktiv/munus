<?php

namespace App\Listen;

use App\Models\Anmeldung;
use App\Models\Person;
use App\Models\PersonBeziehung;
use App\Models\Rufnummer;
use Illuminate\Support\Collection;

/**
 * Neu in Munus 2: Notfallkontakte für die Leitung der Freizeit. Je angemeldeter Person die
 * eigenen Rufnummern; bei Minderjährigen (Alter bei Beginn) die Eltern, Pflege- und
 * Adoptiveltern, bei Volljährigen Ehe- und Lebenspartner aus den Beziehungen, jeweils mit
 * Rufnummern.
 */
class Notfallkontakte extends Freizeitliste
{
    /** Beziehungen „Die Bezugsperson ist … der Person“: Vater/Mutter, Pflege- und Adoptiveltern */
    public const ELTERN = [201, 211, 212];

    /** Ehemann/Ehefrau, Verlobter/Verlobte, Partner/Partnerin */
    public const PARTNER = [303, 304, 305];

    public static function nummer(): ?int
    {
        return null;
    }

    public static function titel(): string
    {
        return 'Notfallkontakte';
    }

    public static function gruppe(): string
    {
        return 'weitere';
    }

    public function vertraulich(): bool
    {
        return true;
    }

    public function fussnote(): ?string
    {
        return 'Vertraulich: nur für die Leitung der Freizeit. Nach der Freizeit vernichten bzw. löschen. '
            .'Kontakte stammen aus den Beziehungen der Person (Eltern bei Minderjährigen, sonst Ehe- und Lebenspartner).';
    }

    public function datensaetze(): array
    {
        return $this->sortieren($this->alleAnmeldungen()->map(function (Anmeldung $a): array {
            $d = $this->personendaten($a);
            $alter = $d['Alter'];
            $minderjaehrig = $alter !== null && $alter < 18;

            return $d + [
                'Als' => trim($d['Status'].($d['Aufgaben'] ? ' ('.$d['Aufgaben'].')' : '')),
                'Eigene Rufnummern' => self::rufnummern($a->person),
                'Notfallkontakte' => self::kontakte($a->person, $minderjaehrig ? self::ELTERN : self::PARTNER),
                'Minderjährig' => $minderjaehrig ? 'ja' : null,
            ];
        })->all());
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname', 1700, 'Nachname'),
            new Spalte('Vorname', 1400, 'Vorname'),
            new Spalte('Alter', 600, 'Alter', 'rechts'),
            new Spalte('Als', 1800, 'Als'),
            new Spalte('Eigene Rufnummern', 2800, 'Eigene Rufnummern'),
            new Spalte('Notfallkontakte', 5200, 'Notfallkontakte'),
        ];
    }

    public function querformat(): bool
    {
        return true;
    }

    /** Aktuelle Rufnummern ohne Fax, je Zeile eine, z. B. „(07777) 123456 (mobil)“. */
    public static function rufnummern(Person $person): ?string
    {
        $nummern = $person->rufnummern()->wherePivot('inaktuell', false)->where('rufnummern.aktuell', true)
            ->where('rufnummern.fax', false)->orderBy('rufnummern.id')->get()
            ->map(function (Rufnummer $r): string {
                $art = implode(', ', array_keys(array_filter(['mobil' => $r->mobil, 'privat' => $r->privat, 'dienstlich' => $r->dienstlich])));

                return trim(Kontaktangaben::telefon($r).($art !== '' ? " ({$art})" : ''));
            })->unique()->values();

        return $nummern->isEmpty() ? null : $nummern->implode("\n");
    }

    /**
     * Kontakte aus den Beziehungen mit ihren Rufnummern, je Kontakt eine Zeile, z. B.
     * „Vater/Mutter: Erika Muster, (07777) 123456 (mobil)“.
     *
     * @param  list<int>  $beziehungen
     */
    public static function kontakte(Person $person, array $beziehungen): ?string
    {
        /** @var Collection<int, PersonBeziehung> $treffer */
        $treffer = PersonBeziehung::query()->where('person_id', $person->id)->whereIn('beziehung', $beziehungen)
            ->where('inaktuell', false)->with('bezugsperson')->orderBy('beziehung')->orderBy('id')->get()
            ->filter(fn (PersonBeziehung $b): bool => $b->bezugsperson !== null && ! $b->bezugsperson->trashed());
        $zeilen = $treffer->map(function (PersonBeziehung $b): string {
            $kontakt = $b->bezugsperson;
            $nummern = self::rufnummern($kontakt);

            return $b->bezeichnung().': '.trim($kontakt->vorname.' '.$kontakt->nachname)
                .', '.($nummern !== null ? str_replace("\n", '; ', $nummern) : 'keine Rufnummer');
        });

        return $zeilen->isEmpty() ? null : $zeilen->implode("\n");
    }

    /** Minderjährige ohne Kontakt hervorheben. @param  array<string, mixed>  $datensatz */
    public function farbe(array $datensatz): ?string
    {
        return $datensatz['Minderjährig'] === 'ja' && $datensatz['Notfallkontakte'] === null ? self::ROT : null;
    }
}

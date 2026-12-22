<?php

namespace App\Listen\Uebersicht;

use App\Listen\Kontaktangaben;
use App\Listen\Spalte;
use App\Models\Benutzer;
use App\Models\Gemeinde;
use App\Models\Katalogwert;
use App\Models\PersonGemeindeAufgabe;

/**
 * Munus 1: Berichte 120 und 122 „Gemeindemitarbeiterlisten“: laufende Aufgaben in allen
 * aktuellen Gemeinden, wahlweise nur bestimmte Funktionen (Katalog 36).
 */
class GemeindenMitarbeiter extends Uebersichtsliste
{
    public static function gruppe(): string
    {
        return 'gemeinden';
    }

    public static function nummer(): ?int
    {
        return 120;
    }

    public static function titel(): string
    {
        return 'Mitarbeiter aller Gemeinden';
    }

    public static function erlaubt(?Benutzer $benutzer): bool
    {
        return (bool) $benutzer?->can('viewAny', Gemeinde::class);
    }

    public static function felder(): array
    {
        return ['funktionen'];
    }

    public function untertitel(): ?string
    {
        $funktionen = array_filter(array_map(fn (int $f): ?string => Katalogwert::klartext(PersonGemeindeAufgabe::KATALOG_FUNKTION, $f), $this->funktionen()));

        return $funktionen ? 'Funktion: '.implode(', ', $funktionen) : null;
    }

    public function abschnitt(): ?string
    {
        return 'Funktion';
    }

    public function datensaetze(): array
    {
        $aufgaben = PersonGemeindeAufgabe::query()->where('inaktuell', false)
            ->where(fn ($q) => $q->whereNull('ende')->orWhere('ende', '>=', today()))
            ->when($this->funktionen(), fn ($q, array $f) => $q->whereIn('funktion', $f))
            ->whereHas('personGemeinde', fn ($q) => $q->where('inaktuell', false)->whereHas('person')
                ->whereHas('gemeinde', fn ($g) => $g->where('aktuell', true)))
            ->with('personGemeinde.person', 'personGemeinde.gemeinde')->get();

        $sortierung = new \Collator('de_DE');
        $zeilen = $aufgaben->map(function (PersonGemeindeAufgabe $a): array {
            $person = $a->personGemeinde->person;
            $adresse = Kontaktangaben::adresse($person);

            return [
                'Funktion' => $a->bezeichnung(), 'Person-ID' => $person->id,
                'Nachname' => $person->nachname, 'Vorname' => $person->vorname,
                'Name' => trim($person->nachname.', '.$person->vorname, ', '),
                'Anschrift' => trim(Kontaktangaben::strasseNr($adresse)."\n".Kontaktangaben::plzOrt($adresse)) ?: null,
                'Telefon' => Kontaktangaben::telefon(Kontaktangaben::rufnummer($person)),
                'E-Mail' => Kontaktangaben::mail($person)?->adresse,
                'Gemeinde' => $a->personGemeinde->gemeinde->bezeichnung(),
            ];
        })->all();
        usort($zeilen, fn (array $x, array $y): int => $sortierung->compare($x['Funktion'], $y['Funktion'])
            ?: $sortierung->compare((string) $x['Nachname'], (string) $y['Nachname'])
            ?: $sortierung->compare((string) $x['Vorname'], (string) $y['Vorname']));

        return $zeilen;
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Name', 2600, 'Name'),
            new Spalte('Anschrift', 3000, 'Anschrift'),
            new Spalte('Telefon', 1900, 'Telefon'),
            new Spalte('E-Mail-Adresse', 3000, 'E-Mail'),
            new Spalte('Gemeinde', 3200, 'Gemeinde'),
        ];
    }

    public function dateiname(string $endung): string
    {
        return self::dateinameAus(static::titel(), $endung);
    }
}

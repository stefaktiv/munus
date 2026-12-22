<?php

namespace App\Listen\Stammdaten;

use App\Listen\Spalte;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;

/**
 * Munus 1: Bericht 103 „Mitarbeiterliste kurz“. Munus 1 hatte feste Spalten je Funktion; hier
 * stehen die laufenden Funktionen einer Person in einer Spalte, weil der Katalog frei pflegbar ist.
 */
class GemeindeMitarbeiterKurz extends Gemeindeliste
{
    public static function nummer(): ?int
    {
        return 103;
    }

    public static function titel(): string
    {
        return 'Mitarbeiterliste der Gemeinde (kurz)';
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        foreach ($this->zuordnungen() as $zuordnung) {
            /** @var PersonGemeinde $zuordnung */
            $funktionen = $zuordnung->aufgaben->filter(fn (PersonGemeindeAufgabe $a): bool => self::laufend($a))
                ->map(fn (PersonGemeindeAufgabe $a): string => $a->bezeichnung())->unique()->sort()->values();
            if ($funktionen->isNotEmpty()) {
                $zeilen[] = self::personenangaben($zuordnung->person) + ['Funktionen' => $funktionen->implode(', ')];
            }
        }

        return self::sortiert($zeilen, ['Nachname', 'Vorname']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Name', 2600, 'Name'),
            new Spalte('Telefon', 1900, 'Telefon'),
            new Spalte('E-Mail-Adresse', 3000, 'E-Mail'),
            new Spalte('Funktionen', 6500, 'Funktionen'),
        ];
    }
}

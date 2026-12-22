<?php

namespace App\Listen\Stammdaten;

use App\Listen\Spalte;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;

/** Munus 1: Bericht 100 „Mitarbeiterliste der Gemeinde“, nach Funktion gegliedert. */
class GemeindeMitarbeiter extends Gemeindeliste
{
    public static function nummer(): ?int
    {
        return 100;
    }

    public static function titel(): string
    {
        return 'Mitarbeiterliste der Gemeinde';
    }

    public function abschnitt(): ?string
    {
        return 'Funktion';
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        foreach ($this->zuordnungen() as $zuordnung) {
            /** @var PersonGemeinde $zuordnung */
            foreach ($zuordnung->aufgaben->filter(fn (PersonGemeindeAufgabe $a): bool => self::laufend($a)) as $aufgabe) {
                $zeilen[] = ['Funktion' => $aufgabe->bezeichnung()] + self::personenangaben($zuordnung->person)
                    + ['Hinweis' => $zuordnung->hinweistext];
            }
        }

        return self::sortiert($zeilen, ['Funktion', 'Nachname', 'Vorname']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Name', 2600, 'Name'),
            new Spalte('Geb.-Datum', 1150, 'Geburtsdatum'),
            new Spalte('Straße, Nr.', 2600, 'Straße, Nr.'),
            new Spalte('PLZ, Ort', 2200, 'PLZ, Ort'),
            new Spalte('Telefon', 1900, 'Telefon'),
            new Spalte('E-Mail-Adresse', 2800, 'E-Mail'),
            new Spalte('Hinweis', 2000, 'Hinweis'),
        ];
    }
}

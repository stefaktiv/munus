<?php

namespace App\Listen\Stammdaten;

use App\Listen\Spalte;
use App\Models\PersonGemeinde;

/** Munus 1: Bericht 101 „Mitgliederliste der Gemeinde“ mit Mitgliedern, Freundesliste und Besuchern. */
class GemeindeMitglieder extends Gemeindeliste
{
    public static function nummer(): ?int
    {
        return 101;
    }

    public static function titel(): string
    {
        return 'Mitgliederliste der Gemeinde';
    }

    public function datensaetze(): array
    {
        $zeilen = $this->zuordnungen()
            ->filter(fn (PersonGemeinde $z): bool => $z->mitglied || $z->freundesliste || $z->dauerbesuch)
            ->map(fn (PersonGemeinde $z): array => self::personenangaben($z->person) + [
                'Mitglied' => $z->mitglied ? '✓' : null, 'Freundesliste' => $z->freundesliste ? '✓' : null,
                'Besucher' => $z->dauerbesuch ? '✓' : null, 'Hinweis' => $z->hinweistext,
            ])->values()->all();

        return self::sortiert($zeilen, ['Nachname', 'Vorname']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Name', 2600, 'Name'),
            new Spalte('Geb.-Datum', 1150, 'Geburtsdatum'),
            new Spalte('Straße, Nr.', 2500, 'Straße, Nr.'),
            new Spalte('PLZ, Ort', 2100, 'PLZ, Ort'),
            new Spalte('Telefon', 1800, 'Telefon'),
            new Spalte('E-Mail-Adresse', 2700, 'E-Mail'),
            new Spalte('Mitgl.', 700, 'Mitglied'),
            new Spalte('Freund', 700, 'Freundesliste'),
            new Spalte('Besuch', 700, 'Besucher'),
        ];
    }
}

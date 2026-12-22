<?php

namespace App\Listen;

/** Munus 1: Bericht 51 „Mitarbeiterliste“ (Standard ohne E-Mail-Adressen). */
class Mitarbeiterliste extends MitarbeiterlisteGrundlage
{
    public static function nummer(): ?int
    {
        return 51;
    }

    public static function titel(): string
    {
        return 'Mitarbeiterliste';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('G', 270, 'G'),
            new Spalte('Nachname', 1920, 'Nachname'),
            new Spalte('Vorname', 1440, 'Vorname'),
            new Spalte('Geb.dat.', 1380, 'Geburtsdatum'),
            new Spalte('Straße', 2490, 'Straße'),
            new Spalte('Nr.', 495, 'Hausnummer'),
            new Spalte('', 450, 'Buchstabe'),
            new Spalte('PLZ', 795, 'PLZ'),
            new Spalte('Ort', 2235, 'Ort'),
            new Spalte('Vorwahl', 1125, 'Vorwahl'),
            new Spalte('Rufnummer', 1410, 'Rufnummer'),
        ];
    }
}

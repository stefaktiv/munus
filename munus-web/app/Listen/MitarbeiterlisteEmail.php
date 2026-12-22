<?php

namespace App\Listen;

/** Munus 1: Bericht 52 „Mitarbeiterliste mit E-Mail-Adressen“. */
class MitarbeiterlisteEmail extends MitarbeiterlisteGrundlage
{
    public static function nummer(): ?int
    {
        return 52;
    }

    public static function titel(): string
    {
        return 'Mitarbeiterliste mit E-Mail-Adressen';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('G', 270, 'G'),
            new Spalte('Nachname, Vorname', 2490, 'Name'),
            new Spalte('Geb.dat.', 1170, 'Geburtsdatum'),
            new Spalte('Straße, Nr.', 2625, 'Straße, Nr.'),
            new Spalte('PLZ, Ort', 2220, 'PLZ, Ort'),
            new Spalte('Rufnummer', 1815, 'Telefon'),
            new Spalte('E-Mail-Adresse', 3495, 'E-Mail'),
        ];
    }
}

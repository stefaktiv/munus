<?php

namespace App\Listen;

/** Munus 1: Bericht 2 „Teilnehmerliste mit Emailadressen“. */
class TeilnehmerlisteEmail extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 2;
    }

    public static function titel(): string
    {
        return 'Teilnehmerliste mit E-Mail-Adressen';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('G', 270, 'G'),
            new Spalte('Nachname, Vorname', 2325, 'Name'),
            new Spalte('Geb.dat.', 1170, 'Geburtsdatum'),
            new Spalte('Straße, Nr.', 2625, 'Straße, Nr.'),
            new Spalte('PLZ, Ort', 2220, 'PLZ, Ort'),
            new Spalte('Rufnummer', 1815, 'Telefon'),
            new Spalte('E-Mail-Adresse', 3555, 'E-Mail'),
        ];
    }
}

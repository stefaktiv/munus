<?php

namespace App\Listen;

/** Munus 1: Bericht 5 „Teilnehmerliste mit Anmeldedatum“. */
class TeilnehmerlisteAnmeldedatum extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 5;
    }

    public static function titel(): string
    {
        return 'Teilnehmerliste mit Anmeldedatum';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('G', 270, 'G'),
            new Spalte('Nachname, Vorname', 2610, 'Name'),
            new Spalte('Geb.dat.', 1125, 'Geburtsdatum'),
            new Spalte('Straße, Nr.', 2490, 'Straße, Nr.'),
            new Spalte('PLZ, Ort', 2115, 'PLZ, Ort'),
            new Spalte('E-Mail-Adresse', 3330, 'E-Mail'),
            new Spalte('Anmeldung', 1320, 'Anmeldedatum'),
            new Spalte('Tage v. FZ', 975, 'Tage vor Freizeit', 'rechts'),
        ];
    }
}

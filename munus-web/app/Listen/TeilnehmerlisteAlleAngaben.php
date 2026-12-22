<?php

namespace App\Listen;

/** Munus 1: Bericht 11 „Teilnehmerliste alle Angaben“ (sehr breit, daher A3). */
class TeilnehmerlisteAlleAngaben extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 11;
    }

    public static function titel(): string
    {
        return 'Teilnehmerliste alle Angaben';
    }

    public function papier(): string
    {
        return 'A3';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('BP', 270, 'Begleitperson'),
            new Spalte('Nachname', 1260, 'Nachname'),
            new Spalte('Vorname', 1185, 'Vorname'),
            new Spalte('Rufname', 1170, 'Rufname'),
            new Spalte('Geb.dat.', 1020, 'Geburtsdatum'),
            new Spalte('Geschlecht', 1440, 'Geschlecht'),
            new Spalte('Straße', 2085, 'Straße'),
            new Spalte('Nr.', 390, 'Hausnummer'),
            new Spalte('', 330, 'Buchstabe'),
            new Spalte('PLZ', 705, 'PLZ'),
            new Spalte('Ort', 1770, 'Ort'),
            new Spalte('Bezirk', 1860, 'Bezirk'),
            new Spalte('Kreis / Stadt', 1590, 'Kreis'),
            new Spalte('Bundesland', 1605, 'Bundesland'),
            new Spalte('Vorwahl', 990, 'Vorwahl'),
            new Spalte('Rufnummer', 1245, 'Rufnummer'),
            new Spalte('E-Mail-Adresse', 2670, 'E-Mail'),
            new Spalte('Gruppe', 2085, 'Gruppe'),
            new Spalte('Offener Betrag', 1185, 'Offener Betrag', 'rechts'),
            new Spalte('Anmeldedatum', 1230, 'Anmeldedatum'),
            new Spalte('Hinweistext', 2595, 'Hinweistext'),
        ];
    }
}

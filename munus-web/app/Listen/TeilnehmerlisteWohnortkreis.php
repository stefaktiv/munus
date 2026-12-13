<?php

namespace App\Listen;

/** Munus 1: Bericht 4 „Teilnehmerliste mit Wohnortlandkreis“, sortiert nach Bundesland, Bezirk und Kreis. */
class TeilnehmerlisteWohnortkreis extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 4;
    }

    public static function titel(): string
    {
        return 'Teilnehmerliste mit Wohnortlandkreis';
    }

    public function datensaetze(): array
    {
        return $this->sortieren(parent::datensaetze(), ['Bundesland', 'Bezirk', 'Kreis', 'Nachname', 'Vorname']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname, Vorname', 2490, 'Name'),
            new Spalte('Geb.dat.', 1170, 'Geburtsdatum'),
            new Spalte('PLZ, Ort', 2820, 'PLZ, Ort'),
            new Spalte('Kreis / Stadt', 3075, 'Kreis'),
            new Spalte('Bezirk', 2460, 'Bezirk'),
            new Spalte('Bundesland', 2430, 'Bundesland'),
        ];
    }
}

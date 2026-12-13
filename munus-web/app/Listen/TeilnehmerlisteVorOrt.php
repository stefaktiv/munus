<?php

namespace App\Listen;

/** Munus 1: Bericht 14 „Teilnehmerliste zur Anmeldung vor Ort“ (Hochformat, zum Abhaken). */
class TeilnehmerlisteVorOrt extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 14;
    }

    public static function titel(): string
    {
        return 'Teilnehmerliste zur Anmeldung vor Ort';
    }

    public function kopf(): string
    {
        return self::KOPF_SCHMAL;
    }

    public function querformat(): bool
    {
        return false;
    }

    public function datensaetze(): array
    {
        return array_map(fn (array $d): array => $d + [
            'Elternbestätigung vor Ort' => ($d['Elternbestätigung'] === 'ja' ? '☒' : '☐').'  ☐',
        ], parent::datensaetze());
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(447),
            new Spalte('Nachname', 1581, 'Nachname'),
            new Spalte('Vorname', 1367, 'Vorname'),
            new Spalte('Restbetrag', 1080, 'Offener Betrag', 'rechts'),
            new Spalte('Elternbest.', 1125, 'Elternbestätigung vor Ort'),
            new Spalte('Alter b. Beginn', 1380, 'Alter', 'rechts'),
            new Spalte('Geb.dat.', 1110, 'Geburtsdatum'),
            new Spalte('Telefon', 2139, 'Telefon'),
        ];
    }

    public function fussnote(): ?string
    {
        return 'Elternbest.: erstes Kästchen = liegt vor, zweites Kästchen = vor Ort abgegeben.';
    }
}

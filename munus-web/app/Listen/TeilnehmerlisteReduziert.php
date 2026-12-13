<?php

namespace App\Listen;

/** Munus 1: Bericht 17 „Teilnehmerliste mit reduziertem Umfang“ (Datenschutzliste, Hochformat). */
class TeilnehmerlisteReduziert extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 17;
    }

    public static function titel(): string
    {
        return 'Teilnehmerliste mit reduziertem Umfang';
    }

    public function kopf(): string
    {
        return self::KOPF_SCHMAL;
    }

    public function querformat(): bool
    {
        return false;
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(735),
            new Spalte('Nachname', 2325, 'Nachname'),
            new Spalte('Vorname', 1935, 'Vorname'),
            new Spalte('PLZ', 1350, 'PLZ'),
            new Spalte('Ort', 3840, 'Ort'),
        ];
    }
}

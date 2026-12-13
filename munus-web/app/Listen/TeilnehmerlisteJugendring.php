<?php

namespace App\Listen;

/**
 * Munus 1: Bericht 3 „B. Teilnehmer“, Teilnehmerliste im Format der Jugendringe (Anlage zum
 * Zuschussantrag) mit Ankreuzfeldern für die Anwesenheitstage und eigenhändiger Unterschrift.
 */
class TeilnehmerlisteJugendring extends Freizeitliste
{
    /** Anzahl der Ankreuzfelder für die Anwesenheitstage wie in Munus 1. */
    public const TAGE = 14;

    public static function nummer(): ?int
    {
        return 3;
    }

    public static function titel(): string
    {
        return 'B. Teilnehmer (Jugendring-Format)';
    }

    public function ueberschrift(): string
    {
        return 'B. Teilnehmer';
    }

    public function kopf(): string
    {
        return self::KOPF_JUGENDRING;
    }

    public function datensaetze(): array
    {
        return array_map(fn (array $d): array => $d + [
            'Anwesenheit' => implode(' ', array_fill(0, self::TAGE, '☐')),
            'Unterschrift' => str_repeat('_', 36),
        ], parent::datensaetze());
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Zuname, Vorname', 2610, 'Name'),
            new Spalte('Alter', 1185, 'Alter'),
            new Spalte('PLZ, Ort', 3105, 'PLZ, Ort'),
            new Spalte("Anwesenheitstag (Kalendertage)\nbitte ankreuzen", 3465, 'Anwesenheit'),
            new Spalte('Eigenhändige Unterschrift', 4185, 'Unterschrift'),
        ];
    }
}

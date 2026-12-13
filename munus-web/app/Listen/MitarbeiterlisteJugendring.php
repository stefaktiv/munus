<?php

namespace App\Listen;

/**
 * Munus 1: Bericht 53 „A. Referenten, verantwortliche Mitarbeiter“, Mitarbeiterliste im Format
 * der Jugendringe (Anlage zum Zuschussantrag) mit Ankreuzfeldern und Unterschrift.
 */
class MitarbeiterlisteJugendring extends MitarbeiterlisteGrundlage
{
    public static function nummer(): ?int
    {
        return 53;
    }

    public static function titel(): string
    {
        return 'A. Referenten, verantwortliche Mitarbeiter (Jugendring-Format)';
    }

    public function ueberschrift(): string
    {
        return 'A. Referenten, verantwortliche Mitarbeiter';
    }

    public function kopf(): string
    {
        return self::KOPF_JUGENDRING;
    }

    public function farbe(array $datensatz): ?string
    {
        return null;
    }

    public function fussnote(): ?string
    {
        return null;
    }

    public function datensaetze(): array
    {
        return array_map(fn (array $d): array => $d + [
            'Anwesenheit' => implode(' ', array_fill(0, TeilnehmerlisteJugendring::TAGE, '☐')),
            'Unterschrift' => str_repeat('_', 36),
        ], parent::datensaetze());
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(447),
            new Spalte('Zuname, Vorname', 3840, 'Name'),
            new Spalte('PLZ, Ort', 3108, 'PLZ, Ort'),
            new Spalte("Anwesenheitstag (Kalendertage)\nbitte ankreuzen", 3465, 'Anwesenheit'),
            new Spalte('Eigenhändige Unterschrift', 4185, 'Unterschrift'),
        ];
    }
}

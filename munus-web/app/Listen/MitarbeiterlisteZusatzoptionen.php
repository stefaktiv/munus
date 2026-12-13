<?php

namespace App\Listen;

use Illuminate\Support\Collection;

/** Munus 1: Bericht 58 „Mitarbeiterliste mit gewählten Zusatzoptionen“, je Option ein Abschnitt. */
class MitarbeiterlisteZusatzoptionen extends TeilnehmerlisteZusatzoptionen
{
    public static function nummer(): ?int
    {
        return 58;
    }

    public static function titel(): string
    {
        return 'Mitarbeiterliste mit gewählten Zusatzoptionen';
    }

    public static function gruppe(): string
    {
        return 'mitarbeiter';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname', 1920, 'Nachname'),
            new Spalte('Vorname', 1830, 'Vorname'),
            new Spalte('Alter', 780, 'Alter', 'rechts'),
            new Spalte('Geschlecht', 1320, 'Geschlecht'),
            new Spalte('Ausgewählte Zusatzoption', 8520, 'Auswahl'),
        ];
    }

    public function fussnote(): ?string
    {
        return null;
    }

    protected function anmeldungen(): Collection
    {
        return $this->mitarbeiteranmeldungen();
    }
}

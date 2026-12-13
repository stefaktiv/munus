<?php

namespace App\Listen;

use Illuminate\Support\Collection;

/** Munus 1: Bericht 61 „Mitarbeiterliste alle Angaben“ (Aufbau wie Liste 11, nur Mitarbeiter). */
class MitarbeiterlisteAlleAngaben extends TeilnehmerlisteAlleAngaben
{
    public static function nummer(): ?int
    {
        return 61;
    }

    public static function titel(): string
    {
        return 'Mitarbeiterliste alle Angaben';
    }

    public static function gruppe(): string
    {
        return 'mitarbeiter';
    }

    protected function anmeldungen(): Collection
    {
        return $this->mitarbeiteranmeldungen();
    }
}

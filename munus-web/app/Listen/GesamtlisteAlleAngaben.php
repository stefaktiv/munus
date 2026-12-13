<?php

namespace App\Listen;

use Illuminate\Support\Collection;

/** Munus 1: Bericht 81 „Gesamtliste mit allen Angaben“ (Aufbau wie Liste 11, alle Personen). */
class GesamtlisteAlleAngaben extends TeilnehmerlisteAlleAngaben
{
    public static function nummer(): ?int
    {
        return 81;
    }

    public static function titel(): string
    {
        return 'Gesamtliste mit allen Angaben';
    }

    public static function gruppe(): string
    {
        return 'gesamt';
    }

    protected function anmeldungen(): Collection
    {
        return $this->alleAnmeldungen();
    }
}

<?php

namespace App\Listen;

use Illuminate\Support\Collection;

/** Munus 1: Bericht 80 „Gesamtliste mit Emailadressen“ (Aufbau wie Liste 2, alle Personen). */
class GesamtlisteEmail extends TeilnehmerlisteEmail
{
    public static function nummer(): ?int
    {
        return 80;
    }

    public static function titel(): string
    {
        return 'Gesamtliste mit E-Mail-Adressen';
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

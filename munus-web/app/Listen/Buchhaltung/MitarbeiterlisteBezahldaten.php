<?php

namespace App\Listen\Buchhaltung;

/** Munus 1: Bericht 60 „Mitarbeiterliste mit Bezahldaten“. */
class MitarbeiterlisteBezahldaten extends BezahldatenListe
{
    public static function nummer(): ?int
    {
        return 60;
    }

    public static function titel(): string
    {
        return 'Mitarbeiterliste mit Bezahldaten';
    }

    protected function mitarbeiter(): bool
    {
        return true;
    }
}

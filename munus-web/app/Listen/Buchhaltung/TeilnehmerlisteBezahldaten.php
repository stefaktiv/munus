<?php

namespace App\Listen\Buchhaltung;

/** Munus 1: Bericht 13 „Teilnehmerliste mit Bezahldaten“. */
class TeilnehmerlisteBezahldaten extends BezahldatenListe
{
    public static function nummer(): ?int
    {
        return 13;
    }

    public static function titel(): string
    {
        return 'Teilnehmerliste mit Bezahldaten';
    }

    protected function mitarbeiter(): bool
    {
        return false;
    }
}

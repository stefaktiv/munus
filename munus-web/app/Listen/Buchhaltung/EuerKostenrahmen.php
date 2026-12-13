<?php

namespace App\Listen\Buchhaltung;

/** Munus 1: „Einnahmen-Überschuss-Rechnung EÜR mit Gegenüberstellung des Kostenrahmens“. */
class EuerKostenrahmen extends Euer
{
    public static function titel(): string
    {
        return 'Einnahmen-Überschuss-Rechnung mit Kostenrahmen';
    }

    protected function mitKostenrahmen(): bool
    {
        return true;
    }
}

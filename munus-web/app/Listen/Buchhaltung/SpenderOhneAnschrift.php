<?php

namespace App\Listen\Buchhaltung;

/** Prüfliste: Spender mit noch nicht bestätigten Spenden, aber ohne gültige Anschrift. */
class SpenderOhneAnschrift extends OffeneZuwendungen
{
    public static function titel(): string
    {
        return 'Spender ohne gültige Anschrift';
    }

    protected function nurOhneAnschrift(): bool
    {
        return true;
    }
}

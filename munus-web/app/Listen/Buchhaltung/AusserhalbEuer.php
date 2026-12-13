<?php

namespace App\Listen\Buchhaltung;

/**
 * Munus 1: „EÜR ausgebuchter Beträge“: Summen der Buchungen auf Konten und Kategorien außerhalb
 * der EÜR (z. B. das externe Buchungskonto), gegliedert wie die EÜR.
 */
class AusserhalbEuer extends Euer
{
    public static function titel(): string
    {
        return 'Buchungen außerhalb der EÜR';
    }

    protected function ausserhalb(): bool
    {
        return true;
    }

    public function fussnote(): ?string
    {
        return 'Buchungen mit EÜR-Buchungsarten vom 01.01. bis 31.12.'.$this->jahr
            .' auf Konten und Kategorien, die außerhalb der EÜR liegen.';
    }
}

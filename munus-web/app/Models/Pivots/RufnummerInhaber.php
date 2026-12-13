<?php

namespace App\Models\Pivots;

use App\Models\Rufnummer;

class RufnummerInhaber extends Kontaktzuordnung
{
    protected $table = 'rufnummer_inhaber';

    protected function kontaktklasse(): string
    {
        return Rufnummer::class;
    }
}

<?php

namespace App\Models\Pivots;

use App\Models\Konto;

class KontoInhaber extends Kontaktzuordnung
{
    protected $table = 'konto_inhaber';

    protected function kontaktklasse(): string
    {
        return Konto::class;
    }
}

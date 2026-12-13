<?php

namespace App\Models\Pivots;

use App\Models\Adresse;

class AdresseInhaber extends Kontaktzuordnung
{
    protected $table = 'adresse_inhaber';

    protected function kontaktklasse(): string
    {
        return Adresse::class;
    }
}

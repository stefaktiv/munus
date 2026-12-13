<?php

namespace App\Models\Pivots;

use App\Models\Emailadresse;

class EmailadresseInhaber extends Kontaktzuordnung
{
    protected $table = 'emailadresse_inhaber';

    protected function kontaktklasse(): string
    {
        return Emailadresse::class;
    }
}

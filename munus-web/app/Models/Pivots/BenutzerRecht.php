<?php

namespace App\Models\Pivots;

use App\Models\Benutzer;
use App\Models\Recht;

/** Einzelrecht eines Benutzers. */
class BenutzerRecht extends Zuordnung
{
    protected $table = 'benutzer_recht';

    protected function hinweis(): string
    {
        return (Benutzer::query()->find($this->benutzer_id)?->name() ?? '?').': '.(Recht::query()->find($this->recht_id)?->klartext ?? '?');
    }
}

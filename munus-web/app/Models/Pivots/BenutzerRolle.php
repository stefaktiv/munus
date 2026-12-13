<?php

namespace App\Models\Pivots;

use App\Models\Benutzer;
use App\Models\Rolle;

/** Rolle eines Benutzers. */
class BenutzerRolle extends Zuordnung
{
    protected $table = 'benutzer_rolle';

    protected function hinweis(): string
    {
        return (Benutzer::query()->find($this->benutzer_id)?->name() ?? '?').': '.(Rolle::query()->find($this->rolle_id)?->klartext ?? '?');
    }
}

<?php

namespace App\Models\Pivots;

use App\Models\Recht;
use App\Models\Rolle;

/** Recht einer Rolle. */
class RolleRecht extends Zuordnung
{
    protected $table = 'rolle_recht';

    protected function hinweis(): string
    {
        return (Rolle::query()->find($this->rolle_id)?->klartext ?? '?').': '.(Recht::query()->find($this->recht_id)?->klartext ?? '?');
    }
}

<?php

namespace App\Models\Pivots;

use App\Models\Freizeit;
use App\Models\Verband;

/** Weiterer Veranstalter einer Freizeit (Munus 1: FZVER). */
class FreizeitVerband extends Zuordnung
{
    protected $table = 'freizeit_verband';

    protected function hinweis(): string
    {
        return (Freizeit::query()->withTrashed()->find($this->freizeit_id)?->titel ?? '?').': '
            .(Verband::query()->withTrashed()->find($this->verband_id)?->name ?? '?');
    }
}

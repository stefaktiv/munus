<?php

namespace App\Models\Pivots;

use App\Models\Concerns\MitZuordnungsprotokoll;
use Illuminate\Database\Eloquent\Relations\Pivot;

/**
 * Grundlage der Zuordnungstabellen (Rolle–Recht, Benutzer–Rolle, Benutzer–Recht).
 * Jede Zuordnung und jedes Entfernen wird protokolliert.
 */
abstract class Zuordnung extends Pivot
{
    use MitZuordnungsprotokoll;

    public $incrementing = true;

    public $timestamps = false;
}

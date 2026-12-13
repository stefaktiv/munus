<?php

namespace App\Listen\Buchhaltung;

use App\Models\Benutzer;
use App\Models\Buchung;

/** Gemeinsames der Buchhaltungslisten: Recht und Formatierung von Beträgen. */
trait MitBuchhaltung
{
    public static function erlaubt(?Benutzer $benutzer): bool
    {
        return (bool) $benutzer?->can('viewAny', Buchung::class);
    }

    /** Betrag wie „1.234,50 €“; null bleibt leer. */
    protected static function euro(float|string|null $betrag): ?string
    {
        return $betrag === null ? null : Buchung::euro(round((float) $betrag, 2));
    }
}

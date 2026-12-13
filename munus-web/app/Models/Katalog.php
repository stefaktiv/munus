<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * Ein Katalog, also ein Eintrag in Katalog 1. Seine Nummer ist der Wert, seine Werte haben
 * diese Nummer in der Spalte „katalog“. Kataloge legt nur das Programm an (Migrationen),
 * weil der Code ihre Nummern kennt.
 */
class Katalog extends Katalogwert
{
    /** Kataloge mit eigener Verwaltung (Rechte, Rollen) oder ohne Pflege (Katalog 1). */
    public const NICHT_IN_KATALOGVERWALTUNG = [self::KATALOGE, self::RECHTE, self::ROLLEN];

    protected static function booted(): void
    {
        static::addGlobalScope('katalog', fn (Builder $abfrage) => $abfrage->where('katalog', self::KATALOGE));
    }

    public function werte(): HasMany
    {
        return $this->hasMany(Katalogwert::class, 'katalog', 'wert');
    }
}

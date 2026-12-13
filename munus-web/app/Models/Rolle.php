<?php

namespace App\Models;

use App\Models\Pivots\BenutzerRolle;
use App\Models\Pivots\RolleRecht;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

/**
 * Eine Rolle (Katalog 48): eine benannte Zusammenstellung von Rechten.
 */
class Rolle extends Katalogwert
{
    protected static function booted(): void
    {
        static::addGlobalScope('katalog', fn (Builder $abfrage) => $abfrage->where('katalog', self::ROLLEN));
        static::creating(function (Rolle $rolle): void {
            $rolle->katalog = self::ROLLEN;
            $rolle->wert ??= self::naechsterWert(self::ROLLEN);
        });
    }

    public function rechte(): BelongsToMany
    {
        return $this->belongsToMany(Recht::class, 'rolle_recht', 'rolle_id', 'recht_id')->using(RolleRecht::class);
    }

    public function benutzer(): BelongsToMany
    {
        return $this->belongsToMany(Benutzer::class, 'benutzer_rolle', 'rolle_id', 'benutzer_id')->using(BenutzerRolle::class);
    }
}

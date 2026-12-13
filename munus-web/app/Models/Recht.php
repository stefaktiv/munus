<?php

namespace App\Models;

use App\Models\Pivots\BenutzerRecht;
use App\Models\Pivots\RolleRecht;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

/**
 * Ein Recht (Katalog 47). Der Code prüft auf das feste Kürzel, z. B. „benutzer.verwalten“.
 * Rechte werden nur über Migrationen angelegt, nie über die Oberfläche.
 */
class Recht extends Katalogwert
{
    protected static function booted(): void
    {
        static::addGlobalScope('katalog', fn (Builder $abfrage) => $abfrage->where('katalog', self::RECHTE));
        static::creating(function (Recht $recht): void {
            $recht->katalog = self::RECHTE;
            $recht->wert ??= self::naechsterWert(self::RECHTE);
        });
    }

    public function rollen(): BelongsToMany
    {
        return $this->belongsToMany(Rolle::class, 'rolle_recht', 'recht_id', 'rolle_id')->using(RolleRecht::class);
    }

    public function benutzer(): BelongsToMany
    {
        return $this->belongsToMany(Benutzer::class, 'benutzer_recht', 'recht_id', 'benutzer_id')->using(BenutzerRecht::class);
    }
}

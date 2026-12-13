<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * Newsletter (Munus 1: Newsletter). Aktuelle Newsletter stehen in der Onlinekomponente zur
 * Auswahl; die Abos kommen beim Abholen zurück.
 *
 * @property int $id
 * @property string $titel
 * @property string|null $beschreibung
 * @property bool $aktuell
 */
class Newsletter extends Modell
{
    protected $table = 'newsletter';

    protected $fillable = ['titel', 'beschreibung', 'aktuell'];

    protected $attributes = ['aktuell' => true];

    protected function casts(): array
    {
        return ['aktuell' => 'boolean'];
    }

    public function abos(): HasMany
    {
        return $this->hasMany(Newsletterabo::class);
    }

    /** Laufende Abos an Adressen ohne Newslettersperre */
    public function aktiveAbos(): HasMany
    {
        return $this->abos()->whereNull('ende')
            ->whereHas('emailadresse', fn ($q) => $q->where('aktuell', true)->where('newslettersperre', false));
    }

    public function protokollhinweis(): string
    {
        return $this->titel;
    }
}

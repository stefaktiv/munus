<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Person in einem Jugendring (Munus 1: PersJUR): hauptamtliche Mitarbeiter des Jugendrings
 * (Funktion aus Katalog 39) und Vertreter des Verbands im Jugendring.
 */
class PersonJugendring extends Verknuepfung
{
    public const SEITEN = ['person_id' => [Person::class, 'person'], 'jugendring_id' => [Jugendring::class, 'jugendring']];

    public const KATALOG_FUNKTION = 39;

    protected $table = 'person_jugendring';

    protected $fillable = ['person_id', 'jugendring_id', 'funktion', 'hauptamtlich', 'verbandsvertreter',
        'vertreter_seit', 'vertreter_bis', 'zusatz', 'inaktuell'];

    protected function casts(): array
    {
        return [
            'funktion' => 'integer', 'hauptamtlich' => 'boolean', 'verbandsvertreter' => 'boolean',
            'vertreter_seit' => 'date', 'vertreter_bis' => 'date', 'inaktuell' => 'boolean',
        ];
    }

    public function person(): BelongsTo
    {
        return $this->belongsTo(Person::class)->withTrashed();
    }

    public function jugendring(): BelongsTo
    {
        return $this->belongsTo(Jugendring::class)->withTrashed();
    }
}

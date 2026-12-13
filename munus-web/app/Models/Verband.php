<?php

namespace App\Models;

use App\Models\Concerns\MitKontaktdaten;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * Jugend- oder Erwachsenenverband (Munus 1: Verbände, Präfix VER). Die Art kommt aus
 * Katalog 42.
 *
 * @property int $id
 * @property string $name
 * @property string|null $kuerzel
 * @property int|null $art
 */
class Verband extends Modell
{
    use MitKontaktdaten, SoftDeletes;

    public const KATALOG_ART = 42;

    protected $table = 'verbaende';

    protected $fillable = ['name', 'kuerzel', 'art', 'homepage', 'zusatz', 'zentralaustausch', 'online_adresse', 'in_app_anzeigen'];

    protected function casts(): array
    {
        return ['art' => 'integer', 'zentralaustausch' => 'boolean', 'in_app_anzeigen' => 'boolean'];
    }

    /** Gemeinden, die diesem (Erwachsenen-)Verband angehören. */
    public function gemeinden(): HasMany
    {
        return $this->hasMany(Gemeinde::class, 'erwachsenenverband_id');
    }

    // Verknüpfungen

    public function personVerband(): HasMany
    {
        return $this->hasMany(PersonVerband::class, 'verband_id');
    }

    public function protokollhinweis(): string
    {
        return $this->name;
    }
}

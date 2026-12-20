<?php

namespace App\Models;

use App\Models\Concerns\MitKontaktdaten;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * Ortsgemeinde (Munus 1: Gemeinden, Präfix Gmd). Konfession aus Katalog 12, Bezirk aus
 * Katalog 9.
 *
 * @property int $id
 * @property string $name
 * @property string|null $ort
 * @property int|null $konfession
 * @property int|null $bezirk
 * @property bool $aktuell
 */
class Gemeinde extends Modell
{
    use MitKontaktdaten, SoftDeletes;

    public const KATALOG_KONFESSION = 12;

    public const KATALOG_BEZIRK = 9;

    protected $table = 'gemeinden';

    protected $fillable = ['name', 'ort', 'konfession', 'bezirk', 'erwachsenenverband_id',
        'internationale_gemeinde', 'homepage', 'zusatz', 'aktuell'];

    protected function casts(): array
    {
        return [
            'konfession' => 'integer', 'bezirk' => 'integer',
            'internationale_gemeinde' => 'boolean', 'aktuell' => 'boolean',
        ];
    }

    public function erwachsenenverband(): BelongsTo
    {
        return $this->belongsTo(Verband::class, 'erwachsenenverband_id')->withTrashed();
    }

    /** z. B. „Beispielgemeinde Musterstadt“ */
    public function bezeichnung(): string
    {
        return trim($this->name.' '.$this->ort);
    }

    // Verknüpfungen

    public function personGemeinde(): HasMany
    {
        return $this->hasMany(PersonGemeinde::class, 'gemeinde_id');
    }

    public function gemeindeJugendring(): HasMany
    {
        return $this->hasMany(GemeindeJugendring::class, 'gemeinde_id');
    }

    public function protokollhinweis(): string
    {
        return $this->bezeichnung();
    }

    /** Buchungen, die mit diesem Datensatz verknüpft sind (Reiter „Buchungen“) */
    public function buchungen(): HasMany
    {
        return $this->hasMany(Buchung::class);
    }
}

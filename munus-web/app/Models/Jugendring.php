<?php

namespace App\Models;

use App\Models\Concerns\MitKontaktdaten;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * Jugendring (Munus 1: Jugendringe, Präfix JUR). Die Ebene (Kreis-, Stadt-, Bezirks-,
 * Landesjugendring) kommt aus Katalog 37, die räumliche Gliederung aus Katalog 38. Einen
 * eigenen Namen hat ein Jugendring nicht; er heißt nach Ebene und Ort.
 *
 * @property int $id
 * @property int|null $ebene
 * @property string|null $ort
 * @property int|null $bezirk
 * @property bool $aktuell
 */
class Jugendring extends Modell
{
    use MitKontaktdaten, SoftDeletes;

    public const KATALOG_EBENE = 37;

    public const KATALOG_BEZIRK = 38;

    protected $table = 'jugendringe';

    protected $fillable = ['ebene', 'ort', 'bezirk', 'homepage', 'zusatz', 'aktuell'];

    protected function casts(): array
    {
        return ['ebene' => 'integer', 'bezirk' => 'integer', 'aktuell' => 'boolean'];
    }

    /** z. B. „Kreisjugendring Musterkreis“ */
    public function bezeichnung(): string
    {
        return trim((Katalogwert::klartext(self::KATALOG_EBENE, $this->ebene) ?? 'Jugendring').' '.$this->ort);
    }

    // Verknüpfungen

    public function personJugendring(): HasMany
    {
        return $this->hasMany(PersonJugendring::class, 'jugendring_id');
    }

    public function gemeindeJugendring(): HasMany
    {
        return $this->hasMany(GemeindeJugendring::class, 'jugendring_id');
    }

    public function protokollhinweis(): string
    {
        return $this->bezeichnung();
    }
}

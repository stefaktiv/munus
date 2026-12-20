<?php

namespace App\Models;

use App\Models\Concerns\MitKontaktdaten;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * Organisation, z. B. Firma, Behörde oder Stiftung (Munus 1: Organisationen, Präfix Org).
 * Rechtsform aus Katalog 16, Art aus Katalog 15.
 *
 * @property int $id
 * @property string $name
 * @property int|null $rechtsform
 * @property int|null $art
 * @property bool $aktuell
 */
class Organisation extends Modell
{
    use MitKontaktdaten, SoftDeletes;

    public const KATALOG_RECHTSFORM = 16;

    public const KATALOG_ART = 15;

    protected $table = 'organisationen';

    protected $fillable = ['name', 'rechtsform', 'art', 'homepage', 'zusatz', 'aktuell'];

    protected function casts(): array
    {
        return ['rechtsform' => 'integer', 'art' => 'integer', 'aktuell' => 'boolean'];
    }

    // Verknüpfungen

    public function personOrganisation(): HasMany
    {
        return $this->hasMany(PersonOrganisation::class, 'organisation_id');
    }

    public function protokollhinweis(): string
    {
        return $this->name;
    }

    /** Buchungen, die mit diesem Datensatz verknüpft sind (Reiter „Buchungen“) */
    public function buchungen(): HasMany
    {
        return $this->hasMany(Buchung::class);
    }
}

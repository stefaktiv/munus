<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Ausnahme in einer Serie (Munus 1: KalAusnahme): Der Termin an diesem Tag fällt aus oder ist
 * als Einzeltermin herausgelöst (ersatz_id).
 *
 * @property int $id
 * @property int $kalendereintrag_id
 * @property Carbon $datum
 * @property int|null $ersatz_id
 */
class KalenderAusnahme extends Modell
{
    protected $table = 'kalender_ausnahmen';

    protected $fillable = ['kalendereintrag_id', 'datum', 'ersatz_id'];

    protected function casts(): array
    {
        return ['datum' => 'date', 'kalendereintrag_id' => 'integer', 'ersatz_id' => 'integer'];
    }

    public function kalendereintrag(): BelongsTo
    {
        return $this->belongsTo(Kalendereintrag::class);
    }

    public function ersatz(): BelongsTo
    {
        return $this->belongsTo(Kalendereintrag::class, 'ersatz_id');
    }

    public function protokollhinweis(): string
    {
        return ($this->kalendereintrag?->titel ?? '?').': '.$this->datum->format('d.m.Y');
    }
}

<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Qualifikation einer Person (Munus 1: Qualifikationen): Art aus Katalog 18 (Schulungen,
 * Juleica, Führerscheine …), Stufe aus Katalog 19, ggf. erworben bei einer Freizeit und
 * befristet gültig.
 *
 * @property int $id
 * @property int $person_id
 * @property int $art
 * @property int|null $stufe
 * @property Carbon|null $gueltig_von
 * @property Carbon|null $gueltig_bis
 */
class Qualifikation extends Modell
{
    public const KATALOG_ART = 18;

    public const KATALOG_STUFE = 19;

    protected $table = 'qualifikationen';

    protected $fillable = ['person_id', 'art', 'stufe', 'verband_id', 'freizeit_id', 'gueltig_von', 'gueltig_bis', 'hinweistext', 'aus_zentraldatei'];

    protected function casts(): array
    {
        return ['art' => 'integer', 'stufe' => 'integer', 'gueltig_von' => 'date', 'gueltig_bis' => 'date'];
    }

    public function person(): BelongsTo
    {
        return $this->belongsTo(Person::class)->withTrashed();
    }

    public function verband(): BelongsTo
    {
        return $this->belongsTo(Verband::class)->withTrashed();
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class)->withTrashed();
    }

    public function istGueltig(?Carbon $am = null): bool
    {
        $am ??= today();

        return ($this->gueltig_von === null || $this->gueltig_von->lte($am)) && ($this->gueltig_bis === null || $this->gueltig_bis->gte($am));
    }

    public function bezeichnung(): string
    {
        return Katalogwert::klartext(self::KATALOG_ART, $this->art) ?? '?';
    }

    public function protokollhinweis(): string
    {
        return ($this->person?->protokollhinweis() ?? '?').': '.$this->bezeichnung();
    }
}

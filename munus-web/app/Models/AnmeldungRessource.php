<?php

namespace App\Models;

use App\Buchhaltung\Teilnehmerkonto;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Gruppe oder gewählte Auswahlmöglichkeit einer Anmeldung (Munus 1: PersFZRes). */
class AnmeldungRessource extends Modell
{
    protected $table = 'anmeldung_ressource';

    protected $fillable = ['anmeldung_id', 'ressource_id', 'hinweistext', 'inaktuell', 'inaktuell_seit'];

    /** Aufpreise der Auswahlmöglichkeiten buchen und beim Abwählen wieder entfernen (wie Munus 1). */
    protected static function booted(): void
    {
        parent::booted();
        static::created(fn (AnmeldungRessource $zuordnung) => Teilnehmerkonto::auswahlGewaehlt($zuordnung));
        static::deleted(fn (AnmeldungRessource $zuordnung) => Teilnehmerkonto::auswahlEntfernt($zuordnung));
    }

    protected function casts(): array
    {
        return ['inaktuell' => 'boolean', 'inaktuell_seit' => 'date'];
    }

    public function anmeldung(): BelongsTo
    {
        return $this->belongsTo(Anmeldung::class);
    }

    public function ressource(): BelongsTo
    {
        return $this->belongsTo(Ressource::class);
    }

    public function protokollhinweis(): string
    {
        return ($this->anmeldung?->protokollhinweis() ?? '?').' – '.($this->ressource?->titel ?? '?');
    }
}

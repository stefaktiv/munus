<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Aufgabe einer Person in einer Gemeinde (Munus 1: PersGmd_Mitarbeiter): Art der Mitarbeit aus
 * Katalog 35 (ehrenamtlich, hauptamtlich …), Funktion aus Katalog 36 (Jugendarbeit, Musik …).
 */
class PersonGemeindeAufgabe extends Modell
{
    public const KATALOG_ART = 35;

    public const KATALOG_FUNKTION = 36;

    /** Katalog 36: „Sonstiges – Freitexteingabe“ */
    public const FUNKTION_FREITEXT = 99999;

    protected $table = 'person_gemeinde_aufgaben';

    protected $fillable = ['art', 'funktion', 'funktion_freitext', 'beginn', 'ende', 'inaktuell'];

    protected function casts(): array
    {
        return ['art' => 'integer', 'funktion' => 'integer', 'beginn' => 'date', 'ende' => 'date', 'inaktuell' => 'boolean'];
    }

    public function personGemeinde(): BelongsTo
    {
        return $this->belongsTo(PersonGemeinde::class, 'person_gemeinde_id');
    }

    /** z. B. „Jugendarbeit (ehrenamtlich)“ */
    public function bezeichnung(): string
    {
        $funktion = $this->funktion === self::FUNKTION_FREITEXT && $this->funktion_freitext
            ? $this->funktion_freitext
            : (Katalogwert::klartext(self::KATALOG_FUNKTION, $this->funktion) ?? $this->funktion_freitext ?? '?');
        $art = Katalogwert::klartext(self::KATALOG_ART, $this->art);

        return $funktion.($art ? ' ('.$art.')' : '');
    }

    public function protokollhinweis(): string
    {
        return ($this->personGemeinde?->protokollhinweis() ?? '?').': '.$this->bezeichnung();
    }
}

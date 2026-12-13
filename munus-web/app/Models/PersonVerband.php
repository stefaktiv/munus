<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Person in einem Verband (Munus 1: PersVER), mit Arbeitsbereich (Katalog 6) und Funktion
 * (Katalog 7). In Munus 1 standen beide als Klartext in der Tabelle.
 */
class PersonVerband extends Verknuepfung
{
    public const SEITEN = ['person_id' => [Person::class, 'person'], 'verband_id' => [Verband::class, 'verband']];

    public const KATALOG_ARBEITSBEREICH = 6;

    public const KATALOG_FUNKTION = 7;

    protected $table = 'person_verband';

    protected $fillable = ['person_id', 'verband_id', 'arbeitsbereich', 'funktion', 'vorstand', 'hauptamtlich',
        'stundenzahl', 'gewaehlt', 'letzte_wahl', 'seit', 'inaktuell', 'inaktuell_seit'];

    protected function casts(): array
    {
        return [
            'arbeitsbereich' => 'integer', 'funktion' => 'integer', 'vorstand' => 'boolean', 'hauptamtlich' => 'boolean',
            'stundenzahl' => 'integer', 'gewaehlt' => 'boolean', 'letzte_wahl' => 'date', 'seit' => 'date',
            'inaktuell' => 'boolean', 'inaktuell_seit' => 'date',
        ];
    }

    public function person(): BelongsTo
    {
        return $this->belongsTo(Person::class)->withTrashed();
    }

    public function verband(): BelongsTo
    {
        return $this->belongsTo(Verband::class)->withTrashed();
    }
}

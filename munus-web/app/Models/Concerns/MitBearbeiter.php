<?php

namespace App\Models\Concerns;

use App\Models\Benutzer;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\Auth;

/**
 * Füllt die Spalten angelegt_von und geaendert_von mit der ID des angemeldeten Benutzers.
 * Ohne Anmeldung (z. B. Import oder Musterdaten) bleiben sie leer, sofern sie nicht
 * ausdrücklich gesetzt werden.
 */
trait MitBearbeiter
{
    public static function bootMitBearbeiter(): void
    {
        static::creating(function ($modell): void {
            $id = Auth::id();
            if ($id !== null) {
                $modell->angelegt_von ??= $id;
                $modell->geaendert_von ??= $id;
            }
        });

        static::updating(function ($modell): void {
            $id = Auth::id();
            if ($id !== null && ! $modell->isDirty('geaendert_von')) {
                $modell->geaendert_von = $id;
            }
        });
    }

    public function angelegtVon(): BelongsTo
    {
        return $this->belongsTo(Benutzer::class, 'angelegt_von');
    }

    public function geaendertVon(): BelongsTo
    {
        return $this->belongsTo(Benutzer::class, 'geaendert_von');
    }
}

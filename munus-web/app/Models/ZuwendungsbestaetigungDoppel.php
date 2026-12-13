<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;

/**
 * Doppel einer Zuwendungsbestätigung (§ 50 Abs. 7 EStDV): das ausgegebene PDF, Base64 in der
 * Datenbank, mit SHA-256-Prüfsumme. Wird einmal angelegt und nie geändert oder gelöscht.
 *
 * @property int $zuwendungsbestaetigung_id
 * @property string $inhalt
 * @property string $pruefsumme
 * @property int $groesse
 * @property Carbon $angelegt_am
 */
class ZuwendungsbestaetigungDoppel extends Model
{
    public $timestamps = false;

    public $incrementing = false;

    protected $table = 'zuwendungsbestaetigungen_doppel';

    protected $primaryKey = 'zuwendungsbestaetigung_id';

    protected $guarded = [];

    protected function casts(): array
    {
        return ['angelegt_am' => 'datetime', 'groesse' => 'integer'];
    }

    protected static function booted(): void
    {
        static::updating(fn () => throw ValidationException::withMessages(['doppel' => 'Das Doppel einer Zuwendungsbestätigung lässt sich nicht ändern.']));
        static::deleting(fn () => throw ValidationException::withMessages(['doppel' => 'Das Doppel einer Zuwendungsbestätigung wird nie gelöscht.']));
    }

    public static function speichern(Zuwendungsbestaetigung $bestaetigung, string $pdf): self
    {
        return static::query()->create(['zuwendungsbestaetigung_id' => $bestaetigung->id, 'inhalt' => base64_encode($pdf),
            'pruefsumme' => hash('sha256', $pdf), 'groesse' => strlen($pdf), 'angelegt_am' => now()]);
    }

    public function zuwendungsbestaetigung(): BelongsTo
    {
        return $this->belongsTo(Zuwendungsbestaetigung::class);
    }

    /** Das PDF; bricht ab, wenn die Prüfsumme nicht passt. */
    public function pdf(): string
    {
        $pdf = (string) base64_decode($this->inhalt, true);
        if (! hash_equals($this->pruefsumme, hash('sha256', $pdf))) {
            throw ValidationException::withMessages(['doppel' => 'Das Doppel ist beschädigt (Prüfsumme stimmt nicht).']);
        }

        return $pdf;
    }
}

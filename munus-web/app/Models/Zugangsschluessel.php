<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Passkey eines Benutzers (WebAuthn). Gespeichert sind nur Kennung, öffentlicher Schlüssel und
 * Zähler; die Prüfung übernimmt App\Sicherheit\Passkeys.
 *
 * @property int $id
 * @property int $benutzer_id
 * @property string $bezeichnung
 * @property string $kennung
 * @property string $daten
 * @property Carbon|null $zuletzt_genutzt_am
 * @property Carbon|null $angelegt_am
 */
class Zugangsschluessel extends Modell
{
    protected $table = 'zugangsschluessel';

    protected $fillable = ['benutzer_id', 'bezeichnung', 'kennung', 'daten', 'zuletzt_genutzt_am'];

    /** Der Schlüssel erscheint im Protokoll nur als „geändert“. */
    protected $hidden = ['daten'];

    protected function casts(): array
    {
        return ['zuletzt_genutzt_am' => 'datetime'];
    }

    public function benutzer(): BelongsTo
    {
        return $this->belongsTo(Benutzer::class);
    }

    public function protokollhinweis(): string
    {
        return ($this->benutzer?->name() ?? '?').': Passkey „'.$this->bezeichnung.'“';
    }
}

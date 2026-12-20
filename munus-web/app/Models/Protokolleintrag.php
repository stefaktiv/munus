<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Ein Eintrag im Änderungsprotokoll. Einträge werden nur angelegt, nie geändert.
 *
 * @property int $id
 * @property Carbon $zeitpunkt
 * @property int|null $benutzer_id
 * @property string $aktion
 * @property string $tabelle
 * @property int|null $datensatz_id
 * @property array<string, mixed>|null $aenderungen
 * @property string|null $hinweis
 */
class Protokolleintrag extends Model
{
    public const ANGELEGT = 'angelegt';

    public const GEAENDERT = 'geaendert';

    public const GELOESCHT = 'geloescht';

    public const ZUGEORDNET = 'zugeordnet';

    public const ENTFERNT = 'entfernt';

    /** Vertrauliche Liste erstellt (z. B. Krankheiten). */
    public const AUSGEGEBEN = 'ausgegeben';

    /** Anmeldung mit Passkey */
    public const ANGEMELDET = 'angemeldet';

    public $timestamps = false;

    protected $table = 'protokoll';

    protected $guarded = ['id'];

    protected function casts(): array
    {
        return [
            'zeitpunkt' => 'datetime',
            'aenderungen' => 'array',
        ];
    }

    public function benutzer(): BelongsTo
    {
        return $this->belongsTo(Benutzer::class);
    }
}

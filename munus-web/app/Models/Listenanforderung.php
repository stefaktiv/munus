<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Teilnehmerlistenanforderung aus der Onlinekomponente (Munus 1: TLA_XML): welche Liste für
 * welche Freizeit angefordert wurde und was Munus damit gemacht hat.
 *
 * @property int $id
 * @property int $online_id
 * @property int|null $freizeit_id
 * @property string $listenart
 * @property Carbon|null $angefordert_am
 * @property string $stand
 * @property string|null $meldung
 * @property int|null $mailversand_id
 */
class Listenanforderung extends Modell
{
    public const VERSENDET = 'versendet';

    public const LEER = 'leer';

    public const UNBEKANNT = 'unbekannt';

    public const ABGELEHNT = 'abgelehnt';

    public const FEHLER = 'fehler';

    public const STAENDE = [
        self::VERSENDET => 'versendet',
        self::LEER => 'versendet, Liste leer',
        self::UNBEKANNT => 'Liste unbekannt',
        self::ABGELEHNT => 'abgelehnt',
        self::FEHLER => 'Fehler',
    ];

    protected $table = 'listenanforderungen';

    protected $fillable = ['online_id', 'freizeit_id', 'listenart', 'angefordert_am', 'stand', 'meldung', 'mailversand_id'];

    protected function casts(): array
    {
        return ['angefordert_am' => 'datetime', 'online_id' => 'integer', 'freizeit_id' => 'integer', 'mailversand_id' => 'integer'];
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class)->withTrashed();
    }

    public function mailversand(): BelongsTo
    {
        return $this->belongsTo(Mailversand::class);
    }
}

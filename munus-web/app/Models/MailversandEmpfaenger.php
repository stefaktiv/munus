<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Ein Empfänger einer Serienmail mit Stand des Versands. Ohne Änderungsprotokoll: der Stand
 * selbst ist das Protokoll.
 *
 * @property int $id
 * @property int $mailversand_id
 * @property string $empfaenger_typ
 * @property int $empfaenger_id
 * @property string $name
 * @property string $adresse
 * @property array<string, string|null>|null $platzhalter
 * @property string $stand
 * @property string|null $fehler
 * @property Carbon|null $gesendet_am
 * @property string|null $link
 * @property Carbon|null $geaendert_am
 */
class MailversandEmpfaenger extends Model
{
    public const WARTEND = 'wartend';

    public const IN_ARBEIT = 'in_arbeit';

    public const GESENDET = 'gesendet';

    public const FEHLER = 'fehler';

    public const STAENDE = [
        self::WARTEND => ['wartet', 'gray'],
        self::IN_ARBEIT => ['wird gesendet', 'info'],
        self::GESENDET => ['gesendet', 'success'],
        self::FEHLER => ['Fehler', 'danger'],
    ];

    public const CREATED_AT = 'angelegt_am';

    public const UPDATED_AT = 'geaendert_am';

    protected $table = 'mailversand_empfaenger';

    protected $fillable = ['empfaenger_typ', 'empfaenger_id', 'name', 'adresse', 'kopie_an', 'platzhalter', 'stand', 'fehler', 'gesendet_am', 'link'];

    protected function casts(): array
    {
        return ['platzhalter' => 'array', 'gesendet_am' => 'datetime', 'empfaenger_id' => 'integer'];
    }

    public function mailversand(): BelongsTo
    {
        return $this->belongsTo(Mailversand::class);
    }
}

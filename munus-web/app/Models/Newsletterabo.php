<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Abo eines Newsletters an einer E-Mail-Adresse (Munus 1: EmailNL). Ein beendetes Abo hat ein Ende.
 *
 * @property int $id
 * @property int $newsletter_id
 * @property int $emailadresse_id
 * @property Carbon|null $beginn
 * @property Carbon|null $ende
 * @property string $quelle
 */
class Newsletterabo extends Modell
{
    public const MANUELL = 'manuell';

    public const ONLINE = 'onlinekomponente';

    protected $table = 'newsletterabos';

    protected $fillable = ['newsletter_id', 'emailadresse_id', 'beginn', 'ende', 'quelle'];

    protected $attributes = ['quelle' => self::MANUELL];

    protected function casts(): array
    {
        return ['beginn' => 'date', 'ende' => 'date', 'newsletter_id' => 'integer', 'emailadresse_id' => 'integer'];
    }

    public function newsletter(): BelongsTo
    {
        return $this->belongsTo(Newsletter::class);
    }

    public function emailadresse(): BelongsTo
    {
        return $this->belongsTo(Emailadresse::class);
    }

    public function protokollhinweis(): string
    {
        return ($this->newsletter?->titel ?? '?').': '.($this->emailadresse?->adresse ?? '?');
    }
}

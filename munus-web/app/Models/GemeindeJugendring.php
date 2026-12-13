<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Gemeinde in einem Jugendring (Munus 1: GmdJUR): Mitgliedschaft und Vertretung.
 */
class GemeindeJugendring extends Verknuepfung
{
    public const SEITEN = ['gemeinde_id' => [Gemeinde::class, 'gemeinde'], 'jugendring_id' => [Jugendring::class, 'jugendring']];

    protected $table = 'gemeinde_jugendring';

    protected $fillable = ['gemeinde_id', 'jugendring_id', 'mitglied', 'mitglied_seit', 'mitgliedschaft_beantragt',
        'mitgliedschaft_beendet', 'beendet_seit', 'alleiniger_vertreter', 'weitere_vertreter', 'hinweistext'];

    protected function casts(): array
    {
        return [
            'mitglied' => 'boolean', 'mitglied_seit' => 'date', 'mitgliedschaft_beantragt' => 'boolean',
            'mitgliedschaft_beendet' => 'boolean', 'beendet_seit' => 'date', 'alleiniger_vertreter' => 'boolean',
        ];
    }

    public function gemeinde(): BelongsTo
    {
        return $this->belongsTo(Gemeinde::class)->withTrashed();
    }

    public function jugendring(): BelongsTo
    {
        return $this->belongsTo(Jugendring::class)->withTrashed();
    }

    /** Mitglied, beantragt, beendet oder keine Mitgliedschaft */
    public function status(): string
    {
        return match (true) {
            $this->mitgliedschaft_beendet => 'Mitgliedschaft beendet',
            $this->mitglied => 'Mitglied',
            $this->mitgliedschaft_beantragt => 'Mitgliedschaft beantragt',
            default => 'kein Mitglied',
        };
    }
}

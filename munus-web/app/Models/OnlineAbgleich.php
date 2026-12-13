<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Protokoll eines Abgleichs mit der Onlinekomponente: was übertragen wurde, ob es geklappt hat
 * und wer es ausgelöst hat. Enthält keine Personendaten.
 *
 * @property int $id
 * @property string $art
 * @property int|null $freizeit_id
 * @property bool $erfolgreich
 * @property int $anzahl
 * @property string|null $meldung
 */
class OnlineAbgleich extends Model
{
    public const CREATED_AT = 'angelegt_am';

    public const UPDATED_AT = 'geaendert_am';

    public const ARTEN = [
        'verbindungstest' => 'Verbindungstest',
        'kataloge' => 'Katalogwerte hochgeladen',
        'freizeit' => 'Freizeit hochgeladen',
        'freizeit_entfernen' => 'Freizeit entfernt',
        'verbandsliste' => 'Verbandsliste hochgeladen',
        'anmeldungen' => 'Anmeldungen abgeholt',
        'rueckmeldungen' => 'Rückmeldungen abgeholt',
        'listenanforderungen' => 'Listenanforderungen abgeholt',
        'newsletter' => 'Newsletter hochgeladen',
        'newsletterabos' => 'Newsletterabos abgeholt',
        'newslettersperren' => 'Newslettersperren abgeholt',
        'mitarbeiteraktualisierung' => 'Gemeindemitarbeiter um Aktualisierung gebeten',
        'mitarbeiterrueckmeldungen' => 'Rückmeldungen der Gemeindemitarbeiter abgeholt',
    ];

    protected $table = 'online_abgleiche';

    protected $fillable = ['art', 'freizeit_id', 'erfolgreich', 'anzahl', 'meldung', 'angelegt_von'];

    protected function casts(): array
    {
        return ['erfolgreich' => 'boolean', 'anzahl' => 'integer'];
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class)->withTrashed();
    }

    public function benutzer(): BelongsTo
    {
        return $this->belongsTo(Benutzer::class, 'angelegt_von');
    }
}

<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Antwort eines Gemeindemitarbeiters auf die Bitte um Aktualisierung (Munus 1: PersGmd_XML).
 * „Aktuell“, „arbeitet nicht mehr mit“ und „keine Rückmeldung“ erledigt Munus beim Abholen
 * selbst; gemeldete Änderungen bleiben offen, bis sie geprüft und übernommen oder verworfen sind.
 *
 * @property int $id
 * @property int|null $person_gemeinde_id
 * @property int $online_id
 * @property int $status
 * @property string $stand
 * @property Carbon|null $rueckgemeldet_am
 * @property array<string, mixed>|null $daten
 * @property string|null $ergebnis
 * @property Carbon|null $erledigt_am
 * @property int|null $erledigt_von
 */
class Mitarbeiterrueckmeldung extends Modell
{
    public const AKTUELL = 1;

    public const GEAENDERT = 2;

    public const INAKTUELL = 3;

    public const OHNE_ANTWORT = 4;

    public const STATUS = [
        self::AKTUELL => 'Angaben sind aktuell',
        self::GEAENDERT => 'Änderungen gemeldet',
        self::INAKTUELL => 'arbeitet nicht mehr mit',
        self::OHNE_ANTWORT => 'keine Rückmeldung',
    ];

    public const OFFEN = 'offen';

    public const UEBERNOMMEN = 'uebernommen';

    public const VERWORFEN = 'verworfen';

    public const ERLEDIGT = 'erledigt';

    public const STAENDE = [
        self::OFFEN => 'offen',
        self::UEBERNOMMEN => 'übernommen',
        self::VERWORFEN => 'verworfen',
        self::ERLEDIGT => 'automatisch erledigt',
    ];

    protected $table = 'mitarbeiterrueckmeldungen';

    protected $fillable = ['person_gemeinde_id', 'online_id', 'status', 'stand', 'rueckgemeldet_am', 'daten', 'ergebnis', 'erledigt_am', 'erledigt_von'];

    protected $hidden = ['daten'];

    protected function casts(): array
    {
        return ['status' => 'integer', 'online_id' => 'integer', 'rueckgemeldet_am' => 'date', 'daten' => 'encrypted:array',
            'erledigt_am' => 'datetime'];
    }

    public function personGemeinde(): BelongsTo
    {
        return $this->belongsTo(PersonGemeinde::class);
    }

    public function protokollhinweis(): string
    {
        return 'Rückmeldung: '.($this->personGemeinde?->protokollhinweis() ?? '?');
    }
}

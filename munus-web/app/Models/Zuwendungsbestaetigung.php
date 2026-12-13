<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\Relations\MorphTo;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;

/**
 * Eintrag im Register der Zuwendungsbestätigungen (neu gegenüber Munus 1, Befund B10).
 * Ausgestellt, ersetzt und zurückgezogen wird über App\Buchhaltung\Zuwendungen. Einträge
 * werden nie gelöscht; nach dem Ausstellen ändern sich nur Stand und Rückzugsangaben.
 *
 * @property int $id
 * @property int $jahr
 * @property int $laufnummer
 * @property string $nummer
 * @property string $empfaenger_typ
 * @property int $empfaenger_id
 * @property string $empfaenger_name
 * @property string|null $empfaenger_anschrift
 * @property Carbon $beginn
 * @property Carbon $ende
 * @property string $betrag
 * @property bool $einzelbestaetigung
 * @property string $vorlage
 * @property string $stand
 * @property int|null $ersetzt_id
 * @property Carbon|null $zurueckgezogen_am
 * @property string|null $zurueckgezogen_grund
 * @property Carbon $angelegt_am
 * @property int|null $angelegt_von
 */
class Zuwendungsbestaetigung extends Modell
{
    public const GUELTIG = 'gueltig';

    public const ERSETZT = 'ersetzt';

    public const ZURUECKGEZOGEN = 'zurueckgezogen';

    /** Stand => [Bezeichnung, Farbe] */
    public const STAENDE = [
        self::GUELTIG => ['gültig', 'success'],
        self::ERSETZT => ['ersetzt', 'warning'],
        self::ZURUECKGEZOGEN => ['zurückgezogen', 'danger'],
    ];

    /** Nach dem Ausstellen änderbar. */
    private const AENDERBAR = ['stand', 'zurueckgezogen_am', 'zurueckgezogen_grund', 'geaendert_am', 'geaendert_von'];

    protected $table = 'zuwendungsbestaetigungen';

    protected $fillable = ['jahr', 'laufnummer', 'nummer', 'empfaenger_typ', 'empfaenger_id', 'empfaenger_name',
        'empfaenger_anschrift', 'beginn', 'ende', 'betrag', 'einzelbestaetigung', 'vorlage', 'ersetzt_id'];

    protected $attributes = ['stand' => self::GUELTIG, 'einzelbestaetigung' => false];

    protected function casts(): array
    {
        return ['jahr' => 'integer', 'laufnummer' => 'integer', 'beginn' => 'date', 'ende' => 'date', 'betrag' => 'decimal:2',
            'einzelbestaetigung' => 'boolean', 'zurueckgezogen_am' => 'datetime'];
    }

    protected static function booted(): void
    {
        static::updating(function (self $z): void {
            if (array_diff(array_keys($z->getDirty()), self::AENDERBAR) !== []) {
                throw ValidationException::withMessages(['zuwendungsbestaetigung' => 'Eine ausgestellte Zuwendungsbestätigung lässt sich nicht ändern, nur ersetzen oder zurückziehen.']);
            }
        });
        static::deleting(function (): void {
            throw ValidationException::withMessages(['zuwendungsbestaetigung' => 'Zuwendungsbestätigungen werden nie gelöscht.']);
        });
    }

    public function empfaenger(): MorphTo
    {
        return $this->morphTo('empfaenger', 'empfaenger_typ', 'empfaenger_id');
    }

    public function buchungen(): BelongsToMany
    {
        return $this->belongsToMany(Buchung::class, 'zuwendungsbestaetigung_buchung')->withTrashed()->orderBy('datum')->orderBy('buchungen.id');
    }

    /** Die Bestätigung, die diese ersetzt. */
    public function ersetzt(): BelongsTo
    {
        return $this->belongsTo(self::class, 'ersetzt_id');
    }

    /** Die Bestätigung, die diese ersetzt hat. */
    public function ersetztDurch(): HasOne
    {
        return $this->hasOne(self::class, 'ersetzt_id');
    }

    public function doppel(): HasOne
    {
        return $this->hasOne(ZuwendungsbestaetigungDoppel::class);
    }

    public function angelegtVon(): BelongsTo
    {
        return $this->belongsTo(Benutzer::class, 'angelegt_von');
    }

    public function istGueltig(): bool
    {
        return $this->stand === self::GUELTIG;
    }

    public function dateiname(): string
    {
        return 'zuwendungsbestaetigung-'.$this->nummer.'.pdf';
    }

    public function protokollhinweis(): string
    {
        return 'Zuwendungsbestätigung '.$this->nummer.' '.$this->empfaenger_name;
    }
}

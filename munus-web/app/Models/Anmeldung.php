<?php

namespace App\Models;

use App\Buchhaltung\Teilnehmerkonto;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;

/**
 * Teilnehmer oder Mitarbeiter einer Freizeit (Munus 1: PersFZ).
 *
 * Status aus Katalog 3: unter 300 Teilnehmer (auch Begleitpersonen), ab 300 Mitarbeiter.
 * Eine Absage kommt vom Veranstalter (mit Grund), eine Stornierung von der Person selbst.
 * Teilnehmer, die weder abgesagt noch storniert sind und nicht auf der Warteliste stehen,
 * belegen einen Platz.
 *
 * @property int $id
 * @property int $person_id
 * @property int $freizeit_id
 * @property int $status
 * @property list<int>|null $aufgaben
 * @property Carbon|null $angemeldet_am
 * @property bool $warteliste
 * @property bool $absage
 * @property bool $stornierung
 */
class Anmeldung extends Verknuepfung
{
    public const SEITEN = ['person_id' => [Person::class, 'person'], 'freizeit_id' => [Freizeit::class, 'freizeit']];

    public const KATALOG_STATUS = 3;

    public const KATALOG_AUFMERKSAM = 44;

    public const KATALOG_AUFGABE = 49;

    public const STATUS_TEILNEHMER = 100;

    public const STATUS_BEGLEITPERSON = 200;

    /** Ab diesem Wert zählt die Person als Mitarbeiter. */
    public const STATUS_MITARBEITER = 300;

    public const AUFGABE_FREIZEITLEITER = 10;

    /** Stand der Anmeldung => [Bezeichnung, Farbe] */
    public const STAENDE = [
        'angemeldet' => ['angemeldet', 'success'],
        'warteliste' => ['Warteliste', 'warning'],
        'abgesagt' => ['abgesagt', 'danger'],
        'storniert' => ['storniert', 'danger'],
    ];

    protected $table = 'anmeldungen';

    protected $fillable = ['person_id', 'freizeit_id', 'status', 'aufgaben', 'fuehrungszeugnis_befreit', 'angemeldet_am', 'warteliste',
        'absage', 'absage_am', 'absage_grund', 'stornierung', 'stornierung_am', 'stornierung_bestaetigt_am',
        'spaetere_anreise', 'fruehere_abreise',
        'teilnahmebestaetigung', 'teilnahmebestaetigung_am', 'teilnahmebestaetigung_per_post',
        'freizeitbrief', 'freizeitbrief_am', 'elternbestaetigung', 'elternbestaetigung_angefordert_am', 'mahnstufe', 'angemahnt_am', 'empfang_bestaetigt_am',
        'gruppenanmeldung', 'gruppenanmeldung_durch', 'aufmerksam', 'quelle', 'hinweistext', 'anwesend'];

    protected $attributes = ['status' => self::STATUS_TEILNEHMER];

    protected function casts(): array
    {
        return [
            'status' => 'integer', 'aufgaben' => 'array', 'aufmerksam' => 'integer',
            'angemeldet_am' => 'datetime', 'spaetere_anreise' => 'datetime', 'fruehere_abreise' => 'datetime',
            'absage_am' => 'date', 'stornierung_am' => 'date', 'stornierung_bestaetigt_am' => 'date',
            'teilnahmebestaetigung_am' => 'date', 'freizeitbrief_am' => 'date', 'elternbestaetigung_angefordert_am' => 'date', 'empfang_bestaetigt_am' => 'datetime',
            'mahnstufe' => 'integer', 'angemahnt_am' => 'date',
            'warteliste' => 'boolean', 'fuehrungszeugnis_befreit' => 'boolean', 'absage' => 'boolean', 'stornierung' => 'boolean',
            'teilnahmebestaetigung' => 'boolean', 'teilnahmebestaetigung_per_post' => 'boolean', 'freizeitbrief' => 'boolean',
            'elternbestaetigung' => 'boolean', 'gruppenanmeldung' => 'boolean', 'anwesend' => 'boolean',
        ];
    }

    protected static function booted(): void
    {
        parent::booted();

        // Buchungen: Mit EÜR-Buchungen oder gesperrten Buchungen bleibt die Anmeldung; sonst
        // erhalten ihre Forderungen und Planwerte einen Löschvermerk.
        static::deleting(function (Anmeldung $anmeldung): void {
            if (($grund = Buchung::loeschsperre($anmeldung)) !== null) {
                throw ValidationException::withMessages(['loeschen' => $grund]);
            }
            Buchung::query()->where('anmeldung_id', $anmeldung->id)->get()->each->delete();
        });

        // Forderungen wie in Munus 1 automatisch buchen
        static::created(fn (Anmeldung $anmeldung) => Teilnehmerkonto::anmeldungAngelegt($anmeldung));

        static::saving(function (Anmeldung $anmeldung): void {
            $anmeldung->angemeldet_am ??= now();
            if ($anmeldung->aufgaben === []) {
                $anmeldung->aufgaben = null;
            }
            // Datum zu Absage und Stornierung mitführen
            foreach (['absage' => 'absage_am', 'stornierung' => 'stornierung_am'] as $feld => $datum) {
                if ($anmeldung->isDirty($feld)) {
                    $anmeldung->{$datum} = $anmeldung->{$feld} ? ($anmeldung->{$datum} ?? today()) : null;
                }
            }
            if (! $anmeldung->absage) {
                $anmeldung->absage_grund = null;
            }
            if (! $anmeldung->stornierung) {
                $anmeldung->stornierung_bestaetigt_am = null;
            }
            // Munus 1: Eine „spätere“ Anreise zum Beginn der Freizeit ist keine.
            $beginn = $anmeldung->freizeit?->beginn;
            if ($anmeldung->isDirty('spaetere_anreise') && $anmeldung->spaetere_anreise && $beginn
                && $anmeldung->spaetere_anreise->lte($beginn)) {
                $anmeldung->spaetere_anreise = null;
            }
        });
    }

    public function person(): BelongsTo
    {
        return $this->belongsTo(Person::class)->withTrashed();
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class)->withTrashed();
    }

    public function zuordnungen(): HasMany
    {
        return $this->hasMany(AnmeldungRessource::class);
    }

    /** Aktuell zugeordnete Ressourcen (Gruppe und gewählte Auswahlmöglichkeiten). */
    public function ressourcen(): BelongsToMany
    {
        return $this->belongsToMany(Ressource::class, 'anmeldung_ressource')->wherePivot('inaktuell', false);
    }

    public function istMitarbeiter(): bool
    {
        return $this->status >= self::STATUS_MITARBEITER;
    }

    /**
     * Stand des Führungszeugnisses für diese Anmeldung (Schlüssel aus Fuehrungszeugnis::STAENDE),
     * geprüft zum Beginn der Freizeit. null, wenn keines nötig ist: kein Mitarbeiter, abgesagt
     * oder storniert, oder die Freizeit verlangt keines (oder es ist noch nicht entschieden).
     */
    public function fuehrungszeugnisStand(): ?string
    {
        if (! $this->istMitarbeiter() || $this->absage || $this->stornierung || ! $this->freizeit?->fuehrungszeugnis_erforderlich) {
            return null;
        }
        if ($this->fuehrungszeugnis_befreit) {
            return 'befreit';
        }
        $zeugnis = $this->person?->fuehrungszeugnisse()->first();
        $stichtag = $this->freizeit->beginn && $this->freizeit->beginn->isFuture() ? $this->freizeit->beginn->copy()->startOfDay() : today();

        return $zeugnis?->stand($stichtag) ?? 'fehlt';
    }

    /** Ein Schlüssel aus STAENDE. */
    public function stand(): string
    {
        return match (true) {
            $this->stornierung => 'storniert',
            $this->absage => 'abgesagt',
            $this->warteliste => 'warteliste',
            default => 'angemeldet',
        };
    }

    /** Belegt die Anmeldung einen Teilnehmerplatz? */
    public function belegtPlatz(): bool
    {
        return ! $this->istMitarbeiter() && $this->stand() === 'angemeldet';
    }

    /** Klartexte der Aufgaben, z. B. ['Freizeitleiter', 'Küche']. @return list<string> */
    public function aufgabentexte(): array
    {
        return array_values(array_filter(array_map(
            fn (int $wert): ?string => Katalogwert::klartext(self::KATALOG_AUFGABE, $wert),
            $this->aufgaben ?? [],
        )));
    }

    // ------------------------------------------------------------ Abfragen

    /** @param  Builder<static>  $query */
    public function scopeTeilnehmer(Builder $query): void
    {
        $query->where($query->qualifyColumn('status'), '<', self::STATUS_MITARBEITER);
    }

    /** @param  Builder<static>  $query */
    public function scopeMitarbeiter(Builder $query): void
    {
        $query->where($query->qualifyColumn('status'), '>=', self::STATUS_MITARBEITER);
    }

    /** Weder abgesagt noch storniert. @param  Builder<static>  $query */
    public function scopeGueltig(Builder $query): void
    {
        $query->where($query->qualifyColumn('absage'), false)->where($query->qualifyColumn('stornierung'), false);
    }

    /** Gültig und nicht auf der Warteliste. @param  Builder<static>  $query */
    public function scopeAngemeldet(Builder $query): void
    {
        $query->gueltig()->where($query->qualifyColumn('warteliste'), false);
    }

    /** @param  Builder<static>  $query */
    public function scopeAufWarteliste(Builder $query): void
    {
        $query->gueltig()->where($query->qualifyColumn('warteliste'), true);
    }

    /** @param  Builder<static>  $query */
    public function scopeMitStand(Builder $query, string $stand): void
    {
        match ($stand) {
            'angemeldet' => $query->angemeldet(),
            'warteliste' => $query->aufWarteliste(),
            'abgesagt' => $query->where($query->qualifyColumn('absage'), true)->where($query->qualifyColumn('stornierung'), false),
            'storniert' => $query->where($query->qualifyColumn('stornierung'), true),
            default => null,
        };
    }
}

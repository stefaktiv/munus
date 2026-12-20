<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * Ressource einer Freizeit (Munus 1: Ressourcen): eine Gruppe (Kategorie 100) oder eine
 * Auswahlmöglichkeit einer Option (Kategorie 200). Zielgruppe aus Katalog 4, Plätze gesamt
 * oder getrennt nach Geschlecht. Eine Gruppe kann einen Gruppenleiter und eine Gemeinde haben.
 *
 * @property int $id
 * @property int $freizeit_id
 * @property int|null $freizeitoption_id
 * @property int $kategorie
 * @property string $titel
 * @property int $zielgruppe
 * @property int|null $max_gesamt
 * @property bool $geschlecht_egal
 * @property int|null $max_maennlich
 * @property int|null $max_weiblich
 * @property bool $nur_maennlich
 * @property bool $nur_weiblich
 * @property string $aufpreis
 * @property bool $aktuell
 */
class Ressource extends Modell
{
    public const KATALOG_ZIELGRUPPE = 4;

    public const KATALOG_KATEGORIE = 28;

    public const KATEGORIE_GRUPPE = 100;

    public const KATEGORIE_AUSWAHL = 200;

    /** Katalog 4: Zielgruppe => erlaubt für [Teilnehmer, Begleitpersonen, Mitarbeiter] */
    private const ZIELGRUPPEN = [
        0 => [true, true, true], 1 => [true, false, false], 2 => [false, true, false], 3 => [true, true, false],
        4 => [false, false, true], 5 => [true, false, true], 6 => [false, true, true], 7 => [true, true, true],
    ];

    protected $table = 'ressourcen';

    protected $fillable = ['freizeit_id', 'freizeitoption_id', 'kategorie', 'titel', 'beschreibung', 'sortierung', 'zielgruppe',
        'max_gesamt', 'geschlecht_egal', 'max_maennlich', 'max_weiblich', 'nur_maennlich', 'nur_weiblich',
        'person_id', 'gemeinde_id', 'aufpreis', 'aktuell', 'zugangscode', 'online_gesperrt'];

    protected $attributes = ['kategorie' => self::KATEGORIE_AUSWAHL, 'zielgruppe' => 7, 'geschlecht_egal' => true, 'aktuell' => true, 'aufpreis' => 0];

    protected function casts(): array
    {
        return [
            'kategorie' => 'integer', 'sortierung' => 'integer', 'zielgruppe' => 'integer',
            'max_gesamt' => 'integer', 'max_maennlich' => 'integer', 'max_weiblich' => 'integer',
            'geschlecht_egal' => 'boolean', 'nur_maennlich' => 'boolean', 'nur_weiblich' => 'boolean',
            'aufpreis' => 'decimal:2', 'aktuell' => 'boolean', 'online_gesperrt' => 'boolean',
        ];
    }

    protected static function booted(): void
    {
        // Eine Auswahlmöglichkeit gehört immer zur Freizeit ihrer Option.
        static::saving(function (Ressource $ressource): void {
            if ($ressource->freizeitoption_id && ! $ressource->freizeit_id) {
                $ressource->freizeit_id = Freizeitoption::query()->find($ressource->freizeitoption_id)?->freizeit_id;
            }
        });
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class)->withTrashed();
    }

    public function option(): BelongsTo
    {
        return $this->belongsTo(Freizeitoption::class, 'freizeitoption_id');
    }

    /** Gruppenleiter */
    public function person(): BelongsTo
    {
        return $this->belongsTo(Person::class)->withTrashed();
    }

    public function gemeinde(): BelongsTo
    {
        return $this->belongsTo(Gemeinde::class)->withTrashed();
    }

    public function zuordnungen(): HasMany
    {
        return $this->hasMany(AnmeldungRessource::class);
    }

    /** @param  Builder<static>  $query */
    public function scopeGruppen(Builder $query): void
    {
        $query->where('kategorie', self::KATEGORIE_GRUPPE);
    }

    /**
     * Belegung: aktuelle Zuordnungen von Anmeldungen, die weder abgesagt noch storniert sind.
     *
     * @return array{gesamt: int, maennlich: int, weiblich: int}
     */
    public function belegung(): array
    {
        $zeilen = $this->zuordnungen()->where('anmeldung_ressource.inaktuell', false)
            ->join('anmeldungen', 'anmeldungen.id', '=', 'anmeldung_ressource.anmeldung_id')
            ->join('personen', 'personen.id', '=', 'anmeldungen.person_id')
            ->where('anmeldungen.absage', false)->where('anmeldungen.stornierung', false)
            ->selectRaw('personen.geschlecht, count(*) as anzahl')->groupBy('personen.geschlecht')
            ->toBase()->pluck('anzahl', 'geschlecht');

        return [
            'gesamt' => (int) $zeilen->sum(),
            'maennlich' => (int) ($zeilen[Person::GESCHLECHT_MAENNLICH] ?? 0),
            'weiblich' => (int) ($zeilen[Person::GESCHLECHT_WEIBLICH] ?? 0),
        ];
    }

    /** z. B. „3 / 10“ oder „3“ */
    public function belegungstext(): string
    {
        return $this->belegung()['gesamt'].($this->max_gesamt ? ' / '.$this->max_gesamt : '');
    }

    /**
     * Freie Plätze wie in Munus 1 (frei_gesamt, frei_männlich, frei_weiblich); null = unbegrenzt.
     * Nach Geschlecht nur, wenn die Plätze nicht unabhängig vom Geschlecht sind.
     *
     * @param  array{gesamt: int, maennlich: int, weiblich: int}|null  $belegung
     * @return array{gesamt: int|null, maennlich: int|null, weiblich: int|null}
     */
    public function frei(?array $belegung = null): array
    {
        $b = $belegung ?? $this->belegung();
        $gesamt = $this->max_gesamt ? max(0, $this->max_gesamt - $b['gesamt']) : null;
        $teil = fn (?int $max, int $belegt): ?int => $this->geschlecht_egal || ! $max ? $gesamt : max(0, min($max - $belegt, $gesamt ?? PHP_INT_MAX));

        return ['gesamt' => $gesamt, 'maennlich' => $teil($this->max_maennlich, $b['maennlich']), 'weiblich' => $teil($this->max_weiblich, $b['weiblich'])];
    }

    /** „1 Mitglied“, „3 Mitglieder“ */
    public static function mitglieder(self $gruppe): string
    {
        $n = $gruppe->belegung()['gesamt'];

        return $n.($n === 1 ? ' Mitglied' : ' Mitglieder');
    }

    /** z. B. „3 frei“ oder „3 frei (♂ 1, ♀ 2)“; leer bei unbegrenzten Plätzen */
    public function freitext(): string
    {
        $f = $this->frei();
        if ($f['gesamt'] === null && $this->geschlecht_egal) {
            return '';
        }
        $text = $f['gesamt'] === null ? 'Plätze' : $f['gesamt'].' frei';

        return $this->geschlecht_egal ? $text : $text.' (♂ '.($f['maennlich'] ?? '–').', ♀ '.($f['weiblich'] ?? '–').')';
    }

    /** Darf diese Anmeldung die Ressource wählen (Zielgruppe und Geschlecht)? */
    public function passtZu(Anmeldung $anmeldung): bool
    {
        $spalte = match (true) {
            $anmeldung->istMitarbeiter() => 2,
            $anmeldung->status >= Anmeldung::STATUS_BEGLEITPERSON => 1,
            default => 0,
        };
        if (! (self::ZIELGRUPPEN[$this->zielgruppe] ?? self::ZIELGRUPPEN[7])[$spalte]) {
            return false;
        }
        $geschlecht = $anmeldung->person?->geschlecht;

        return ! ($this->nur_maennlich && $geschlecht !== Person::GESCHLECHT_MAENNLICH)
            && ! ($this->nur_weiblich && $geschlecht !== Person::GESCHLECHT_WEIBLICH);
    }

    /** Ist für eine Person dieses Geschlechts noch ein Platz frei? */
    public function hatPlatzFuer(?int $geschlecht): bool
    {
        $b = $this->belegung();
        if ($this->max_gesamt && $b['gesamt'] >= $this->max_gesamt) {
            return false;
        }
        if ($this->geschlecht_egal) {
            return true;
        }

        return match ($geschlecht) {
            Person::GESCHLECHT_MAENNLICH => ! $this->max_maennlich || $b['maennlich'] < $this->max_maennlich,
            Person::GESCHLECHT_WEIBLICH => ! $this->max_weiblich || $b['weiblich'] < $this->max_weiblich,
            default => true,
        };
    }

    public function protokollhinweis(): string
    {
        return ($this->freizeit?->protokollhinweis() ?? '?').': '.($this->option ? $this->option->titel.' – ' : '').$this->titel;
    }
}

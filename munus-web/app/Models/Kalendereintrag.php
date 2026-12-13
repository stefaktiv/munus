<?php

namespace App\Models;

use App\Kalender\Serie;
use App\Models\Pivots\KalendereintragPerson;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Carbon;

/**
 * Eintrag im Kalender (Munus 1: Kalender): ein Termin oder eine Serie, verknüpft mit Personen.
 * Typ aus Katalog 45, Serienmuster aus Katalog 46 (siehe App\Kalender\Serie).
 *
 * @property int $id
 * @property string|null $uid
 * @property string $titel
 * @property int|null $typ
 * @property string|null $ort
 * @property Carbon $beginn_datum
 * @property string|null $beginn_zeit
 * @property Carbon|null $ende_datum
 * @property string|null $ende_zeit
 * @property bool $ganztaegig
 * @property bool $unscharf
 * @property bool $serie
 * @property int|null $serienmuster
 * @property int|null $serie_intervall
 * @property int|null $serie_wochentage
 * @property int|null $serie_tag
 * @property int|null $serie_monat
 * @property int|null $serie_instanz
 * @property int|null $serie_anzahl
 * @property Carbon|null $serie_ende
 * @property string|null $beschreibung
 */
class Kalendereintrag extends Modell
{
    public const KATALOG_TYP = 45;

    public const KATALOG_SERIENMUSTER = 46;

    /** Felder der Serie, die ohne Serie leer bleiben */
    public const SERIENFELDER = ['serienmuster', 'serie_intervall', 'serie_wochentage', 'serie_tag', 'serie_monat',
        'serie_instanz', 'serie_anzahl', 'serie_ende'];

    protected $table = 'kalendereintraege';

    protected $fillable = ['uid', 'titel', 'typ', 'ort', 'beginn_datum', 'beginn_zeit', 'ende_datum', 'ende_zeit', 'ganztaegig',
        'unscharf', 'serie', 'serienmuster', 'serie_intervall', 'serie_wochentage', 'serie_tag', 'serie_monat', 'serie_instanz',
        'serie_anzahl', 'serie_ende', 'beschreibung', 'wochentage'];

    protected function casts(): array
    {
        return [
            'typ' => 'integer', 'beginn_datum' => 'date', 'ende_datum' => 'date', 'ganztaegig' => 'boolean',
            'unscharf' => 'boolean', 'serie' => 'boolean', 'serienmuster' => 'integer', 'serie_intervall' => 'integer',
            'serie_wochentage' => 'integer', 'serie_tag' => 'integer', 'serie_monat' => 'integer', 'serie_instanz' => 'integer',
            'serie_anzahl' => 'integer', 'serie_ende' => 'date',
        ];
    }

    protected static function booted(): void
    {
        static::saving(function (self $e): void {
            $e->vervollstaendigen();
        });
    }

    /**
     * Ergänzt fehlende Angaben wie in Munus 1: Ende = Beginn, ganztägig ohne Uhrzeiten, fehlende
     * Angaben der Serie aus dem Beginn und das Serienende aus der Anzahl der Termine.
     */
    public function vervollstaendigen(): void
    {
        $this->ende_datum ??= $this->beginn_datum;
        if ($this->ganztaegig) {
            $this->beginn_zeit = null;
            $this->ende_zeit = null;
        }
        if (! $this->serie || $this->serienmuster === null) {
            $this->serie = false;
            foreach (self::SERIENFELDER as $feld) {
                $this->{$feld} = null;
            }

            return;
        }
        $beginn = CarbonImmutable::parse($this->beginn_datum);
        $muster = $this->serienmuster;
        $this->serie_intervall = max(1, (int) $this->serie_intervall);
        $mitWochentag = in_array($muster, [Serie::WOECHENTLICH, Serie::MONATLICH_WOCHENTAG, Serie::JAEHRLICH_WOCHENTAG], true);
        $mitTag = in_array($muster, [Serie::MONATLICH_TAG, Serie::JAEHRLICH_TAG], true);
        $mitMonat = in_array($muster, [Serie::JAEHRLICH_TAG, Serie::JAEHRLICH_WOCHENTAG], true);
        $mitInstanz = in_array($muster, [Serie::MONATLICH_WOCHENTAG, Serie::JAEHRLICH_WOCHENTAG], true);

        $this->serie_wochentage = $mitWochentag ? ((int) $this->serie_wochentage ?: Serie::bit($beginn)) : null;
        $this->serie_tag = $mitTag ? ($this->serie_tag ?: $beginn->day) : null;
        $this->serie_monat = $mitMonat ? ($this->serie_monat ?: $beginn->month) : null;
        $this->serie_instanz = $mitInstanz ? ($this->serie_instanz ?: Serie::instanz($beginn)) : null;
        if ((int) $this->serie_anzahl > 0) {
            $this->serie_ende = Serie::letzterTermin($this)?->toDateString();
        } else {
            $this->serie_anzahl = null;
        }
    }

    /** Wochentage als Liste der Bits (für die Auswahl im Formular) */
    protected function wochentage(): Attribute
    {
        return Attribute::make(
            get: fn (): array => array_values(array_filter(array_keys(Serie::WOCHENTAGE), fn (int $bit): bool => ((int) $this->serie_wochentage & $bit) !== 0)),
            set: fn (mixed $wert): array => ['serie_wochentage' => array_sum(array_map('intval', (array) $wert)) ?: null],
        );
    }

    public function personen(): BelongsToMany
    {
        return $this->belongsToMany(Person::class, 'kalendereintrag_person', 'kalendereintrag_id', 'person_id')
            ->using(KalendereintragPerson::class)->withPivot('id');
    }

    public function ausnahmen(): HasMany
    {
        return $this->hasMany(KalenderAusnahme::class)->orderBy('datum');
    }

    /** Bei einem herausgelösten Einzeltermin: die Ausnahme in der Serie */
    public function ausnahmeInSerie(): HasOne
    {
        return $this->hasOne(KalenderAusnahme::class, 'ersatz_id');
    }

    public function serieText(): ?string
    {
        return Serie::text($this);
    }

    /**
     * Termine im Zeitraum (Beginn und Ende als Tag): ein Einzeltermin, der den Zeitraum berührt,
     * oder die Termine der Serie ohne Ausnahmen und nicht nach dem Serienende.
     *
     * @return list<array{beginn: CarbonImmutable, ende: CarbonImmutable}>
     */
    public function termine(CarbonImmutable $von, CarbonImmutable $bis): array
    {
        $dauer = Serie::dauer($this);
        if (! $this->serie) {
            $beginn = CarbonImmutable::parse($this->beginn_datum)->startOfDay();
            $ende = $beginn->addDays($dauer);

            return $beginn->lessThanOrEqualTo($bis) && $ende->greaterThanOrEqualTo($von->startOfDay())
                ? [['beginn' => $beginn, 'ende' => $ende]] : [];
        }
        $serienende = $this->serie_ende ? CarbonImmutable::parse($this->serie_ende) : null;
        $grenze = $serienende !== null && $serienende->lessThan($bis) ? $serienende : $bis;
        $ausnahmen = array_flip($this->ausnahmen->map(fn (KalenderAusnahme $a): string => $a->datum->toDateString())->all());
        $liste = [];
        foreach (Serie::muster($this, $von, $grenze) as $tag) {
            if (! isset($ausnahmen[$tag->toDateString()])) {
                $liste[] = ['beginn' => $tag, 'ende' => $tag->addDays($dauer)];
            }
        }

        return $liste;
    }

    /** Die nächsten Termine ab heute (für die Anzeige im Formular) @return list<CarbonImmutable> */
    public function naechsteTermine(int $anzahl = 5): array
    {
        $heute = CarbonImmutable::today();
        if (! $this->serie) {
            return array_column($this->termine($heute, $heute->addYears(100)), 'beginn');
        }
        $ausnahmen = array_flip($this->ausnahmen->map(fn (KalenderAusnahme $a): string => $a->datum->toDateString())->all());
        $liste = [];
        foreach (Serie::muster($this, $heute) as $tag) {
            if ($this->serie_ende !== null && $tag->greaterThan($this->serie_ende) || count($liste) >= $anzahl) {
                break;
            }
            if (! isset($ausnahmen[$tag->toDateString()])) {
                $liste[] = $tag;
            }
        }

        return $liste;
    }

    /** Zeit als Text, z. B. „14:00–16:30“, „ganztägig“ oder leer */
    public function zeittext(): string
    {
        if ($this->ganztaegig) {
            return 'ganztägig';
        }
        $kurz = fn (?string $zeit): ?string => $zeit === null ? null : substr($zeit, 0, 5);

        return trim(($kurz($this->beginn_zeit) ?? '').($this->ende_zeit ? '–'.$kurz($this->ende_zeit) : ''), '–');
    }

    public function protokollhinweis(): string
    {
        return $this->titel.' ('.$this->beginn_datum->format('d.m.Y').')';
    }
}

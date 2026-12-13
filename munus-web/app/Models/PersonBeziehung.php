<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Beziehung zwischen zwei Personen (Munus 1: PersPers), Wert aus Katalog 41.
 *
 * Gelesen wird sie so: „Die Bezugsperson ist <Beziehung> der Person“. Gespeichert wird immer ein
 * Paar: zu jedem Datensatz gehört das Gegenstück (Bezugsperson → Person) mit der gedrehten
 * Beziehung. Werte 100–199 und 200–299 bilden Paare (Sohn/Tochter ↔ Vater/Mutter, Abstand 100),
 * 300–499 gelten in beide Richtungen (Bruder/Schwester, Ehemann/Ehefrau). Anlegen, Ändern und
 * Löschen halten das Gegenstück automatisch gleich. Je Personenpaar gibt es nur eine Beziehung.
 */
class PersonBeziehung extends Verknuepfung
{
    public const SEITEN = ['person_id' => [Person::class, 'person'], 'bezugsperson_id' => [Person::class, 'bezugsperson']];

    public const KATALOG_BEZIEHUNG = 41;

    protected $table = 'person_beziehungen';

    protected $fillable = ['person_id', 'bezugsperson_id', 'beziehung', 'hinweistext', 'inaktuell', 'inaktuell_seit'];

    /** Verhindert, dass das Gegenstück seinerseits wieder sein Gegenstück bearbeitet. */
    private static bool $gegenstueckWirdBearbeitet = false;

    protected function casts(): array
    {
        return ['beziehung' => 'integer', 'inaktuell' => 'boolean', 'inaktuell_seit' => 'date'];
    }

    protected static function booted(): void
    {
        parent::booted();

        static::created(fn (PersonBeziehung $b) => $b->gegenstueckAbgleichen());
        static::updated(function (PersonBeziehung $b): void {
            if ($b->wasChanged(['person_id', 'bezugsperson_id'])) {
                self::gegenstueckBearbeiten(fn () => static::query()
                    ->where('person_id', $b->getOriginal('bezugsperson_id'))
                    ->where('bezugsperson_id', $b->getOriginal('person_id'))
                    ->get()->each->delete());
            }
            $b->gegenstueckAbgleichen();
        });
        static::deleted(fn (PersonBeziehung $b) => self::gegenstueckBearbeiten(fn () => $b->gegenstueck()?->delete()));
    }

    /** Gedrehte Beziehung (Munus 1: dbo.Beziehung_gedreht) oder null bei ungültigem Wert. */
    public static function gedreht(?int $beziehung): ?int
    {
        return match (true) {
            $beziehung === null => null,
            $beziehung >= 100 && $beziehung <= 199 => $beziehung + 100,
            $beziehung >= 200 && $beziehung <= 299 => $beziehung - 100,
            $beziehung >= 300 && $beziehung <= 499 => $beziehung,
            default => null,
        };
    }

    public function person(): BelongsTo
    {
        return $this->belongsTo(Person::class)->withTrashed();
    }

    public function bezugsperson(): BelongsTo
    {
        return $this->belongsTo(Person::class, 'bezugsperson_id')->withTrashed();
    }

    public function gegenstueck(): ?self
    {
        return static::query()->where('person_id', $this->bezugsperson_id)->where('bezugsperson_id', $this->person_id)->first();
    }

    /** z. B. „Vater/Mutter“ */
    public function bezeichnung(): string
    {
        return Katalogwert::klartext(self::KATALOG_BEZIEHUNG, $this->beziehung) ?? '?';
    }

    private function gegenstueckAbgleichen(): void
    {
        if (self::$gegenstueckWirdBearbeitet) {
            return;
        }
        self::gegenstueckBearbeiten(function (): void {
            $gegenstueck = $this->gegenstueck() ?? new static(['person_id' => $this->bezugsperson_id, 'bezugsperson_id' => $this->person_id]);
            $gegenstueck->fill([
                'beziehung' => self::gedreht($this->beziehung) ?? $this->beziehung,
                'hinweistext' => $this->hinweistext,
                'inaktuell' => (bool) $this->inaktuell,
                'inaktuell_seit' => $this->inaktuell_seit,
            ])->save();
        });
    }

    private static function gegenstueckBearbeiten(callable $aktion): void
    {
        if (self::$gegenstueckWirdBearbeitet) {
            return;
        }
        self::$gegenstueckWirdBearbeitet = true;
        try {
            $aktion();
        } finally {
            self::$gegenstueckWirdBearbeitet = false;
        }
    }
}

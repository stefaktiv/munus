<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;

/**
 * Ein Wert eines Katalogs (Munus 1: Katalogwerte). Katalog 1 listet die Kataloge selbst.
 *
 * @property int $id
 * @property int $katalog
 * @property int $wert
 * @property string|null $kuerzel
 * @property string $klartext
 * @property string|null $beschreibung
 * @property bool $nicht_loeschbar
 * @property bool $inaktuell
 */
class Katalogwert extends Modell
{
    public const KATALOGE = 1;

    public const RECHTE = 47;

    public const ROLLEN = 48;

    protected $table = 'katalogwerte';

    protected $fillable = ['katalog', 'wert', 'kuerzel', 'klartext', 'beschreibung', 'nicht_loeschbar', 'inaktuell'];

    protected function casts(): array
    {
        return [
            'katalog' => 'integer',
            'wert' => 'integer',
            'nicht_loeschbar' => 'boolean',
            'inaktuell' => 'boolean',
        ];
    }

    /** Nächste freie Nummer in einem Katalog. */
    public static function naechsterWert(int $katalog): int
    {
        return (int) static::query()->withoutGlobalScopes()->where('katalog', $katalog)->max('wert') + 1;
    }

    /**
     * Auswahlliste für Formulare: Wert => Klartext der aktuellen Werte eines Katalogs.
     * Ein bereits gespeicherter, inzwischen inaktueller Wert kann mit $auchWert ergänzt werden.
     *
     * @return array<int, string>
     */
    public static function auswahl(int $katalog, ?int $auchWert = null): array
    {
        return static::query()->withoutGlobalScopes()
            ->where('katalog', $katalog)
            ->where(fn (Builder $abfrage) => $abfrage->where('inaktuell', false)
                ->when($auchWert !== null, fn (Builder $b) => $b->orWhere('wert', $auchWert)))
            ->orderBy('klartext')
            ->pluck('klartext', 'wert')
            ->all();
    }

    /** @var array<int, array<int, string>> Klartexte je Katalog, für Listen mit vielen Zeilen */
    private static array $klartexte = [];

    protected static function boot(): void
    {
        parent::boot();
        static::saved(fn () => self::zwischenspeicherLeeren());
        static::deleted(fn () => self::zwischenspeicherLeeren());
    }

    /** Nach Änderungen ohne Modell (z. B. Übernahme) aufrufen. */
    public static function zwischenspeicherLeeren(): void
    {
        self::$klartexte = [];
    }

    /** Klartext zu einem Wert eines Katalogs (für Anzeigen). */
    public static function klartext(int $katalog, ?int $wert): ?string
    {
        if ($wert === null) {
            return null;
        }

        self::$klartexte[$katalog] ??= static::query()->withoutGlobalScopes()
            ->where('katalog', $katalog)->pluck('klartext', 'wert')->all();

        return self::$klartexte[$katalog][$wert] ?? null;
    }

    /** Ist dieser Wert irgendwo eingetragen (siehe config/munus.php, „katalogverwendung“)? */
    public function wirdVerwendet(): bool
    {
        foreach (config("munus.katalogverwendung.{$this->katalog}", []) as $eintrag) {
            [$tabelle, $spalte] = $eintrag;
            if (($eintrag[2] ?? null) === 'verschluesselt') {
                if ($this->inVerschluesselterSpalte($tabelle, $spalte)) {
                    return true;
                }
            } elseif (($eintrag[2] ?? null) === 'json') {
                if (DB::table($tabelle)->whereJsonContains($spalte, $this->wert)->exists()) {
                    return true;
                }
            } elseif (DB::table($tabelle)->where($spalte, $this->wert)->exists()) {
                return true;
            }
        }

        return false;
    }

    private function inVerschluesselterSpalte(string $tabelle, string $spalte): bool
    {
        foreach (DB::table($tabelle)->whereNotNull($spalte)->lazyById(500) as $zeile) {
            if ((string) Crypt::decryptString($zeile->{$spalte}) === (string) $this->wert) {
                return true;
            }
        }

        return false;
    }

    /** @param  Builder<static>  $abfrage */
    public function scopeAktuell(Builder $abfrage): void
    {
        $abfrage->where('inaktuell', false);
    }
}

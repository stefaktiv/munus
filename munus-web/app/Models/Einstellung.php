<?php

namespace App\Models;

/**
 * Grundeinstellung, die die Verwaltung in der Oberfläche ändert (Seite „Einstellungen“).
 * Der Wert wird als JSON gespeichert; abgefragt wird über wert() und setzen().
 *
 * @property string $schluessel
 * @property mixed $wert
 */
class Einstellung extends Modell
{
    /** Reiter, die eine Person ohne eigene Auswahl hat */
    public const STANDARDREITER = 'personen.standardreiter';

    /** Gilt, solange nichts gespeichert ist. */
    private const VORGABEN = [
        self::STANDARDREITER => ['adressen', 'rufnummern', 'emailadressen', 'gemeinden', 'beziehungen'],
        'datenschutz.aussonderung_jahre' => 10,
        'datenschutz.aufbewahrung_jahre' => 10,
        'online.abholintervall' => 30,
    ];

    protected $table = 'einstellungen';

    protected $fillable = ['schluessel', 'wert'];

    /** @var array<string, mixed> Zwischenspeicher für die Dauer einer Anfrage */
    private static array $werte = [];

    protected function casts(): array
    {
        return ['wert' => 'json'];
    }

    protected static function booted(): void
    {
        static::saved(fn () => self::zwischenspeicherLeeren());
    }

    public static function wert(string $schluessel): mixed
    {
        if (! array_key_exists($schluessel, self::$werte)) {
            $einstellung = static::query()->where('schluessel', $schluessel)->first();
            self::$werte[$schluessel] = $einstellung !== null ? $einstellung->wert : (self::VORGABEN[$schluessel] ?? null);
        }

        return self::$werte[$schluessel];
    }

    public static function setzen(string $schluessel, mixed $wert): void
    {
        static::query()->updateOrCreate(['schluessel' => $schluessel], ['wert' => $wert]);
    }

    public static function zwischenspeicherLeeren(): void
    {
        self::$werte = [];
    }

    public function protokollhinweis(): string
    {
        return $this->schluessel;
    }
}

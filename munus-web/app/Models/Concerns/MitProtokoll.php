<?php

namespace App\Models\Concerns;

use App\Casts\VerschluesseltJaNein;
use App\Models\Protokolleintrag;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;

/**
 * Schreibt Anlegen, Ändern und Löschen eines Datensatzes ins Protokoll.
 *
 * Felder in $hidden und verschlüsselte Felder erscheinen nur als „geändert“, ohne Inhalt.
 * Zeitstempel und Bearbeiter werden nicht protokolliert, weil der Eintrag beides selbst enthält.
 */
trait MitProtokoll
{
    public static function bootMitProtokoll(): void
    {
        static::created(fn (Model $modell) => static::protokollieren($modell, Protokolleintrag::ANGELEGT, $modell->getAttributes()));
        static::updated(fn (Model $modell) => static::protokollieren($modell, Protokolleintrag::GEAENDERT, $modell->getChanges(), $modell->getPrevious()));
        static::deleted(fn (Model $modell) => static::protokollieren($modell, Protokolleintrag::GELOESCHT, [], $modell->getAttributes()));
    }

    /**
     * @param  array<string, mixed>  $neu
     * @param  array<string, mixed>  $alt
     */
    protected static function protokollieren(Model $modell, string $aktion, array $neu, array $alt = []): void
    {
        $ausgelassen = ['id', 'angelegt_am', 'geaendert_am', 'angelegt_von', 'geaendert_von', 'angemeldet_bleiben_token'];
        $aenderungen = [];

        foreach (array_unique([...array_keys($neu), ...array_keys($alt)]) as $feld) {
            if (in_array($feld, $ausgelassen, true)) {
                continue;
            }
            $vertraulich = in_array($feld, $modell->getHidden(), true)
                || str_starts_with((string) ($modell->getCasts()[$feld] ?? ''), 'encrypted')
                || ($modell->getCasts()[$feld] ?? null) === VerschluesseltJaNein::class
                || ($modell->getCasts()[$feld] ?? null) === 'hashed';

            $eintrag = [];
            if ($aktion !== Protokolleintrag::ANGELEGT) {
                $eintrag['alt'] = $vertraulich ? '***' : ($alt[$feld] ?? null);
            }
            if ($aktion !== Protokolleintrag::GELOESCHT) {
                $eintrag['neu'] = $vertraulich ? '***' : ($neu[$feld] ?? null);
            }
            $aenderungen[$feld] = $eintrag;
        }

        if ($aktion === Protokolleintrag::GEAENDERT && $aenderungen === []) {
            return;
        }

        Protokolleintrag::query()->create([
            'zeitpunkt' => now(),
            'benutzer_id' => Auth::id(),
            'aktion' => $aktion,
            'tabelle' => $modell->getTable(),
            'datensatz_id' => $modell->getKey(),
            'aenderungen' => $aenderungen,
            'hinweis' => method_exists($modell, 'protokollhinweis') ? $modell->protokollhinweis() : null,
        ]);
    }
}

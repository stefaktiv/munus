<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Postleitzahl mit regionaler Zuordnung (Munus 1: Zentraldateien.PLZVorwahl). Reine
 * Nachschlagetabelle, daher ohne Bearbeiter und Protokoll. Mitgeliefert werden nur
 * Musterwerte; vollständige Listen spielt jeder Verband aus einer Quelle mit passender
 * Lizenz selbst ein.
 */
class Postleitzahl extends Model
{
    public const REGIONALE_FELDER = ['bundesland_schluessel', 'bundesland', 'regierungsbezirk_schluessel',
        'regierungsbezirk', 'kreis_schluessel', 'kreis', 'kommune_schluessel', 'kommune'];

    public $timestamps = false;

    protected $table = 'postleitzahlen';

    protected $guarded = ['id'];

    /**
     * Regionale Felder zu einer PLZ; ohne Treffer alle leer.
     *
     * @return array<string, string|null>
     */
    public static function regionaleFelder(?string $plz): array
    {
        $treffer = filled($plz) ? static::query()->where('plz', trim($plz))->orderBy('id')->first() : null;

        return array_combine(self::REGIONALE_FELDER,
            array_map(fn (string $feld) => $treffer?->{$feld}, self::REGIONALE_FELDER));
    }
}

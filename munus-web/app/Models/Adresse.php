<?php

namespace App\Models;

use App\Models\Pivots\AdresseInhaber;

/**
 * Postanschrift (Munus 1: Adressen). Das Land kommt aus Katalog 10; die regionalen Schlüssel
 * (Bundesland, Regierungsbezirk, Kreis, Kommune) stehen wie in Munus 1 als Schlüssel und Klartext.
 *
 * @property string|null $strasse
 * @property int|null $hausnummer_von
 * @property int|null $hausnummer_bis
 * @property string|null $hausnummer_zusatz
 * @property string|null $plz
 * @property string|null $ort
 * @property int|null $land
 */
class Adresse extends Kontaktdatum
{
    public const ART = 'adresse';

    public const KATALOG_LAND = 10;

    /** Deutschland im Katalog 10 */
    public const DEUTSCHLAND = 0;

    protected $table = 'adressen';

    protected $guarded = ['id'];

    public static function zuordnungsklasse(): string
    {
        return AdresseInhaber::class;
    }

    /**
     * Wie in Munus 1 (Prod_Update_Adresse) kommen Bundesland, Regierungsbezirk, Kreis und
     * politische Gemeinde aus der PLZ und lassen sich nicht von Hand ändern. Im Ausland bleiben
     * sie leer; ändert sich die PLZ, werden sie neu bestimmt (ohne Treffer geleert).
     */
    protected static function booted(): void
    {
        parent::booted();

        static::saving(function (Adresse $adresse): void {
            if ($adresse->isDirty(['plz', 'land']) || ! $adresse->exists) {
                $inland = $adresse->land === null || $adresse->land === self::DEUTSCHLAND;
                $adresse->fill(Postleitzahl::regionaleFelder($inland ? $adresse->plz : null));
            }
        });
    }

    protected function casts(): array
    {
        return [
            'hausnummer_von' => 'integer', 'hausnummer_bis' => 'integer', 'land' => 'integer',
            'aktuell' => 'boolean', 'newslettersperre' => 'boolean',
        ];
    }

    /** z. B. „Musterstraße 3–5a“ */
    public function strasseUndNummer(): string
    {
        $nummer = (string) ($this->hausnummer_von ?? '');
        if ($this->hausnummer_bis !== null && $this->hausnummer_bis !== $this->hausnummer_von) {
            $nummer .= '–'.$this->hausnummer_bis;
        }

        return trim(($this->strasse ?? '').' '.$nummer.($this->hausnummer_zusatz ?? ''));
    }

    /** z. B. „77777 Musterstadt“, im Ausland mit Land */
    public function ortszeile(): string
    {
        $zeile = trim(($this->plz ?? '').' '.($this->ort ?? ''));
        if ($this->land !== null && $this->land !== self::DEUTSCHLAND) {
            $zeile .= ', '.Katalogwert::klartext(self::KATALOG_LAND, $this->land);
        }

        return $zeile;
    }

    public function bezeichnung(): string
    {
        return trim($this->strasseUndNummer().', '.$this->ortszeile(), ', ');
    }
}

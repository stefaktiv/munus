<?php

namespace App\Models;

use App\Models\Pivots\RufnummerInhaber;

/**
 * Telefon- oder Faxnummer (Munus 1: Rufnummern). Die Art (dienstlich, privat, mobil, Fax)
 * steht wie in Munus 1 in Ja/Nein-Feldern; mehrere sind möglich.
 */
class Rufnummer extends Kontaktdatum
{
    public const ART = 'rufnummer';

    protected $table = 'rufnummern';

    protected $guarded = ['id'];

    public static function zuordnungsklasse(): string
    {
        return RufnummerInhaber::class;
    }

    protected function casts(): array
    {
        return [
            'dienstlich' => 'boolean', 'privat' => 'boolean', 'mobil' => 'boolean', 'fax' => 'boolean',
            'aktuell' => 'boolean',
        ];
    }

    /** z. B. „+49 7777 123456-12“; ohne Landesvorwahl mit führender 0 */
    public function bezeichnung(): string
    {
        $nummer = trim(($this->vorwahl ?? '').' '.($this->rufnummer ?? ''));
        if (filled($this->durchwahl)) {
            $nummer .= '-'.$this->durchwahl;
        }

        return trim(($this->landesvorwahl ?? '').' '.$nummer);
    }

    /** @return list<string> */
    public function arten(): array
    {
        return array_values(array_filter([
            $this->privat ? 'privat' : null, $this->dienstlich ? 'dienstlich' : null,
            $this->mobil ? 'mobil' : null, $this->fax ? 'Fax' : null,
        ]));
    }
}

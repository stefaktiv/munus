<?php

namespace App\Models;

use App\Briefe\Schreiben;
use App\Briefe\Vorgaben;

/**
 * Text eines Schreibens zu einer Anmeldung mit Anrede (du oder sie), Betreff, Brieftext und
 * Begleittext der Mail. Fehlt ein Eintrag, wird er mit der Vorgabe in Du-Form angelegt.
 *
 * @property string $schluessel
 * @property string $anrede
 * @property string $betreff
 * @property string $text
 * @property string $mailtext
 */
class Brieftext extends Modell
{
    public const ANREDEN = ['du' => 'Du', 'sie' => 'Sie'];

    protected $table = 'brieftexte';

    protected $fillable = ['schluessel', 'anrede', 'betreff', 'text', 'mailtext'];

    public static function fuer(string $schluessel): self
    {
        return static::query()->firstOrCreate(['schluessel' => $schluessel], ['anrede' => 'du', ...Vorgaben::fuer($schluessel, 'du')]);
    }

    /** Legt fehlende Einträge für alle Schreiben an. */
    public static function alleAnlegen(): void
    {
        foreach ([...array_keys(Schreiben::ALLE), ...array_keys(Schreiben::PERSONENSCHREIBEN)] as $schluessel) {
            self::fuer($schluessel);
        }
    }

    public function bezeichnung(): string
    {
        return Schreiben::bezeichnung($this->schluessel);
    }

    public function protokollhinweis(): string
    {
        return 'Brieftext „'.$this->bezeichnung().'“';
    }
}

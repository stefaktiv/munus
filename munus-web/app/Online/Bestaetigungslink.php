<?php

namespace App\Online;

use App\Models\Anmeldung;
use Illuminate\Support\Str;

/**
 * Bestätigungslink einer Anmeldung (Stufe A4, Munus 1: Bestätigungslink_eintragen). Munus legt
 * je Anmeldung einen Zufallscode an und meldet ihn der Onlinekomponente; ein Klick auf den Link
 * (persfzbest.php) wird dort vermerkt und mit „Rückmeldungen abholen“ an der Anmeldung
 * eingetragen. Gespeichert werden nur Datum und Uhrzeit.
 */
class Bestaetigungslink
{
    /** Platzhalter für die Adresse allein */
    public const PLATZHALTER_LINK = 'Bestätigungslink';

    /** Platzhalter für einen ganzen Satz mit Link (entfällt, wenn die Onlinekomponente fehlt) */
    public const PLATZHALTER_SATZ = 'Empfangsbestätigung';

    public const SATZ = [
        'du' => 'Bitte bestätige kurz den Empfang dieser Mail mit einem Klick auf diesen Link: ',
        'sie' => 'Bitte bestätigen Sie kurz den Empfang dieser Mail mit einem Klick auf diesen Link: ',
    ];

    public function __construct(private Verbindung $verbindung = new Verbindung) {}

    /** Kommt im Text einer der beiden Platzhalter vor? */
    public static function verlangt(string $text): bool
    {
        return str_contains($text, '{'.self::PLATZHALTER_LINK.'}') || str_contains($text, '{'.self::PLATZHALTER_SATZ.'}');
    }

    /** Entfernt beide Platzhalter (ohne Onlinekomponente); eine Zeile, die nur aus ihnen bestand, entfällt ganz. */
    public static function entfernen(string $text): string
    {
        $platzhalter = ['{'.self::PLATZHALTER_LINK.'}', '{'.self::PLATZHALTER_SATZ.'}'];
        $text = preg_replace('/\n*^[ \t]*(?:'.implode('|', array_map(fn ($p) => preg_quote($p, '/'), $platzhalter)).')[ \t]*$/mu', '', $text) ?? $text;

        return str_replace($platzhalter, '', $text);
    }

    public static function adresse(Anmeldung $anmeldung): string
    {
        return Verbindung::adresse().'/persfzbest.php?PersFZ_ID='.$anmeldung->id.'&ZC='.$anmeldung->bestaetigungscode;
    }

    /**
     * Legt den Code an (ein vorhandener bleibt) und meldet ihn der Onlinekomponente. Ein früherer
     * Klick auf den Link wird dort damit zurückgesetzt; der Vermerk an der Anmeldung bleibt.
     */
    public function anlegen(Anmeldung $anmeldung): string
    {
        if (blank($anmeldung->bestaetigungscode)) {
            $anmeldung->forceFill(['bestaetigungscode' => Str::random(20)])->saveQuietly();
        }
        $this->verbindung->sendenOderFehler('anmeldebestaetigung_insert.php',
            ['PersFZ_ID' => $anmeldung->id, 'AB_ZC' => $anmeldung->bestaetigungscode], 'Bestätigungslink der Anmeldung '.$anmeldung->id);

        return self::adresse($anmeldung);
    }

    /** @return array<string, string> Werte der beiden Platzhalter */
    public function werte(Anmeldung $anmeldung, string $anrede): array
    {
        $adresse = $this->anlegen($anmeldung);

        return [self::PLATZHALTER_LINK => $adresse, self::PLATZHALTER_SATZ => (self::SATZ[$anrede] ?? self::SATZ['du']).$adresse];
    }
}

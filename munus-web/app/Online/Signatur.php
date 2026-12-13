<?php

namespace App\Online;

/**
 * Signatur der Aufrufe an die Onlinekomponente (HMAC-SHA256), wie sie zugang.inc.php der
 * Onlinekomponente prüft. Signiert werden sechs Zeilen: Methode, Skript, URL-Parameter (ohne
 * munus_*), Zeit, Einmalwert und der SHA-256 der gesendeten Daten. Bei Datei-Uploads tritt an
 * die Stelle der Daten ein Kontrolltext aus Feldern und Datei-Hashes.
 * Spezifikation und Testvektoren: docs/onlinekomponente.md.
 */
class Signatur
{
    public static function text(string $methode, string $skript, string $abfrage, int $zeit, string $nonce, string $inhaltsHash): string
    {
        return implode("\n", [strtoupper($methode), basename($skript), $abfrage, (string) $zeit, $nonce, $inhaltsHash]);
    }

    public static function berechnen(string $schluessel, string $text): string
    {
        return hash_hmac('sha256', $text, $schluessel);
    }

    /**
     * Kontrolltext bei multipart/form-data: je Feld „name=wert\n“ in Sende-Reihenfolge, dann je
     * Datei „datei:name=sha256\n“.
     *
     * @param  array<string, string>  $felder
     * @param  array<string, string>  $dateien  Feldname => Inhalt
     */
    public static function kontrolltext(array $felder, array $dateien): string
    {
        $text = '';
        foreach ($felder as $name => $wert) {
            $text .= $name.'='.$wert."\n";
        }
        foreach ($dateien as $name => $inhalt) {
            $text .= 'datei:'.$name.'='.hash('sha256', $inhalt)."\n";
        }

        return $text;
    }

    /** Einmalwert: 32 Zeichen aus 0-9 und a-f */
    public static function nonce(): string
    {
        return bin2hex(random_bytes(16));
    }
}

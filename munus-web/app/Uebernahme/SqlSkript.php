<?php

namespace App\Uebernahme;

use Generator;
use RuntimeException;

/**
 * Liest INSERT-Anweisungen aus SQL-Server-Datenskripten, wie SSMS sie erzeugt
 * („Skripts generieren“, nur Daten): INSERT [dbo].[Tabelle] ([Spalte], ...) VALUES (...).
 *
 * Kodierung: UTF-16 (SSMS-Standard, mit BOM), UTF-8 mit oder ohne BOM, sonst Windows-1252.
 * Werte: N'Text' bzw. 'Text' (auch mit + NCHAR(13) + ... verkettet), NULL, Zahlen,
 * CAST(N'2020-01-31T00:00:00.000' AS DateTime) und CONVERT(..., GETDATE()). Binärwerte
 * (0x...) und andere Ausdrücke werden als null geliefert.
 */
class SqlSkript
{
    /** Platzhalter für GETDATE() und ähnliche Ausdrücke: „jetzt“. */
    public const JETZT = "\0jetzt";

    private string $text;

    private int $pos = 0;

    public function __construct(string $inhalt)
    {
        $this->text = self::nachUtf8($inhalt);
    }

    public static function datei(string $pfad): self
    {
        $inhalt = @file_get_contents($pfad);
        if ($inhalt === false) {
            throw new RuntimeException("Datei nicht lesbar: {$pfad}");
        }

        return new self($inhalt);
    }

    public static function nachUtf8(string $inhalt): string
    {
        if (str_starts_with($inhalt, "\xFF\xFE")) {
            return mb_convert_encoding(substr($inhalt, 2), 'UTF-8', 'UTF-16LE');
        }
        if (str_starts_with($inhalt, "\xFE\xFF")) {
            return mb_convert_encoding(substr($inhalt, 2), 'UTF-8', 'UTF-16BE');
        }
        if (str_starts_with($inhalt, "\xEF\xBB\xBF")) {
            return substr($inhalt, 3);
        }
        // UTF-16 ohne BOM: jedes zweite Byte ist bei ASCII-Text eine Null
        if (strlen($inhalt) > 1 && $inhalt[1] === "\0" && $inhalt[0] !== "\0") {
            return mb_convert_encoding($inhalt, 'UTF-8', 'UTF-16LE');
        }

        return mb_check_encoding($inhalt, 'UTF-8') ? $inhalt : mb_convert_encoding($inhalt, 'UTF-8', 'Windows-1252');
    }

    /**
     * Alle Zeilen der Reihe nach.
     *
     * @return Generator<int, array{0: string, 1: array<string, mixed>}> [Tabelle, Spalte => Wert]
     */
    public function zeilen(): Generator
    {
        $muster = '/INSERT\s+(?:INTO\s+)?(?:\[?dbo\]?\.)?\[([^\]]+)\]\s*\(([^)]*)\)\s*VALUES\s*/iu';
        $this->pos = 0;

        while (preg_match($muster, $this->text, $treffer, PREG_OFFSET_CAPTURE, $this->pos) === 1) {
            $tabelle = $treffer[1][0];
            $spalten = array_map(fn (string $s) => trim(trim($s), '[] '), explode(',', $treffer[2][0]));
            $this->pos = $treffer[0][1] + strlen($treffer[0][0]);

            // Auch mehrere Zeilen in einer Anweisung: VALUES (...), (...)
            do {
                $this->erwarte('(');
                $werte = $this->werte();
                if (count($werte) !== count($spalten)) {
                    throw new RuntimeException("Tabelle {$tabelle}: ".count($spalten).' Spalten, aber '.count($werte).' Werte');
                }
                yield [$tabelle, array_combine($spalten, $werte)];
                $this->leer();
                $weiter = ($this->text[$this->pos] ?? '') === ',';
                if ($weiter) {
                    $this->pos++;
                    $this->leer();
                }
            } while ($weiter);
        }
    }

    /** @return list<mixed> */
    private function werte(): array
    {
        $werte = [];
        while (true) {
            $this->leer();
            $werte[] = $this->ausdruck();
            $this->leer();
            $zeichen = $this->text[$this->pos] ?? '';
            $this->pos++;
            if ($zeichen === ')') {
                return $werte;
            }
            if ($zeichen !== ',') {
                throw new RuntimeException('Unerwartetes Zeichen „'.$zeichen.'“ an Stelle '.($this->pos - 1));
            }
        }
    }

    private function ausdruck(): mixed
    {
        $wert = $this->einzelwert();
        // Verkettung: N'a' + NCHAR(13) + NCHAR(10) + N'b'
        while (true) {
            $merke = $this->pos;
            $this->leer();
            if (($this->text[$this->pos] ?? '') !== '+') {
                $this->pos = $merke;

                return $wert;
            }
            $this->pos++;
            $this->leer();
            $wert = (string) $wert.(string) $this->einzelwert();
        }
    }

    private function einzelwert(): mixed
    {
        $rest = substr($this->text, $this->pos, 12);

        if (preg_match("/^N?'/i", $rest, $t)) {
            $this->pos += strlen($t[0]);

            return $this->zeichenkette();
        }
        if (strncasecmp($rest, 'NULL', 4) === 0) {
            $this->pos += 4;

            return null;
        }
        if (preg_match('/^N?CHAR\((\d+)\)/i', substr($this->text, $this->pos, 20), $t)) {
            $this->pos += strlen($t[0]);

            return mb_chr((int) $t[1]);
        }
        if (preg_match('/^-?\d+(\.\d+)?(?![\w.])/', substr($this->text, $this->pos, 40), $t)) {
            $this->pos += strlen($t[0]);

            return isset($t[1]) ? (float) $t[0] : (int) $t[0];
        }

        return $this->sonstigerAusdruck();
    }

    private function zeichenkette(): string
    {
        $ergebnis = '';
        while (true) {
            $ende = strpos($this->text, "'", $this->pos);
            if ($ende === false) {
                throw new RuntimeException('Zeichenkette ohne Ende ab Stelle '.$this->pos);
            }
            $ergebnis .= substr($this->text, $this->pos, $ende - $this->pos);
            $this->pos = $ende + 1;
            if (($this->text[$this->pos] ?? '') === "'") {
                $ergebnis .= "'";
                $this->pos++;

                continue;
            }

            return $ergebnis;
        }
    }

    /** CAST(N'...' AS DateTime) liefert den Text, CAST(1.5 AS Decimal(…)) die Zahl, GETDATE() „jetzt“, alles andere null. */
    private function sonstigerAusdruck(): mixed
    {
        $start = $this->pos;
        $tiefe = 0;
        while ($this->pos < strlen($this->text)) {
            $zeichen = $this->text[$this->pos];
            if ($zeichen === "'") {
                $this->pos++;
                $this->zeichenkette();

                continue;
            }
            if ($zeichen === '(') {
                $tiefe++;
            } elseif ($zeichen === ')') {
                if ($tiefe === 0) {
                    break;
                }
                $tiefe--;
            } elseif ($zeichen === ',' && $tiefe === 0) {
                break;
            }
            $this->pos++;
        }
        $ausdruck = trim(substr($this->text, $start, $this->pos - $start));

        if (preg_match("/^CAST\s*\(\s*N?'([^']*)'\s+AS\s+\w+/i", $ausdruck, $t)) {
            return $t[1];
        }
        // Beträge schreibt SSMS als CAST(250.00 AS Decimal(10, 2)) oder CAST(250.0000 AS Money)
        if (preg_match('/^CAST\s*\(\s*(-?\d+(?:\.\d+)?)\s+AS\s+\w+/i', $ausdruck, $t)) {
            return str_contains($t[1], '.') ? (float) $t[1] : (int) $t[1];
        }
        if (stripos($ausdruck, 'GETDATE()') !== false || stripos($ausdruck, 'SYSDATETIME()') !== false) {
            return self::JETZT;
        }

        return null;
    }

    private function leer(): void
    {
        while ($this->pos < strlen($this->text) && ctype_space($this->text[$this->pos])) {
            $this->pos++;
        }
    }

    private function erwarte(string $zeichen): void
    {
        $this->leer();
        if (($this->text[$this->pos] ?? '') !== $zeichen) {
            throw new RuntimeException("„{$zeichen}“ erwartet an Stelle {$this->pos}");
        }
        $this->pos++;
    }
}

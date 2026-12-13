<?php

namespace App\Qr;

use App\Models\Freizeit;
use App\Models\Konto;
use App\Rules\Iban;
use InvalidArgumentException;

/**
 * GiroCode (EPC-QR-Code für SEPA-Überweisungen, Version 002): Banking-Apps übernehmen daraus
 * Empfänger, IBAN, Betrag und Verwendungszweck. Munus 1 erzeugte ihn auf der
 * Anmeldebestätigung (Bericht 203), wenn noch ein Betrag offen war.
 */
class GiroCode
{
    public const BETRAG_MAX = 999999999.99;

    public const BYTE_MAX = 331;

    /**
     * Inhalt des GiroCodes. Der Betrag ist freiwillig; ohne Betrag trägt ihn der Zahler selbst ein.
     *
     * @throws InvalidArgumentException bei fehlendem Empfänger, ungültiger IBAN oder unzulässigem Betrag
     */
    public static function text(string $empfaenger, string $iban, ?string $bic, ?float $betrag, ?string $verwendungszweck): string
    {
        $empfaenger = self::zeile($empfaenger, 70);
        if ($empfaenger === '') {
            throw new InvalidArgumentException('Für den GiroCode fehlt der Empfänger.');
        }
        $iban = strtoupper((string) preg_replace('/\s+/', '', $iban));
        if (! Iban::gueltig($iban)) {
            throw new InvalidArgumentException('Für den GiroCode fehlt eine gültige IBAN.');
        }
        if ($betrag !== null && (round($betrag, 2) < 0.01 || $betrag > self::BETRAG_MAX)) {
            throw new InvalidArgumentException('Der Betrag im GiroCode muss zwischen 0,01 € und 999.999.999,99 € liegen.');
        }

        $zeilen = [
            'BCD',                                  // Kennung
            '002',                                  // Version (BIC freiwillig)
            '1',                                    // Zeichensatz UTF-8
            'SCT',                                  // SEPA-Überweisung
            strtoupper(self::zeile((string) $bic, 11)),
            $empfaenger,
            $iban,
            $betrag === null ? '' : 'EUR'.number_format($betrag, 2, '.', ''),
            '',                                     // Zweck (Purpose Code)
            '',                                     // strukturierte Referenz
            self::zeile((string) $verwendungszweck, 140),
        ];
        // Der Standard erlaubt höchstens 331 Byte; Umlaute zählen doppelt, also notfalls den Verwendungszweck kürzen.
        while (strlen(implode("\n", $zeilen)) > self::BYTE_MAX) {
            $zeilen[10] = mb_substr($zeilen[10], 0, -1);
        }

        return implode("\n", $zeilen);
    }

    /** GiroCode mit dem Zahlungskonto einer Freizeit; null, wenn kein Konto mit gültiger IBAN eingerichtet ist */
    public static function fuerFreizeit(Freizeit $freizeit, ?float $betrag, ?string $verwendungszweck): ?string
    {
        $konto = $freizeit->zahlungskonto();

        return $konto === null ? null : self::fuerKonto($konto, $betrag, $verwendungszweck);
    }

    /** GiroCode für ein Konto; null, wenn Empfänger oder IBAN fehlen oder ungültig sind */
    public static function fuerKonto(Konto $konto, ?float $betrag, ?string $verwendungszweck): ?string
    {
        try {
            return self::text((string) $konto->empfaenger(), (string) $konto->iban, $konto->bic, $betrag, $verwendungszweck);
        } catch (InvalidArgumentException) {
            return null;
        }
    }

    /** Einzeilig, ohne Steuerzeichen, auf die zulässige Länge gekürzt */
    private static function zeile(string $text, int $laenge): string
    {
        return mb_substr(trim((string) preg_replace('/[\x00-\x1F\x7F]+/u', ' ', $text)), 0, $laenge);
    }
}

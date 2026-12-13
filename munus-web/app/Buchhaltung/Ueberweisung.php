<?php

namespace App\Buchhaltung;

use App\Rules\Iban;
use InvalidArgumentException;

/**
 * Eine Überweisung (Munus 1: Onlinebanking, Tabelle aueberweisung von Hibiscus). Munus 2 gibt
 * Überweisungen als SEPA-Datei für das Onlinebanking oder als GiroCode zum Scannen aus.
 */
final class Ueberweisung
{
    public readonly string $iban;

    public readonly ?string $bic;

    /**
     * @throws InvalidArgumentException bei fehlendem Empfänger, ungültiger IBAN oder unzulässigem Betrag
     */
    public function __construct(
        public readonly string $empfaenger,
        string $iban,
        ?string $bic,
        public readonly float $betrag,
        public readonly string $verwendungszweck,
    ) {
        $this->iban = strtoupper((string) preg_replace('/\s+/', '', $iban));
        $bic = strtoupper(trim((string) $bic));
        $this->bic = $bic === '' ? null : $bic;
        if (trim($empfaenger) === '') {
            throw new InvalidArgumentException('Der Empfänger fehlt.');
        }
        if (! Iban::gueltig($this->iban)) {
            throw new InvalidArgumentException('Die IBAN des Empfängers ist ungültig.');
        }
        if ($this->bic !== null && ! preg_match('/^[A-Z]{6}[A-Z0-9]{2}([A-Z0-9]{3})?$/', $this->bic)) {
            throw new InvalidArgumentException('Die BIC des Empfängers ist ungültig.');
        }
        if (round($betrag, 2) < 0.01 || $betrag > 999999999.99) {
            throw new InvalidArgumentException('Der Betrag muss zwischen 0,01 € und 999.999.999,99 € liegen.');
        }
    }
}

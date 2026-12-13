<?php

namespace App\Briefe;

use App\Models\Anmeldung;
use App\Models\Konto;

/**
 * Ein fertig zusammengesetztes Schreiben zu einer Anmeldung. Ein Absatz ist Text (einfache
 * Zeilenumbrüche bleiben erhalten), eine Tabelle (Übersicht der Zahlungen) oder das Freizeitticket.
 *
 * @phpstan-type Tabelle array{tabelle: list<array{0: string, 1: string, 2: string}>, summe: array{0: string, 1: string}}
 */
final readonly class Brief
{
    /**
     * @param  list<string|array{tabelle: list<array{0: string, 1: string, 2: string}>, summe: array{0: string, 1: string}}>  $absaetze
     * @param  array<string, string>  $werte  Platzhalter mit ihren Werten
     * @param  array<string, string|null>|null  $formular  Angaben für das beigelegte Formular der Einverständniserklärung
     */
    public function __construct(
        public Anmeldung $anmeldung,
        public string $schluessel,
        public string $anrede,
        public string $betreff,
        public array $absaetze,
        public ?string $girocode,
        public ?float $girocodeBetrag,
        public ?Konto $konto,
        public array $werte,
        public ?array $formular = null,
    ) {}
}

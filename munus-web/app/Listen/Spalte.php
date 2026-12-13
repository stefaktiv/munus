<?php

namespace App\Listen;

/**
 * Eine Spalte einer Liste. Die Breite ist in Twips angegeben (1/1440 Zoll) wie in den
 * Berichten von Munus 1, damit Aufbau und Verhältnisse gleich bleiben.
 */
final class Spalte
{
    /** Laufende Nummer der Zeile. */
    public const NUMMER = '#';

    public function __construct(
        public readonly string $titel,
        public readonly int $breite,
        public readonly string $feld,
        public readonly string $ausrichtung = 'links',
    ) {}

    public static function nummer(int $breite = 450): self
    {
        return new self('Nr.', $breite, self::NUMMER, 'rechts');
    }
}

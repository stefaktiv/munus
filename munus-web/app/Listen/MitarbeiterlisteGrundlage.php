<?php

namespace App\Listen;

use Illuminate\Support\Collection;

/**
 * Gemeinsame Grundlage der Mitarbeiterlisten von Munus 1: angemeldete Mitarbeiter (Status ab
 * 300), Freizeitleiter in roter Schrift.
 */
abstract class MitarbeiterlisteGrundlage extends Freizeitliste
{
    public static function gruppe(): string
    {
        return 'mitarbeiter';
    }

    public function farbe(array $datensatz): ?string
    {
        return $this->leiterfarbe($datensatz);
    }

    public function fussnote(): ?string
    {
        return 'Freizeitleiter in roter Schrift';
    }

    protected function anmeldungen(): Collection
    {
        return $this->mitarbeiteranmeldungen();
    }
}

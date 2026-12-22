<?php

namespace App\Listen;

use App\Models\Anmeldung;
use Illuminate\Support\Collection;

/** Munus 1: Bericht 6 „Warteliste“. */
class Warteliste extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 6;
    }

    public static function titel(): string
    {
        return 'Warteliste';
    }

    protected function anmeldungen(): Collection
    {
        return $this->freizeit->anmeldungen()->aufWarteliste()->teilnehmer()->with(['person', 'ressourcen'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null)->values();
    }

    public function datensaetze(): array
    {
        return array_map(fn (array $d): array => $d + [
            'Anschrift' => trim(($d['Straße, Nr.'] ?? '')."\n".($d['PLZ, Ort'] ?? '')) ?: null,
        ], parent::datensaetze());
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname', 1920, 'Nachname'),
            new Spalte('Vorname', 1440, 'Vorname'),
            new Spalte('Geb.dat.', 1365, 'Geburtsdatum'),
            new Spalte("Straße, Nr.\nPLZ, Ort", 3195, 'Anschrift'),
            new Spalte('E-Mail-Adresse', 3915, 'E-Mail'),
            new Spalte('Anmeldung', 1200, 'Anmeldedatum'),
            new Spalte('Tage v. FZ', 1200, 'Tage vor Freizeit', 'rechts'),
        ];
    }
}

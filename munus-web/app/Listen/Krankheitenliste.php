<?php

namespace App\Listen;

use App\Models\Anmeldung;
use App\Models\Benutzer;
use Illuminate\Support\Collection;

/** Neu in Munus 2: Krankheiten der angemeldeten Personen; nur mit dem Recht „personen.sensibel“. */
class Krankheitenliste extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return null;
    }

    public static function titel(): string
    {
        return 'Krankheiten';
    }

    public static function gruppe(): string
    {
        return 'weitere';
    }

    public static function erlaubt(?Benutzer $benutzer): bool
    {
        return (bool) $benutzer?->darf('personen.sensibel');
    }

    public function vertraulich(): bool
    {
        return true;
    }

    public function fussnote(): ?string
    {
        return 'Vertraulich: nur für die Leitung der Freizeit. Nach der Freizeit vernichten bzw. löschen.';
    }

    /** Teilnehmer, Begleitpersonen und Mitarbeiter mit eingetragenen Krankheiten. */
    protected function anmeldungen(): Collection
    {
        return $this->freizeit->anmeldungen()->angemeldet()->with(['person', 'ressourcen'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null && filled($a->person->krankheiten))->values();
    }

    public function datensaetze(): array
    {
        return $this->sortieren($this->anmeldungen()->map(function (Anmeldung $a): array {
            $d = $this->personendaten($a);

            return $d + [
                'Krankheiten' => $a->person->krankheiten,
                'Als' => trim($d['Status'].($d['Aufgaben'] ? ' ('.$d['Aufgaben'].')' : '')),
            ];
        })->all());
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname', 1900, 'Nachname'),
            new Spalte('Vorname', 1600, 'Vorname'),
            new Spalte('Geb.dat.', 1200, 'Geburtsdatum'),
            new Spalte('Alter', 700, 'Alter', 'rechts'),
            new Spalte('Als', 2400, 'Als'),
            new Spalte('Krankheiten', 7000, 'Krankheiten'),
        ];
    }
}

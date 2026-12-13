<?php

namespace App\Listen;

use App\Models\Anmeldung;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;

/** Neu in Munus 2: Teilnehmer und Mitarbeiter, die während der Freizeit Geburtstag haben. */
class Geburtstagsliste extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return null;
    }

    public static function titel(): string
    {
        return 'Geburtstage während der Freizeit';
    }

    public static function gruppe(): string
    {
        return 'weitere';
    }

    public function querformat(): bool
    {
        return false;
    }

    public function kopf(): string
    {
        return self::KOPF_SCHMAL;
    }

    /** Teilnehmer, Begleitpersonen und Mitarbeiter. */
    protected function anmeldungen(): Collection
    {
        return $this->freizeit->anmeldungen()->angemeldet()->with(['person', 'ressourcen'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null)->values();
    }

    public function datensaetze(): array
    {
        $beginn = $this->freizeit->beginn?->copy()->startOfDay();
        $ende = ($this->freizeit->ende ?? $this->freizeit->beginn)?->copy()->startOfDay();
        if ($beginn === null) {
            return [];
        }

        $datensaetze = [];
        foreach ($this->anmeldungen() as $anmeldung) {
            $geburtsdatum = $anmeldung->person->geburtsdatum;
            if ($geburtsdatum === null) {
                continue;
            }
            for ($jahr = $beginn->year; $jahr <= $ende->year; $jahr++) {
                // Am 29. Februar Geborene feiern in anderen Jahren am 28. Februar.
                $tag = min($geburtsdatum->day, Carbon::create($jahr, $geburtsdatum->month, 1)->daysInMonth);
                $geburtstag = Carbon::create($jahr, $geburtsdatum->month, $tag)->startOfDay();
                if ($geburtstag->betweenIncluded($beginn, $ende)) {
                    $datensaetze[] = $this->personendaten($anmeldung) + [
                        'Geburtstag' => $geburtstag->locale('de')->isoFormat('dd, DD.MM.YYYY'),
                        'Sortierung' => $geburtstag->format('Ymd'),
                        'Wird' => $jahr - $geburtsdatum->year,
                        'Als' => trim($this->personendaten($anmeldung)['Status'].($this->personendaten($anmeldung)['Aufgaben'] ? ' ('.$this->personendaten($anmeldung)['Aufgaben'].')' : '')),
                    ];
                }
            }
        }

        return $this->sortieren($datensaetze, ['Sortierung', 'Nachname', 'Vorname']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Geburtstag', 1800, 'Geburtstag'),
            new Spalte('Nachname', 2000, 'Nachname'),
            new Spalte('Vorname', 1800, 'Vorname'),
            new Spalte('Wird', 700, 'Wird', 'rechts'),
            new Spalte('Als', 3300, 'Als'),
        ];
    }
}

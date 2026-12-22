<?php

namespace App\Listen;

use App\Models\Anmeldung;
use App\Models\Katalogwert;
use App\Models\Qualifikation;

/**
 * Munus 1: Bericht 59 „Liste der Mitarbeiter mit Qualifikation“: für eine Qualifikationsart, ob
 * jeder Mitarbeiter sie hat (gültig zu Beginn der Freizeit).
 */
class MitarbeiterlisteQualifikation extends MitarbeiterlisteGrundlage
{
    public static function nummer(): ?int
    {
        return 59;
    }

    public static function titel(): string
    {
        return 'Mitarbeiterliste mit Qualifikation';
    }

    public static function wertfeld(): ?array
    {
        $optionen = collect(Katalogwert::auswahl(Qualifikation::KATALOG_ART))
            ->mapWithKeys(fn (string $klartext, int $wert): array => [(string) $wert => $klartext])->all();

        return ['bezeichnung' => 'Qualifikation', 'optionen' => $optionen, 'pflicht' => true];
    }

    public function ueberschrift(): string
    {
        return 'Liste der Mitarbeiter mit Qualifikation: '.$this->art();
    }

    public function farbe(array $datensatz): ?string
    {
        return null;
    }

    public function fussnote(): ?string
    {
        return null;
    }

    private function art(): string
    {
        return Katalogwert::klartext(Qualifikation::KATALOG_ART, (int) $this->wert) ?? '';
    }

    public function datensaetze(): array
    {
        $stichtag = $this->freizeit->beginn?->copy()->startOfDay();
        $datensaetze = $this->anmeldungen()->map(function (Anmeldung $anmeldung) use ($stichtag): array {
            // Wie in Munus 1: vorhanden, wenn sie nicht vor Beginn der Freizeit abläuft.
            $vorhanden = $anmeldung->person->qualifikationen()->where('art', (int) $this->wert)->get()
                ->contains(fn (Qualifikation $q): bool => $q->gueltig_bis === null || $stichtag === null || $q->gueltig_bis->gt($stichtag));

            return $this->personendaten($anmeldung) + [
                'Qualifikation vorhanden' => $vorhanden ? 'Qualifikation vorhanden: '.$this->art() : 'Qualifikation nicht vorhanden',
            ];
        })->all();

        return $this->sortieren($datensaetze, ['Nachname', 'Vorname', 'Geburtsdatum']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(540),
            new Spalte('Nachname', 1920, 'Nachname'),
            new Spalte('Vorname', 1830, 'Vorname'),
            new Spalte('Geb. Datum', 1440, 'Geburtsdatum'),
            new Spalte('E-Mail-Adresse', 4080, 'E-Mail'),
            new Spalte('Qualifikation vorhanden', 5295, 'Qualifikation vorhanden'),
        ];
    }
}

<?php

namespace App\Listen\Stammdaten;

use App\Listen\Spalte;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;

/**
 * Munus 1: Bericht 104 „Mitarbeiterliste nach Personen“: alle Aufgaben je Person, auch
 * beendete (grau).
 */
class GemeindeMitarbeiterPersonen extends Gemeindeliste
{
    public static function nummer(): ?int
    {
        return 104;
    }

    public static function titel(): string
    {
        return 'Mitarbeiterliste der Gemeinde nach Personen';
    }

    public function abschnitt(): ?string
    {
        return 'Person';
    }

    public function farbe(array $datensatz): ?string
    {
        return ($datensatz['_beendet'] ?? false) ? '808080' : null;
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        foreach ($this->zuordnungen() as $zuordnung) {
            /** @var PersonGemeinde $zuordnung */
            $person = $zuordnung->person;
            foreach ($zuordnung->aufgaben as $aufgabe) {
                /** @var PersonGemeindeAufgabe $aufgabe */
                $zeilen[] = [
                    'Person' => trim($person->nachname.', '.$person->vorname, ', '),
                    'Nachname' => $person->nachname, 'Vorname' => $person->vorname, 'Person-ID' => $person->id,
                    'Funktion' => $aufgabe->bezeichnung(),
                    'Beginn' => $aufgabe->beginn?->format('d.m.Y'), '_beginn' => $aufgabe->beginn?->format('Y-m-d'),
                    'Ende' => $aufgabe->ende?->format('d.m.Y'),
                    'Status' => self::laufend($aufgabe) ? 'aktuell' : 'beendet', '_beendet' => ! self::laufend($aufgabe),
                ];
            }
        }

        return self::sortiert($zeilen, ['Nachname', 'Vorname', 'Person-ID', '_beginn', 'Funktion']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Funktion (Art der Mitarbeit)', 6000, 'Funktion'),
            new Spalte('Beginn', 1300, 'Beginn'),
            new Spalte('Ende', 1300, 'Ende'),
            new Spalte('Status', 1300, 'Status'),
        ];
    }
}

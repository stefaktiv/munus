<?php

namespace App\Listen;

use App\Models\Ressource;

/**
 * Munus 1: Bericht „Freizeitanmeldung Übersicht Workshops“: je Auswahlmöglichkeit (z. B. ein
 * Workshop) ein Abschnitt mit den Personen, die sie gewählt haben, Teilnehmer und Mitarbeiter.
 */
class TeilnehmerJeAuswahl extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return null;
    }

    public static function titel(): string
    {
        return 'Personen je Auswahlmöglichkeit (z. B. Workshops)';
    }

    public static function gruppe(): string
    {
        return 'weitere';
    }

    public function querformat(): bool
    {
        return false;
    }

    public function abschnitt(): ?string
    {
        return 'Auswahlmöglichkeit';
    }

    public function datensaetze(): array
    {
        $datensaetze = [];
        foreach ($this->alleAnmeldungen() as $anmeldung) {
            $anmeldung->loadMissing('ressourcen.option');
            foreach ($anmeldung->ressourcen->whereNotNull('freizeitoption_id') as $ressource) {
                /** @var Ressource $ressource */
                $datensaetze[] = $this->personendaten($anmeldung) + [
                    'Auswahlmöglichkeit' => trim(($ressource->option?->titel ? $ressource->option->titel.': ' : '').$ressource->titel),
                    'Ressource-ID' => $ressource->id,
                ];
            }
        }

        return $this->sortieren($datensaetze, ['Auswahlmöglichkeit', 'Nachname', 'Vorname']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname', 2600, 'Nachname'),
            new Spalte('Vorname', 2200, 'Vorname'),
            new Spalte('Alter', 800, 'Alter', 'rechts'),
            new Spalte('Status', 1800, 'Status'),
            new Spalte('Gruppe', 2400, 'Gruppe'),
        ];
    }
}

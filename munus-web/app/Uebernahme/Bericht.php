<?php

namespace App\Uebernahme;

/**
 * Ergebnis einer Übernahme: Zähler je Tabelle, abgewiesene Zeilen und Hinweise. Enthält
 * nur Tabellennamen, IDs und Gründe, keine Inhalte der Daten.
 */
class Bericht
{
    /** @var array<string, array{gelesen: int, uebernommen: int, abgewiesen: int}> */
    public array $tabellen = [];

    /** @var list<string> */
    public array $abgewiesen = [];

    /** @var list<string> */
    public array $hinweise = [];

    /** @var list<string> */
    public array $nichtVerarbeitet = [];

    public function gelesen(string $tabelle, int $anzahl): void
    {
        $this->tabellen[$tabelle] = ['gelesen' => $anzahl, 'uebernommen' => 0, 'abgewiesen' => 0];
    }

    public function uebernommen(string $tabelle, int $anzahl = 1): void
    {
        $this->tabellen[$tabelle]['uebernommen'] += $anzahl;
    }

    public function abweisen(string $tabelle, mixed $id, string $grund): void
    {
        $this->tabellen[$tabelle]['abgewiesen']++;
        $this->abgewiesen[] = "{$tabelle} ID {$id}: {$grund}";
    }

    public function hinweis(string $text): void
    {
        $this->hinweise[] = $text;
    }
}

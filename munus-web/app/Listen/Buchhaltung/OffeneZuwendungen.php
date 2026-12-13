<?php

namespace App\Listen\Buchhaltung;

use App\Buchhaltung\Zuwendungen;
use App\Listen\Spalte;

/** Prüfliste: Spender mit Spenden des Jahres, die noch nicht bestätigt sind. */
class OffeneZuwendungen extends Buchhaltungsliste
{
    public static function titel(): string
    {
        return 'Noch nicht bestätigte Spenden';
    }

    public static function gruppe(): string
    {
        return 'pruefung';
    }

    public function querformat(): bool
    {
        return false;
    }

    /** Nur Spender ohne gültige Anschrift? */
    protected function nurOhneAnschrift(): bool
    {
        return false;
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Spender', 3000, 'Spender'),
            new Spalte('Anschrift', 3600, 'Anschrift'),
            new Spalte('Zuwendungen', 1200, 'Zuwendungen', 'rechts'),
            new Spalte('Summe', 1300, 'Summe', 'rechts'),
        ];
    }

    public function datensaetze(): array
    {
        return Zuwendungen::offene($this->jahr)
            ->filter(fn (array $s): bool => ! $this->nurOhneAnschrift() || $s['anschrift'] === null)
            ->map(fn (array $s): array => ['Spender' => $s['name'], 'Anschrift' => $s['anschrift'] !== null ? str_replace("\n", ', ', $s['anschrift']) : 'fehlt',
                'Zuwendungen' => $s['anzahl'], 'Summe' => self::euro($s['summe'])])
            ->values()->all();
    }
}

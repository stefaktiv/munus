<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Spalte;
use App\Models\Konto;
use App\Models\Umsatz;

/** Munus 1: „Übersicht Finanzkonten“: Stand jedes Bank- und Kassenkontos am Anfang und Ende des Jahres. */
class Finanzkontenuebersicht extends Buchhaltungsliste
{
    public static function titel(): string
    {
        return 'Übersicht der Finanzkonten';
    }

    public function spalten(): array
    {
        return [
            new Spalte('Finanzkonto', 4500, 'Finanzkonto'),
            new Spalte('Stand am 01.01.', 1600, 'Stand 01.01.', 'rechts'),
            new Spalte('Eingänge', 1600, 'Eingänge', 'rechts'),
            new Spalte('Ausgänge', 1600, 'Ausgänge', 'rechts'),
            new Spalte('Stand am 31.12.', 1600, 'Stand 31.12.', 'rechts'),
            new Spalte('Nicht verbucht', 1600, 'Nicht verbucht', 'rechts'),
        ];
    }

    public function fussnote(): ?string
    {
        return 'Die Stände ergeben sich aus den erfassten Umsätzen. Wurde der Anfangsbestand eines Kontos in diesem Jahr erfasst, steht er unter „Stand am 01.01.“. „Nicht verbucht“ ist der Teil der Umsätze des Jahres, dem keine Buchung zugeordnet ist.';
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        $gesamt = array_fill(0, 5, 0.0);
        foreach (Umsatz::finanzkonten()->get() as $konto) {
            /** @var Konto $konto */
            $imJahr = fn () => Umsatz::query()->where('konto_id', $konto->id)
                ->whereBetween('buchungstag', [$this->beginn()->toDateString(), $this->ende()->toDateString()]);
            $abfrage = fn () => $imJahr()->where('anfangsbestand', false);
            $werte = [
                Umsatz::kassenstand($konto, $this->beginn()->copy()->subDay()) + (float) $imJahr()->where('anfangsbestand', true)->sum('betrag'),
                (float) $abfrage()->where('betrag', '>', 0)->sum('betrag'),
                (float) $abfrage()->where('betrag', '<', 0)->sum('betrag'),
                Umsatz::kassenstand($konto, $this->ende()),
                (float) $abfrage()->selectRaw('coalesce(sum(betrag - '.Umsatz::verbuchtSql().'), 0) as rest')->value('rest'),
            ];
            foreach ($werte as $i => $w) {
                $gesamt[$i] += $w;
            }
            $zeilen[] = $this->zeile(Umsatz::kontobezeichnung($konto), $werte);
        }
        if (count($zeilen) > 1) {
            $zeilen[] = ['_fett' => true, ...$this->zeile('Summe', $gesamt)];
        }

        return $zeilen;
    }

    /** @param  array<int, float>  $werte @return array<string, mixed> */
    private function zeile(string $name, array $werte): array
    {
        return ['Finanzkonto' => $name, 'Stand 01.01.' => self::euro($werte[0]), 'Eingänge' => self::euro($werte[1]),
            'Ausgänge' => self::euro($werte[2]), 'Stand 31.12.' => self::euro($werte[3]), 'Nicht verbucht' => self::euro($werte[4])];
    }
}

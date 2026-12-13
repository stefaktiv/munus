<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Spalte;
use App\Models\Buchung;
use App\Models\Buchungsschlagwort;

/** Munus 1: „Übersicht der Buchungsschlagworte“: Einnahmen, Ausgaben, Saldo und Anzahl je Schlagwort im Jahr. */
class SchlagworteUebersicht extends Buchhaltungsliste
{
    public static function titel(): string
    {
        return 'Übersicht der Schlagworte';
    }

    public function querformat(): bool
    {
        return false;
    }

    public function spalten(): array
    {
        return [
            new Spalte('Schlagwort', 4000, 'Schlagwort'),
            new Spalte('Buchungen', 1100, 'Buchungen', 'rechts'),
            new Spalte('Einnahmen', 1500, 'Einnahmen', 'rechts'),
            new Spalte('Ausgaben', 1500, 'Ausgaben', 'rechts'),
            new Spalte('Saldo', 1500, 'Saldo', 'rechts'),
        ];
    }

    public function datensaetze(): array
    {
        $summen = Buchung::query()->whereNotNull('buchungsschlagwort_id')
            ->whereBetween('datum', [$this->beginn()->toDateString(), $this->ende()->toDateString()])
            ->groupBy('buchungsschlagwort_id')->select('buchungsschlagwort_id')
            ->selectRaw('count(*) as anzahl, sum(case when betrag > 0 then betrag else 0 end) as einnahmen, sum(case when betrag < 0 then betrag else 0 end) as ausgaben')
            ->toBase()->get()->keyBy('buchungsschlagwort_id');
        $zeilen = [];
        $gesamt = [0, 0.0, 0.0];
        foreach (Buchungsschlagwort::query()->orderBy('titel')->get() as $wort) {
            $s = $summen->get($wort->id);
            if ($s === null) {
                continue;
            }
            $gesamt = [$gesamt[0] + $s->anzahl, $gesamt[1] + $s->einnahmen, $gesamt[2] + $s->ausgaben];
            $zeilen[] = ['Schlagwort' => $wort->titel, 'Buchungen' => (int) $s->anzahl, 'Einnahmen' => self::euro($s->einnahmen),
                'Ausgaben' => self::euro($s->ausgaben), 'Saldo' => self::euro((float) $s->einnahmen + (float) $s->ausgaben)];
        }
        if ($zeilen !== []) {
            $zeilen[] = ['_fett' => true, 'Schlagwort' => 'Summe', 'Buchungen' => $gesamt[0], 'Einnahmen' => self::euro($gesamt[1]),
                'Ausgaben' => self::euro($gesamt[2]), 'Saldo' => self::euro($gesamt[1] + $gesamt[2])];
        }

        return $zeilen;
    }
}

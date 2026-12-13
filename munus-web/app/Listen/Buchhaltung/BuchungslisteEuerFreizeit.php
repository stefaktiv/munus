<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Freizeitliste;
use App\Listen\Spalte;
use App\Models\Buchung;

/**
 * Munus 1: Bericht 72 „Buchungsliste EÜR der Freizeit“: alle Buchungen der Freizeit, die in
 * die EÜR eingehen (Geldeingänge der Teilnehmer, Einnahmen, Ausgaben), mit Person und Summe.
 */
class BuchungslisteEuerFreizeit extends Freizeitliste
{
    use MitBuchhaltung;

    public static function nummer(): ?int
    {
        return 72;
    }

    public static function titel(): string
    {
        return 'Buchungsliste EÜR der Freizeit';
    }

    public static function gruppe(): string
    {
        return 'buchhaltung';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Datum', 1100, 'Datum'),
            new Spalte('Buchungsart', 2800, 'Buchungsart'),
            new Spalte('Text', 4400, 'Text'),
            new Spalte('Schlagwort', 2000, 'Schlagwort'),
            new Spalte('Beleg', 1100, 'Beleg'),
            new Spalte('Betrag', 1400, 'Betrag', 'rechts'),
        ];
    }

    public function datensaetze(): array
    {
        $summe = 0.0;
        $zeilen = Buchung::query()->where('freizeit_id', $this->freizeit->id)->euer()
            ->with(['buchungsart', 'person', 'buchungsschlagwort'])->orderBy('datum')->orderBy('id')->get()
            ->map(function (Buchung $b) use (&$summe): array {
                $summe += (float) $b->betrag;

                return ['Buchung-ID' => $b->id, 'Datum' => $b->datum->format('d.m.Y'),
                    'Buchungsart' => $b->buchungsart_id.' '.$b->buchungsart?->titel,
                    'Text' => trim(($b->text ?? '').($b->person ? ' '.$b->person->vorname.' '.$b->person->nachname : '')),
                    'Schlagwort' => $b->buchungsschlagwort?->titel,
                    'Beleg' => $b->beleg_fehlt ? 'fehlt' : $b->belegnummer,
                    'Betrag' => self::euro($b->betrag)];
            })->all();
        $zeilen[] = ['_fett' => true, 'Buchungsart' => 'Summe', 'Betrag' => self::euro($summe)];

        return $zeilen;
    }
}

<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Spalte;
use App\Models\Buchungsart;
use App\Models\Protokolleintrag;

/** Munus 1: „Gelöschte Buchungen“ (LogBU): im Jahr gelöschte Buchungen laut Protokoll. */
class GeloeschteBuchungen extends Buchhaltungsliste
{
    public static function titel(): string
    {
        return 'Gelöschte Buchungen';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Gelöscht am', 1600, 'Gelöscht am'),
            new Spalte('Gelöscht von', 2200, 'Gelöscht von'),
            new Spalte('Datum', 1100, 'Datum'),
            new Spalte('Buchungsart', 2600, 'Buchungsart'),
            new Spalte('Text', 4200, 'Text'),
            new Spalte('Betrag', 1400, 'Betrag', 'rechts'),
        ];
    }

    public function datensaetze(): array
    {
        $arten = Buchungsart::query()->pluck('titel', 'id');

        return Protokolleintrag::query()->with('benutzer')
            ->where('tabelle', 'buchungen')->where('aktion', Protokolleintrag::GELOESCHT)
            ->whereBetween('zeitpunkt', [$this->beginn(), $this->ende()])
            ->orderBy('zeitpunkt')->get()
            ->map(function (Protokolleintrag $e) use ($arten): array {
                $alt = fn (string $feld) => $e->aenderungen[$feld]['alt'] ?? null;
                $datum = $alt('datum');

                return ['Buchung-ID' => $e->datensatz_id, 'Gelöscht am' => $e->zeitpunkt->format('d.m.Y H:i'),
                    'Gelöscht von' => $e->benutzer ? $e->benutzer->vorname.' '.$e->benutzer->nachname : null,
                    'Datum' => $datum ? date('d.m.Y', strtotime((string) $datum)) : null,
                    'Buchungsart' => $alt('buchungsart_id') ? $alt('buchungsart_id').' '.$arten->get($alt('buchungsart_id')) : null,
                    'Text' => $alt('text') ?? $e->hinweis, 'Betrag' => self::euro($alt('betrag'))];
            })->all();
    }
}

<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Spalte;
use App\Models\Zuwendungsbestaetigung;

/** Register der Zuwendungsbestätigungen eines Jahres (neu gegenüber Munus 1). */
class Zuwendungsregister extends Buchhaltungsliste
{
    public static function titel(): string
    {
        return 'Register der Zuwendungsbestätigungen';
    }

    public function spalten(): array
    {
        return [
            new Spalte('Nummer', 1200, 'Nummer'),
            new Spalte('Ausgestellt', 1100, 'Ausgestellt'),
            new Spalte('Zuwendender', 3200, 'Zuwendender'),
            new Spalte('Zeitraum', 2200, 'Zeitraum'),
            new Spalte('Art', 800, 'Art'),
            new Spalte('Betrag', 1300, 'Betrag', 'rechts'),
            new Spalte('Stand', 3000, 'Stand'),
        ];
    }

    public function fussnote(): ?string
    {
        return 'Die Summe enthält nur gültige Bestätigungen.';
    }

    public function datensaetze(): array
    {
        $liste = Zuwendungsbestaetigung::query()->with(['ersetzt', 'ersetztDurch'])->where('jahr', $this->jahr)->orderBy('laufnummer')->get();
        $zeilen = $liste->map(fn (Zuwendungsbestaetigung $z): array => [
            'Nummer' => $z->nummer, 'Ausgestellt' => $z->angelegt_am->format('d.m.Y'),
            'Zuwendender' => $z->empfaenger_name,
            'Zeitraum' => $z->einzelbestaetigung ? $z->beginn->format('d.m.Y') : $z->beginn->format('d.m.Y').' – '.$z->ende->format('d.m.Y'),
            'Art' => $z->einzelbestaetigung ? 'Einzel' : 'Sammel', 'Betrag' => self::euro($z->betrag),
            'Stand' => trim(Zuwendungsbestaetigung::STAENDE[$z->stand][0].' '.match ($z->stand) {
                Zuwendungsbestaetigung::ERSETZT => 'durch '.$z->ersetztDurch?->nummer,
                Zuwendungsbestaetigung::ZURUECKGEZOGEN => '('.$z->zurueckgezogen_grund.')',
                default => $z->ersetzt ? '(Ersatz für '.$z->ersetzt->nummer.')' : '',
            }),
        ])->all();
        if ($zeilen !== []) {
            $zeilen[] = ['_fett' => true, 'Zuwendender' => 'Summe gültiger Bestätigungen',
                'Betrag' => self::euro($liste->where('stand', Zuwendungsbestaetigung::GUELTIG)->sum('betrag'))];
        }

        return $zeilen;
    }
}

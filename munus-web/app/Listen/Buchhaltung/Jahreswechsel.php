<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Spalte;
use App\Models\Buchung;
use Illuminate\Database\Eloquent\Builder;

/**
 * Prüfliste: Buchungen, deren Datum in einem anderen Jahr liegt als der Buchungstag des
 * zugeordneten Umsatzes; berücksichtigt wird jede Buchung, bei der eines der beiden Daten im Jahr liegt.
 */
class Jahreswechsel extends Buchhaltungsliste
{
    public static function titel(): string
    {
        return 'Buchungen über den Jahreswechsel';
    }

    public static function gruppe(): string
    {
        return 'pruefung';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Buchungsdatum', 1400, 'Buchungsdatum'),
            new Spalte('Umsatzdatum', 1400, 'Umsatzdatum'),
            new Spalte('Buchungsart', 2600, 'Buchungsart'),
            new Spalte('Text', 4400, 'Text'),
            new Spalte('Betrag', 1400, 'Betrag', 'rechts'),
        ];
    }

    public function datensaetze(): array
    {
        return Buchung::query()->with(['umsatz', 'buchungsart'])
            ->whereHas('umsatz', fn (Builder $u) => $u->whereRaw('year(umsaetze.buchungstag) <> year(buchungen.datum)')
                ->where(fn (Builder $q) => $q->whereYear('umsaetze.buchungstag', $this->jahr)->orWhereYear('buchungen.datum', $this->jahr)))
            ->orderBy('datum')->orderBy('id')->get()
            ->map(fn (Buchung $b): array => ['Buchung-ID' => $b->id, 'Buchungsdatum' => $b->datum->format('d.m.Y'),
                'Umsatzdatum' => $b->umsatz?->buchungstag->format('d.m.Y'),
                'Buchungsart' => $b->buchungsart_id.' '.$b->buchungsart?->titel, 'Text' => $b->text, 'Betrag' => self::euro($b->betrag)])
            ->all();
    }
}

<?php

namespace App\Listen\Buchhaltung;

use App\Models\Buchung;
use App\Models\Buchungskonto;
use Illuminate\Database\Eloquent\Builder;

/** Munus 1: „Einnahmen-Überschuss-Rechnung EÜR - Ausgabe der Einzelposten“, je Konto oder Freizeit. */
class EuerEinzelposten extends Buchungsliste
{
    public static function titel(): string
    {
        return 'Einnahmen-Überschuss-Rechnung mit Einzelposten';
    }

    public static function gruppe(): string
    {
        return 'euer';
    }

    protected function abfrage(): Builder
    {
        return Buchung::query()->euer()
            ->where(fn (Builder $q) => $q->whereNotNull('freizeit_id')
                ->orWhereHas('buchungskonto', fn (Builder $k) => Buchungskonto::inEuer($k)));
    }

    protected function abschnittVon(Buchung $buchung): ?string
    {
        return $buchung->buchungskonto ? $buchung->buchungskonto->kontonummer().' '.$buchung->buchungskonto->titel
            : trim(($buchung->freizeit?->kontonummer($buchung->betrag > 0) ?? 'Freizeit').' '.$buchung->freizeit?->bezeichnung());
    }
}

<?php

namespace App\Vorlagen;

use App\Models\Buchung;
use App\Models\Umsatz;
use Illuminate\Database\Eloquent\Collection as EloquentCollection;
use Illuminate\Support\Collection;

/**
 * Belegaufkleber (Munus 1: Bericht 403): ein Etikett je Buchung mit Buchungsnummer, Datum,
 * Konto und Buchungskonto, zum Aufkleben auf den Papierbeleg. Format 62 × 29 mm, passend für
 * gängige Etikettendrucker; jede Buchung auf einer eigenen Seite.
 */
class Belegaufkleber
{
    public const BREITE = 62;

    public const HOEHE = 29;

    /** @param  Collection<int, Buchung>  $buchungen */
    public static function pdf(Collection $buchungen): string
    {
        $buchungen = (new EloquentCollection($buchungen->all()))->loadMissing(['buchungskonto.kategorie', 'buchungsart', 'umsatz.konto']);

        return Pdf::aus('versand.belegaufkleber', [
            'aufkleber' => $buchungen->map(fn (Buchung $b): array => [
                'nummer' => $b->id,
                'datum' => $b->datum?->format('d.m.Y'),
                'betrag' => Buchung::euro($b->betrag),
                'konto' => $b->umsatz?->konto ? Umsatz::kontobezeichnung($b->umsatz->konto) : null,
                'buchungskonto' => $b->buchungskonto?->bezeichnung() ?? $b->buchungsart?->titel,
            ])->values()->all(),
        ], [0, 0, Pdf::mm(self::BREITE), Pdf::mm(self::HOEHE)]);
    }

    /** @param  Collection<int, Buchung>  $buchungen */
    public static function dateiname(Collection $buchungen): string
    {
        return 'belegaufkleber-'.($buchungen->count() === 1 ? $buchungen->first()->id : $buchungen->count().'-buchungen').'.pdf';
    }
}

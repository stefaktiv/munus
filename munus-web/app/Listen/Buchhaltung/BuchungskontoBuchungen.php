<?php

namespace App\Listen\Buchhaltung;

use App\Models\Buchung;
use App\Models\Buchungskonto;
use Illuminate\Database\Eloquent\Builder;

/** Munus 1: „Liste der Einzelbuchungen eines Buchungskontos“ (alle Buchungsarten, auch Kostenrahmen). */
class BuchungskontoBuchungen extends Buchungsliste
{
    public static function titel(): string
    {
        return 'Buchungen eines Buchungskontos';
    }

    public static function auswahlfeld(): ?array
    {
        return ['bezeichnung' => 'Buchungskonto', 'optionen' => Buchungskonto::query()->with('kategorie')->get()
            ->sortBy(fn (Buchungskonto $k): string => $k->kontonummer())
            ->mapWithKeys(fn (Buchungskonto $k): array => [$k->id => $k->kontonummer().' '.$k->titel])->all()];
    }

    public function ueberschrift(): string
    {
        $konto = Buchungskonto::query()->find($this->auswahl);

        return 'Buchungen Konto '.($konto ? $konto->kontonummer().' '.$konto->titel : '?');
    }

    protected function abfrage(): Builder
    {
        return Buchung::query()->where('buchungskonto_id', $this->auswahl ?? 0);
    }
}

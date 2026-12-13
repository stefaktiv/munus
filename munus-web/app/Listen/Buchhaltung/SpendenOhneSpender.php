<?php

namespace App\Listen\Buchhaltung;

use App\Models\Buchung;
use Illuminate\Database\Eloquent\Builder;

/** Prüfliste (Munus 1: „Spender fehlt“ in der Qualitätssicherung): Spenden ohne Person, Organisation oder Gemeinde. */
class SpendenOhneSpender extends Buchungsliste
{
    public static function titel(): string
    {
        return 'Spenden ohne Spender';
    }

    public static function gruppe(): string
    {
        return 'pruefung';
    }

    protected function abfrage(): Builder
    {
        return Buchung::query()->whereHas('buchungsart', fn (Builder $a) => $a->where('spendenquittung', true))
            ->whereNull('person_id')->whereNull('organisation_id')->whereNull('gemeinde_id')->whereNull('storno_von_id');
    }
}

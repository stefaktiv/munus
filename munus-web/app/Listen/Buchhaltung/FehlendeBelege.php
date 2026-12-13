<?php

namespace App\Listen\Buchhaltung;

use App\Models\Buchung;
use Illuminate\Database\Eloquent\Builder;

/** Prüfliste: EÜR-Buchungen eines Jahres, bei denen der Beleg fehlt. */
class FehlendeBelege extends Buchungsliste
{
    public static function titel(): string
    {
        return 'Buchungen mit fehlendem Beleg';
    }

    public static function gruppe(): string
    {
        return 'pruefung';
    }

    protected function abfrage(): Builder
    {
        return Buchung::query()->euer()->where('beleg_fehlt', true);
    }
}

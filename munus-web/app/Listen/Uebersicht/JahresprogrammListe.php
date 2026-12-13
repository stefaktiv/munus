<?php

namespace App\Listen\Uebersicht;

use App\Models\Freizeit;
use Illuminate\Database\Eloquent\Builder;

/**
 * Munus 1: Bericht 95 „Ausgabe für gedrucktes Jahresprogramm“: Freizeiten eines Jahres, die im
 * gedruckten Jahresprogramm erscheinen sollen (Veröffentlichung, Katalog 27), ohne abgesagte.
 */
class JahresprogrammListe extends Freizeitenuebersicht
{
    public static function nummer(): ?int
    {
        return 95;
    }

    public static function titel(): string
    {
        return 'Jahresprogramm (Liste)';
    }

    public static function felder(): array
    {
        return ['jahr'];
    }

    protected function auswahl(): Builder
    {
        return self::fuerJahresprogramm($this->freizeiten());
    }

    /** @param  Builder<Freizeit>  $abfrage @return Builder<Freizeit> */
    public static function fuerJahresprogramm(Builder $abfrage): Builder
    {
        return $abfrage->where('veroeffentlichung', '>=', Freizeit::VEROEFFENTLICHUNG_JAHRESPROGRAMM)
            ->where(fn (Builder $q) => $q->whereNull('status')->orWhere('status', '!=', Freizeit::STATUS_ABGESAGT));
    }
}

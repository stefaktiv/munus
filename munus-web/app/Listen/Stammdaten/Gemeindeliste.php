<?php

namespace App\Listen\Stammdaten;

use App\Models\Gemeinde;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;
use Illuminate\Support\Collection;

/** Gemeinsame Abfragen der Gemeindelisten. */
abstract class Gemeindeliste extends Stammdatenliste
{
    public static function fuer(): string
    {
        return Gemeinde::class;
    }

    /** Aktuelle Zuordnungen von Personen zur Gemeinde. @return Collection<int, PersonGemeinde> */
    protected function zuordnungen(): Collection
    {
        return PersonGemeinde::query()->where('gemeinde_id', $this->datensatz->getKey())->where('inaktuell', false)
            ->whereHas('person')->with(['person', 'aufgaben'])->get();
    }

    /** Läuft die Aufgabe noch? (nicht inaktuell, Ende nicht überschritten) */
    protected static function laufend(PersonGemeindeAufgabe $aufgabe): bool
    {
        return ! $aufgabe->inaktuell && ($aufgabe->ende === null || $aufgabe->ende->gte(today()));
    }
}

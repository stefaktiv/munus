<?php

namespace App\Listen\Buchhaltung;

use App\Models\Buchung;
use App\Models\Buchungsschlagwort;
use Illuminate\Database\Eloquent\Builder;

/** Munus 1: „Die Buchungsliste für ein bestimmtes Jahr eines bestimmten Schlagwortes“. */
class SchlagwortBuchungen extends Buchungsliste
{
    public static function titel(): string
    {
        return 'Buchungen eines Schlagworts';
    }

    public static function auswahlfeld(): ?array
    {
        return ['bezeichnung' => 'Schlagwort', 'optionen' => Buchungsschlagwort::query()->orderBy('titel')->pluck('titel', 'id')->all()];
    }

    public function ueberschrift(): string
    {
        return 'Buchungen Schlagwort „'.(Buchungsschlagwort::query()->whereKey($this->auswahl)->value('titel') ?? '?').'“';
    }

    protected function abfrage(): Builder
    {
        return Buchung::query()->where('buchungsschlagwort_id', $this->auswahl ?? 0);
    }
}

<?php

namespace App\Models\Pivots;

use App\Models\Kalendereintrag;
use App\Models\Person;

/** Verknüpfung eines Kalendereintrags mit einer Person (Munus 1: KalVerknüpfung). */
class KalendereintragPerson extends Zuordnung
{
    protected $table = 'kalendereintrag_person';

    protected function hinweis(): string
    {
        return (Kalendereintrag::query()->find($this->kalendereintrag_id)?->titel ?? '?').': '
            .(Person::query()->withTrashed()->find($this->person_id)?->name() ?? '?');
    }
}

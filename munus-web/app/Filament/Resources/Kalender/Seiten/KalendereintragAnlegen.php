<?php

namespace App\Filament\Resources\Kalender\Seiten;

use App\Filament\Resources\Kalender\KalendereintragResource;
use App\Models\Person;
use Filament\Resources\Pages\CreateRecord;

class KalendereintragAnlegen extends CreateRecord
{
    protected static string $resource = KalendereintragResource::class;

    /** Aus dem Reiter „Termine“ einer Person: die Person ist schon eingetragen. */
    protected function afterFill(): void
    {
        $person = request()->integer('person');
        if ($person > 0 && Person::query()->whereKey($person)->exists()) {
            $this->data['personen'] = [(string) $person];
        }
    }

    protected function getRedirectUrl(): string
    {
        return $this->getResource()::getUrl('edit', ['record' => $this->getRecord()]);
    }
}

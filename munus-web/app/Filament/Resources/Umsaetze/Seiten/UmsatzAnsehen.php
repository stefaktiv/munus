<?php

namespace App\Filament\Resources\Umsaetze\Seiten;

use App\Filament\Resources\Umsaetze\UmsatzResource;
use Filament\Resources\Pages\ViewRecord;

class UmsatzAnsehen extends ViewRecord
{
    protected static string $resource = UmsatzResource::class;

    public function getTitle(): string
    {
        return 'Umsatz '.$this->getRecord()->bezeichnung();
    }
}

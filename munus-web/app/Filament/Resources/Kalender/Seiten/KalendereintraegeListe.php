<?php

namespace App\Filament\Resources\Kalender\Seiten;

use App\Filament\Resources\Kalender\KalendereintragResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class KalendereintraegeListe extends ListRecords
{
    protected static string $resource = KalendereintragResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

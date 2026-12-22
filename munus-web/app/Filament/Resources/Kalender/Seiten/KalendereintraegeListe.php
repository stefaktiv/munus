<?php

namespace App\Filament\Resources\Kalender\Seiten;

use App\Filament\Resources\Kalender\KalendereintragResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class KalendereintraegeListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = KalendereintragResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

<?php

namespace App\Filament\Resources\Kalender\Seiten;

use App\Filament\Resources\Kalender\KalendereintragResource;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;

class KalendereintragAnsehen extends ViewRecord
{
    protected static string $resource = KalendereintragResource::class;

    protected function getHeaderActions(): array
    {
        return [EditAction::make()];
    }
}

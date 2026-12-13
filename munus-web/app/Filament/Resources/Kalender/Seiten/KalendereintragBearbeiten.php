<?php

namespace App\Filament\Resources\Kalender\Seiten;

use App\Filament\Resources\Kalender\KalendereintragResource;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;

class KalendereintragBearbeiten extends EditRecord
{
    protected static string $resource = KalendereintragResource::class;

    protected function getHeaderActions(): array
    {
        return [DeleteAction::make()];
    }
}

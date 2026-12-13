<?php

namespace App\Filament\Resources\Mailversaende\Seiten;

use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Filament\Widgets\VersandFortschritt;
use Filament\Resources\Pages\ViewRecord;

class MailversandAnsehen extends ViewRecord
{
    protected static string $resource = MailversandResource::class;

    protected function getHeaderWidgets(): array
    {
        return [VersandFortschritt::make(['starten' => request()->boolean('senden')])];
    }

    public function getHeaderWidgetsColumns(): int|array
    {
        return 1;
    }
}

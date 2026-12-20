<?php

namespace App\Filament\Resources\Mailversaende\Seiten;

use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Filament\Widgets\VersandFortschritt;
use Filament\Actions\Action;
use Filament\Resources\Pages\ViewRecord;
use Filament\Support\Icons\Heroicon;

class MailversandAnsehen extends ViewRecord
{
    protected static string $resource = MailversandResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('zurueck')->label('Zurück zur Freizeit')->icon(Heroicon::OutlinedArrowUturnLeft)->color('gray')
                ->visible(fn (): bool => $this->getRecord()->freizeit_id !== null && $this->getRecord()->freizeit !== null)
                ->url(fn (): ?string => $this->getRecord()->freizeit_id !== null
                    ? FreizeitResource::getUrl('edit', ['record' => $this->getRecord()->freizeit_id]) : null),
        ];
    }

    protected function getHeaderWidgets(): array
    {
        return [VersandFortschritt::make(['starten' => request()->boolean('senden')])];
    }

    public function getHeaderWidgetsColumns(): int|array
    {
        return 1;
    }
}

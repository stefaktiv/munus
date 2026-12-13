<?php

namespace App\Filament\Resources\Gemeinden\Seiten;

use App\Filament\Aktionen\Stammdatenlisten;
use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Gemeinden\GemeindeResource;
use App\Models\Gemeinde;
use Filament\Actions\DeleteAction;
use Filament\Actions\RestoreAction;
use Filament\Resources\Pages\EditRecord;

class GemeindeBearbeiten extends EditRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = GemeindeResource::class;

    protected function getHeaderActions(): array
    {
        return [Stammdatenlisten::aktion(Gemeinde::class), DeleteAction::make(), RestoreAction::make()];
    }
}

<?php

namespace App\Filament\Resources\Verbaende\Seiten;

use App\Filament\Aktionen\Stammdatenlisten;
use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Verbaende\VerbandResource;
use App\Models\Verband;
use Filament\Actions\DeleteAction;
use Filament\Actions\RestoreAction;
use Filament\Resources\Pages\EditRecord;

class VerbandBearbeiten extends EditRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = VerbandResource::class;

    protected function getHeaderActions(): array
    {
        return [Stammdatenlisten::aktion(Verband::class), DeleteAction::make(), RestoreAction::make()];
    }
}

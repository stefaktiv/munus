<?php

namespace App\Filament\Resources\Jugendringe\Seiten;

use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Jugendringe\JugendringResource;
use Filament\Actions\DeleteAction;
use Filament\Actions\RestoreAction;
use Filament\Resources\Pages\EditRecord;

class JugendringBearbeiten extends EditRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = JugendringResource::class;

    protected function getHeaderActions(): array
    {
        return [DeleteAction::make(), RestoreAction::make()];
    }
}

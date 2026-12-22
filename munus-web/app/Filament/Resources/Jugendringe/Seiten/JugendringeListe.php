<?php

namespace App\Filament\Resources\Jugendringe\Seiten;

use App\Filament\Resources\Jugendringe\JugendringResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class JugendringeListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = JugendringResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

<?php

namespace App\Filament\Resources\Jugendringe\Seiten;

use App\Filament\Resources\Jugendringe\JugendringResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class JugendringeListe extends ListRecords
{
    protected static string $resource = JugendringResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

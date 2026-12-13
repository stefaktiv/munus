<?php

namespace App\Filament\Resources\Verbaende\Seiten;

use App\Filament\Resources\Verbaende\VerbandResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class VerbaendeListe extends ListRecords
{
    protected static string $resource = VerbandResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

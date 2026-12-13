<?php

namespace App\Filament\Resources\Freizeiten\Seiten;

use App\Filament\Resources\Freizeiten\FreizeitResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class FreizeitenListe extends ListRecords
{
    protected static string $resource = FreizeitResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

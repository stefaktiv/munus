<?php

namespace App\Filament\Resources\Personen\Seiten;

use App\Filament\Resources\Personen\PersonResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class PersonenListe extends ListRecords
{
    protected static string $resource = PersonResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

<?php

namespace App\Filament\Resources\Benutzer\Seiten;

use App\Filament\Resources\Benutzer\BenutzerResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class BenutzerListe extends ListRecords
{
    protected static string $resource = BenutzerResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

<?php

namespace App\Filament\Resources\Benutzer\Seiten;

use App\Filament\Resources\Benutzer\BenutzerResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class BenutzerListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = BenutzerResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

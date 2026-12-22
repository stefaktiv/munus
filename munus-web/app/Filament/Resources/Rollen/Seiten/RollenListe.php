<?php

namespace App\Filament\Resources\Rollen\Seiten;

use App\Filament\Resources\Rollen\RolleResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class RollenListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = RolleResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

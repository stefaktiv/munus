<?php

namespace App\Filament\Resources\Rollen\Seiten;

use App\Filament\Resources\Rollen\RolleResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class RollenListe extends ListRecords
{
    protected static string $resource = RolleResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

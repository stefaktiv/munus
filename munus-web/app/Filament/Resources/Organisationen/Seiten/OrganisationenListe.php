<?php

namespace App\Filament\Resources\Organisationen\Seiten;

use App\Filament\Resources\Organisationen\OrganisationResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class OrganisationenListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = OrganisationResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

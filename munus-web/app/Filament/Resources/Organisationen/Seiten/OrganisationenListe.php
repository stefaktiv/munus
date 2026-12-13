<?php

namespace App\Filament\Resources\Organisationen\Seiten;

use App\Filament\Resources\Organisationen\OrganisationResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class OrganisationenListe extends ListRecords
{
    protected static string $resource = OrganisationResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

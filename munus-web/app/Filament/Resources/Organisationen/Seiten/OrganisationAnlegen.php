<?php

namespace App\Filament\Resources\Organisationen\Seiten;

use App\Filament\Resources\Organisationen\OrganisationResource;
use Filament\Resources\Pages\CreateRecord;

class OrganisationAnlegen extends CreateRecord
{
    protected static string $resource = OrganisationResource::class;

    protected function getRedirectUrl(): string
    {
        return $this->getResource()::getUrl('edit', ['record' => $this->getRecord()]);
    }
}

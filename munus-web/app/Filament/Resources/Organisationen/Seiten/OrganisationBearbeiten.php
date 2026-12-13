<?php

namespace App\Filament\Resources\Organisationen\Seiten;

use App\Filament\Aktionen\Stammdatenlisten;
use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Organisationen\OrganisationResource;
use App\Models\Organisation;
use Filament\Actions\DeleteAction;
use Filament\Actions\RestoreAction;
use Filament\Resources\Pages\EditRecord;

class OrganisationBearbeiten extends EditRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = OrganisationResource::class;

    protected function getHeaderActions(): array
    {
        return [Stammdatenlisten::aktion(Organisation::class), DeleteAction::make(), RestoreAction::make()];
    }
}

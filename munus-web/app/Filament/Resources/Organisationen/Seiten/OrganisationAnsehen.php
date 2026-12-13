<?php

namespace App\Filament\Resources\Organisationen\Seiten;

use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Organisationen\OrganisationResource;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;

/** Ansicht für Benutzer ohne Recht zum Ändern. */
class OrganisationAnsehen extends ViewRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = OrganisationResource::class;

    protected function getHeaderActions(): array
    {
        return [EditAction::make()];
    }
}

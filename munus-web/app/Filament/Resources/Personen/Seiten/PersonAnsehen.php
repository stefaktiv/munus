<?php

namespace App\Filament\Resources\Personen\Seiten;

use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Personen\PersonResource;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;

/** Ansicht für Benutzer ohne Recht zum Ändern. */
class PersonAnsehen extends ViewRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = PersonResource::class;

    protected function getHeaderActions(): array
    {
        return [EditAction::make()];
    }
}

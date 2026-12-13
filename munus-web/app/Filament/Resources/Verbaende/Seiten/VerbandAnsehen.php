<?php

namespace App\Filament\Resources\Verbaende\Seiten;

use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Verbaende\VerbandResource;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;

/** Ansicht für Benutzer ohne Recht zum Ändern. */
class VerbandAnsehen extends ViewRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = VerbandResource::class;

    protected function getHeaderActions(): array
    {
        return [EditAction::make()];
    }
}

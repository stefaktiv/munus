<?php

namespace App\Filament\Resources\Freizeiten\Seiten;

use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Freizeiten\Widgets\Belegung;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;

/** Ansicht für Benutzer ohne Recht zum Ändern. */
class FreizeitAnsehen extends ViewRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = FreizeitResource::class;

    protected function getHeaderWidgets(): array
    {
        return [Belegung::class];
    }

    protected function getHeaderActions(): array
    {
        return [EditAction::make()];
    }
}

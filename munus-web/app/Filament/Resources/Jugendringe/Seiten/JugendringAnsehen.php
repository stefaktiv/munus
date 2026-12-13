<?php

namespace App\Filament\Resources\Jugendringe\Seiten;

use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Jugendringe\JugendringResource;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;

/** Ansicht für Benutzer ohne Recht zum Ändern. */
class JugendringAnsehen extends ViewRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = JugendringResource::class;

    protected function getHeaderActions(): array
    {
        return [EditAction::make()];
    }
}

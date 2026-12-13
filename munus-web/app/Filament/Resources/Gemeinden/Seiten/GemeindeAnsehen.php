<?php

namespace App\Filament\Resources\Gemeinden\Seiten;

use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Gemeinden\GemeindeResource;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;

/** Ansicht für Benutzer ohne Recht zum Ändern. */
class GemeindeAnsehen extends ViewRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = GemeindeResource::class;

    protected function getHeaderActions(): array
    {
        return [EditAction::make()];
    }
}

<?php

namespace App\Filament\Resources\Buchungen\Seiten;

use App\Filament\Resources\Buchungen\BuchungResource;
use Filament\Resources\Pages\ManageRecords;

class BuchungenVerwalten extends ManageRecords
{
    protected static string $resource = BuchungResource::class;

    protected function getHeaderActions(): array
    {
        return [BuchungResource::anlegenAktion()];
    }
}

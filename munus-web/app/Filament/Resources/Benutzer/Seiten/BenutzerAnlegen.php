<?php

namespace App\Filament\Resources\Benutzer\Seiten;

use App\Filament\Resources\Benutzer\BenutzerResource;
use Filament\Resources\Pages\CreateRecord;

class BenutzerAnlegen extends CreateRecord
{
    protected static string $resource = BenutzerResource::class;
}

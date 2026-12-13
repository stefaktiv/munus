<?php

namespace App\Filament\Resources\Benutzer\Seiten;

use App\Filament\Concerns\MitAussperrschutz;
use App\Filament\Resources\Benutzer\BenutzerResource;
use Filament\Resources\Pages\EditRecord;

class BenutzerBearbeiten extends EditRecord
{
    use MitAussperrschutz;

    protected static string $resource = BenutzerResource::class;
}

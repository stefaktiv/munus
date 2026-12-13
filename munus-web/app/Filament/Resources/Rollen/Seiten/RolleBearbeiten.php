<?php

namespace App\Filament\Resources\Rollen\Seiten;

use App\Filament\Concerns\MitAussperrschutz;
use App\Filament\Resources\Rollen\RolleResource;
use Filament\Resources\Pages\EditRecord;

class RolleBearbeiten extends EditRecord
{
    use MitAussperrschutz;

    protected static string $resource = RolleResource::class;

    protected function getHeaderActions(): array
    {
        return [RolleResource::loeschenAktion()];
    }
}

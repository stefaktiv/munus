<?php

namespace App\Filament\Resources\Rechte\Seiten;

use App\Filament\Concerns\MitAussperrschutz;
use App\Filament\Resources\Rechte\RechtResource;
use Filament\Resources\Pages\EditRecord;

class RechtBearbeiten extends EditRecord
{
    use MitAussperrschutz;

    protected static string $resource = RechtResource::class;
}

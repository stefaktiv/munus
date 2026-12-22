<?php

namespace App\Filament\Resources\Rechte\Seiten;

use App\Filament\Resources\Rechte\RechtResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Resources\Pages\ListRecords;

class RechteListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = RechtResource::class;
}

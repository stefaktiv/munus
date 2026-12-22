<?php

namespace App\Filament\Resources\Kataloge\Seiten;

use App\Filament\Resources\Kataloge\KatalogResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Resources\Pages\ListRecords;

class KatalogeListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = KatalogResource::class;
}

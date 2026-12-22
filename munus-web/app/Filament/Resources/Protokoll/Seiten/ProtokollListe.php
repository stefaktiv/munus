<?php

namespace App\Filament\Resources\Protokoll\Seiten;

use App\Filament\Resources\Protokoll\ProtokollResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Resources\Pages\ListRecords;

class ProtokollListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = ProtokollResource::class;
}

<?php

namespace App\Filament\Resources\Gemeinden\Seiten;

use App\Filament\Resources\Gemeinden\GemeindeResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class GemeindenListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = GemeindeResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}

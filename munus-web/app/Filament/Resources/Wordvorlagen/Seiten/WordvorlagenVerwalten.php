<?php

namespace App\Filament\Resources\Wordvorlagen\Seiten;

use App\Filament\Resources\Wordvorlagen\WordvorlageResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class WordvorlagenVerwalten extends ManageRecords
{
    protected static string $resource = WordvorlageResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()->label('Vorlage hochladen')];
    }
}

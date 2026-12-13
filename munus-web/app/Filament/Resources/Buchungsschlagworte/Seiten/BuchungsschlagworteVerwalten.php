<?php

namespace App\Filament\Resources\Buchungsschlagworte\Seiten;

use App\Filament\Resources\Buchungsschlagworte\BuchungsschlagwortResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class BuchungsschlagworteVerwalten extends ManageRecords
{
    protected static string $resource = BuchungsschlagwortResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()->createAnother(false)];
    }
}

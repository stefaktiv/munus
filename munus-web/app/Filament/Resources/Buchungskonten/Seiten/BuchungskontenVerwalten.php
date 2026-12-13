<?php

namespace App\Filament\Resources\Buchungskonten\Seiten;

use App\Filament\Resources\Buchungskonten\BuchungskontoResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;

class BuchungskontenVerwalten extends ManageRecords
{
    protected static string $resource = BuchungskontoResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()->label('Konto anlegen')->createAnother(false)];
    }
}

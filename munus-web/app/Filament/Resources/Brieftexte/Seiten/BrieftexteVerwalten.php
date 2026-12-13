<?php

namespace App\Filament\Resources\Brieftexte\Seiten;

use App\Filament\Resources\Brieftexte\BrieftextResource;
use App\Models\Brieftext;
use Filament\Resources\Pages\ManageRecords;

class BrieftexteVerwalten extends ManageRecords
{
    protected static string $resource = BrieftextResource::class;

    public function mount(): void
    {
        Brieftext::alleAnlegen();
        parent::mount();
    }

    protected function getHeaderActions(): array
    {
        return [];
    }
}

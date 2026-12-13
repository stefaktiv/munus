<?php

namespace App\Filament\Resources\Gemeinden\Seiten;

use App\Filament\Resources\Gemeinden\GemeindeResource;
use Filament\Resources\Pages\CreateRecord;

class GemeindeAnlegen extends CreateRecord
{
    protected static string $resource = GemeindeResource::class;

    protected function getRedirectUrl(): string
    {
        return $this->getResource()::getUrl('edit', ['record' => $this->getRecord()]);
    }
}

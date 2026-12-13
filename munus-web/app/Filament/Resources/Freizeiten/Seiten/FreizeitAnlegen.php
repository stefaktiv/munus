<?php

namespace App\Filament\Resources\Freizeiten\Seiten;

use App\Filament\Resources\Freizeiten\FreizeitResource;
use Filament\Resources\Pages\CreateRecord;

class FreizeitAnlegen extends CreateRecord
{
    protected static string $resource = FreizeitResource::class;

    protected function getRedirectUrl(): string
    {
        return $this->getResource()::getUrl('edit', ['record' => $this->getRecord()]);
    }
}

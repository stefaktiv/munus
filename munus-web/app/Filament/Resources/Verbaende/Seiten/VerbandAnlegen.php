<?php

namespace App\Filament\Resources\Verbaende\Seiten;

use App\Filament\Resources\Verbaende\VerbandResource;
use Filament\Resources\Pages\CreateRecord;

class VerbandAnlegen extends CreateRecord
{
    protected static string $resource = VerbandResource::class;

    protected function getRedirectUrl(): string
    {
        return $this->getResource()::getUrl('edit', ['record' => $this->getRecord()]);
    }
}

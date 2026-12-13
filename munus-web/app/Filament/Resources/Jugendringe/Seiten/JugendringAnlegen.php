<?php

namespace App\Filament\Resources\Jugendringe\Seiten;

use App\Filament\Resources\Jugendringe\JugendringResource;
use Filament\Resources\Pages\CreateRecord;

class JugendringAnlegen extends CreateRecord
{
    protected static string $resource = JugendringResource::class;

    protected function getRedirectUrl(): string
    {
        return $this->getResource()::getUrl('edit', ['record' => $this->getRecord()]);
    }
}

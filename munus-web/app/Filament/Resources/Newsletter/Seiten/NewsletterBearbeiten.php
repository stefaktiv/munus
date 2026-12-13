<?php

namespace App\Filament\Resources\Newsletter\Seiten;

use App\Filament\Resources\Newsletter\NewsletterResource;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;

class NewsletterBearbeiten extends EditRecord
{
    protected static string $resource = NewsletterResource::class;

    protected function getHeaderActions(): array
    {
        return [DeleteAction::make()->modalDescription('Mit dem Newsletter werden auch alle seine Abos gelöscht.')];
    }
}

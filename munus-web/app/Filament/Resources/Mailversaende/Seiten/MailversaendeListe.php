<?php

namespace App\Filament\Resources\Mailversaende\Seiten;

use App\Filament\Pages\Serienmail;
use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Actions\Action;
use Filament\Resources\Pages\ListRecords;
use Filament\Support\Icons\Heroicon;

class MailversaendeListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = MailversandResource::class;

    protected ?string $subheading = 'Text und Anhänge werden nach einem Jahr gelöscht; Empfänger, Betreff und Stand bleiben.';

    protected function getHeaderActions(): array
    {
        return [Action::make('neu')->label('Neue Serienmail')->icon(Heroicon::OutlinedEnvelope)->url(Serienmail::getUrl())->visible(fn (): bool => Serienmail::canAccess())];
    }
}

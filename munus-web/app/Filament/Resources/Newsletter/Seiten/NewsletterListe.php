<?php

namespace App\Filament\Resources\Newsletter\Seiten;

use App\Filament\Resources\Newsletter\NewsletterResource;
use App\Filament\Stammdaten\OhnePfad;
use App\Online\Hochladen;
use App\Online\OnlineFehler;
use App\Online\Verbindung;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ListRecords;
use Filament\Support\Icons\Heroicon;

class NewsletterListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = NewsletterResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('hochladen')->label('In die Onlinekomponente hochladen')->icon(Heroicon::OutlinedArrowUpTray)->color('gray')
                ->visible(fn (): bool => Verbindung::eingerichtet())
                ->requiresConfirmation()->modalHeading('Newsletter hochladen')
                ->modalDescription('Die aktuellen Newsletter ersetzen die bisherigen in der Onlinekomponente. Dort können sich Besucher '
                    .'für sie anmelden; die Abos kommen mit „Anmeldungen abholen“ zurück.')
                ->action(function (): void {
                    try {
                        $anzahl = app(Hochladen::class)->newsletter();
                        Notification::make()->success()->title($anzahl === 1 ? 'Ein Newsletter hochgeladen' : $anzahl.' Newsletter hochgeladen')->send();
                    } catch (OnlineFehler $f) {
                        Notification::make()->danger()->persistent()->title('Hochladen fehlgeschlagen')->body($f->getMessage())->send();
                    }
                }),
            CreateAction::make()->createAnother(false),
        ];
    }
}

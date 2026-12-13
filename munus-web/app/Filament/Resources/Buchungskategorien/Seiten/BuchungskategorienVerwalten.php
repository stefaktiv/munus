<?php

namespace App\Filament\Resources\Buchungskategorien\Seiten;

use App\Buchhaltung\Kontenrahmenvorlage;
use App\Filament\Resources\Buchungen\BuchungResource;
use App\Filament\Resources\Buchungskategorien\BuchungskategorieResource;
use App\Models\Buchungskategorie;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ManageRecords;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\HtmlString;

class BuchungskategorienVerwalten extends ManageRecords
{
    protected static string $resource = BuchungskategorieResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('vorlage')->label('Vorlage übernehmen')->icon(Heroicon::OutlinedDocumentDuplicate)->color('gray')
                ->visible(fn (): bool => Kontenrahmenvorlage::moeglich() && (bool) auth()->user()?->can('create', Buchungskategorie::class))
                ->modalHeading('Musterkontenrahmen übernehmen')
                ->modalDescription('Legt die folgenden Buchungskategorien und Buchungskonten an. Danach lässt sich alles ändern, '
                    .'auf „nicht aktuell“ setzen oder löschen, solange noch nicht darauf gebucht wurde. '
                    .'Die Einordnung sollte ein Steuerberater prüfen.')
                ->modalContent(fn (): HtmlString => self::vorschau())
                ->modalSubmitActionLabel('Übernehmen')
                ->action(function (Action $action): void {
                    $anzahl = BuchungResource::sicher($action, fn (): int => Kontenrahmenvorlage::uebernehmen());
                    Notification::make()->success()->title("Musterkontenrahmen mit {$anzahl} Buchungskonten übernommen.")->send();
                }),
            CreateAction::make()->createAnother(false),
        ];
    }

    private static function vorschau(): HtmlString
    {
        $html = '<div class="text-sm" style="columns: 2; column-gap: 2rem;">';
        foreach (Kontenrahmenvorlage::vorschau() as $kategorie => $konten) {
            $html .= '<div style="break-inside: avoid; margin-bottom: .75rem;"><strong>'.e($kategorie).'</strong><br>'
                .implode('<br>', array_map('e', $konten)).'</div>';
        }

        return new HtmlString($html.'</div>');
    }
}

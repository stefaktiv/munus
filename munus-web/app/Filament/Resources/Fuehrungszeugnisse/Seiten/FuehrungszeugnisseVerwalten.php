<?php

namespace App\Filament\Resources\Fuehrungszeugnisse\Seiten;

use App\Filament\Resources\Fuehrungszeugnisse\FuehrungszeugnisResource;
use App\Filament\Resources\Fuehrungszeugnisse\Widgets\FehlendeFuehrungszeugnisse;
use App\Models\Fuehrungszeugnis;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ManageRecords;
use Filament\Schemas\Components\Tabs\Tab;
use Filament\Support\Icons\Heroicon;
use Illuminate\Database\Eloquent\Builder;

/** Liste der Führungszeugnisse, unterteilt nach Stand; oben die fehlenden für kommende Freizeiten. */
class FuehrungszeugnisseVerwalten extends ManageRecords
{
    protected static string $resource = FuehrungszeugnisResource::class;

    protected function getHeaderActions(): array
    {
        return [
            CreateAction::make()->label('Erfassen')->modalHeading('Führungszeugnis erfassen')->createAnother(false),
            Action::make('loeschen')->label('Fällige löschen')->icon(Heroicon::OutlinedTrash)->color('danger')
                ->visible(fn (): bool => (bool) auth()->user()?->can('deleteAny', Fuehrungszeugnis::class) && Fuehrungszeugnis::faellige()->isNotEmpty())
                ->requiresConfirmation()->modalHeading('Fällige Führungszeugnisse löschen')
                ->modalDescription(fn (): string => 'Bei '.Fuehrungszeugnis::faellige()->count().' Führungszeugnissen ist die Löschfrist erreicht '
                    .'(drei Monate nach Ende der Tätigkeit). Die Angaben werden endgültig gelöscht.')
                ->action(function (): void {
                    $anzahl = Fuehrungszeugnis::faellige()->each->delete()->count();
                    Notification::make()->success()->title("{$anzahl} Führungszeugnisse gelöscht")->send();
                }),
        ];
    }

    protected function getHeaderWidgets(): array
    {
        return [FehlendeFuehrungszeugnisse::class];
    }

    /** @return array<string, Tab> */
    public function getTabs(): array
    {
        $vor = fn (int $jahre): string => today()->subYears($jahre)->toDateString();

        return [
            'alle' => Tab::make('Alle'),
            'laeuft_ab' => Tab::make('Läuft ab')
                ->modifyQueryUsing(fn (Builder $query) => $query->where('ausgestellt_am', '<=', $vor(Fuehrungszeugnis::GUELTIG_WARNUNG))
                    ->where('ausgestellt_am', '>', $vor(Fuehrungszeugnis::GUELTIG_JAHRE))),
            'abgelaufen' => Tab::make('Abgelaufen')
                ->modifyQueryUsing(fn (Builder $query) => $query->where('ausgestellt_am', '<=', $vor(Fuehrungszeugnis::GUELTIG_JAHRE))),
            'verurteilung' => Tab::make('Verurteilung eingetragen')
                ->modifyQueryUsing(fn (Builder $query) => $query->whereKey(Fuehrungszeugnis::mitVerurteilung())),
            'loeschung' => Tab::make('Löschung fällig')
                ->modifyQueryUsing(fn (Builder $query) => $query->whereKey(Fuehrungszeugnis::faellige()->pluck('id'))),
        ];
    }
}

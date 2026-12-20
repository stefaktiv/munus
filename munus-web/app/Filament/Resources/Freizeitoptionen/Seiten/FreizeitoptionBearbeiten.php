<?php

namespace App\Filament\Resources\Freizeitoptionen\Seiten;

use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Freizeitoptionen\FreizeitoptionResource;
use App\Models\Freizeitoption;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;
use Filament\Support\Icons\Heroicon;
use Illuminate\Contracts\Support\Htmlable;

/**
 * @property Freizeitoption $record
 */
class FreizeitoptionBearbeiten extends EditRecord
{
    protected static string $resource = FreizeitoptionResource::class;

    public function getTitle(): string|Htmlable
    {
        return $this->record->titel;
    }

    public function getSubheading(): string|Htmlable|null
    {
        return 'Option bei '.$this->record->freizeit->bezeichnung();
    }

    private function freizeitUrl(): string
    {
        $freizeit = $this->record->freizeit;

        return FreizeitResource::getUrl(auth()->user()?->can('update', $freizeit) ? 'edit' : 'view', ['record' => $freizeit]);
    }

    /** @return array<string, string> */
    public function getBreadcrumbs(): array
    {
        return [
            FreizeitResource::getUrl('index') => 'Freizeiten',
            $this->freizeitUrl() => $this->record->freizeit->titel,
            'Option',
        ];
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('freizeit')->label('Zur Freizeit')->icon(Heroicon::OutlinedArrowUturnLeft)->color('gray')
                ->url(fn (): string => $this->freizeitUrl()),
            DeleteAction::make()->label('Option löschen')
                ->modalDescription(fn (): string => 'Die Option wird mit ihren Auswahlmöglichkeiten gelöscht'
                    .(($n = $this->record->ressourcen()->withCount('zuordnungen')->get()->sum('zuordnungen_count')) > 0
                        ? ", dazu {$n} Zuordnungen von Personen. Was nicht mehr angeboten wird, besser auf „nicht aktuell“ setzen." : '.'))
                ->successRedirectUrl(fn (): string => $this->freizeitUrl()),
        ];
    }

    protected function getSavedNotificationTitle(): ?string
    {
        return 'Gespeichert';
    }
}

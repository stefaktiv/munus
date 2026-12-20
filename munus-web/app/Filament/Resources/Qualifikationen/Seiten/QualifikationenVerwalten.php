<?php

namespace App\Filament\Resources\Qualifikationen\Seiten;

use App\Filament\Resources\Qualifikationen\QualifikationResource;
use App\Filament\Resources\Qualifikationen\Widgets\FehlendeKinderschutzschulungen;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ManageRecords;
use Filament\Schemas\Components\Tabs\Tab;
use Illuminate\Database\Eloquent\Builder;

/** Qualifikationen nach Gültigkeit; oben die fehlenden Kinderschutzschulungen. */
class QualifikationenVerwalten extends ManageRecords
{
    protected static string $resource = QualifikationResource::class;

    /** So viele Tage vor Ablauf gilt eine Qualifikation als „läuft ab“ */
    public const WARNUNG_TAGE = 90;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()->label('Eintragen')->modalHeading('Qualifikation eintragen')->createAnother(false)];
    }

    protected function getHeaderWidgets(): array
    {
        return [FehlendeKinderschutzschulungen::class];
    }

    /** @return array<string, Tab> */
    public function getTabs(): array
    {
        $heute = today()->toDateString();
        $aktuell = fn (Builder $query): Builder => $query->where(fn (Builder $w) => $w->whereNull('gueltig_von')->orWhere('gueltig_von', '<=', $heute))
            ->where(fn (Builder $w) => $w->whereNull('gueltig_bis')->orWhere('gueltig_bis', '>=', $heute));

        return [
            'aktuell' => Tab::make('Aktuell gültig')->modifyQueryUsing($aktuell),
            'laeuft_ab' => Tab::make('Läuft ab')->modifyQueryUsing(fn (Builder $query) => $query->whereBetween('gueltig_bis',
                [$heute, today()->addDays(self::WARNUNG_TAGE)->toDateString()])),
            'abgelaufen' => Tab::make('Abgelaufen')->modifyQueryUsing(fn (Builder $query) => $query->where('gueltig_bis', '<', $heute)),
            'alle' => Tab::make('Alle'),
        ];
    }
}

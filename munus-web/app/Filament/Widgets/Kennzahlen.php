<?php

namespace App\Filament\Widgets;

use App\Filament\Resources\Gemeinden\GemeindeResource;
use App\Filament\Resources\Jugendringe\JugendringResource;
use App\Filament\Resources\Organisationen\OrganisationResource;
use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Resources\Verbaende\VerbandResource;
use App\Models\Gemeinde;
use App\Models\Jugendring;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\Verband;
use Filament\Support\Icons\Heroicon;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

/** Anzahl der aktuellen Stammdaten auf der Übersicht; ein Klick öffnet die Liste. */
class Kennzahlen extends StatsOverviewWidget
{
    /** Wenige, schnelle Abfragen: gleich mit der Seite laden. */
    protected static bool $isLazy = false;

    protected static ?int $sort = 4;

    protected ?string $pollingInterval = null;

    protected ?string $heading = 'Schnellzugriff';

    protected int|array|null $columns = 5;

    protected function getStats(): array
    {
        return [
            Stat::make('Personen', Person::query()->nichtAnonymisiert()->count())
                ->icon(Heroicon::OutlinedUser)->url(PersonResource::getUrl()),
            Stat::make('Gemeinden', Gemeinde::query()->where('aktuell', true)->count())
                ->icon(Heroicon::OutlinedBuildingLibrary)->url(GemeindeResource::getUrl()),
            Stat::make('Verbände', Verband::query()->count())
                ->icon(Heroicon::OutlinedFlag)->url(VerbandResource::getUrl()),
            Stat::make('Jugendringe', Jugendring::query()->where('aktuell', true)->count())
                ->icon(Heroicon::OutlinedBuildingOffice2)->url(JugendringResource::getUrl()),
            Stat::make('Organisationen', Organisation::query()->where('aktuell', true)->count())
                ->icon(Heroicon::OutlinedBuildingOffice)->url(OrganisationResource::getUrl()),
        ];
    }
}

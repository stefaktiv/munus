<?php

namespace App\Filament\Widgets;

use App\Filament\Pages\Onlineanmeldungen;
use App\Models\Onlineanmeldung;
use Filament\Support\Icons\Heroicon;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

/**
 * Auf der Übersicht für Benutzer mit „anmeldungen.uebernehmen“, solange Anmeldungen im
 * Eingangskorb liegen. Neue Anmeldungen holt man auf der Seite „Onlineanmeldungen“ ab.
 */
class OffeneOnlineanmeldungen extends StatsOverviewWidget
{
    protected static bool $isLazy = false;

    protected static ?int $sort = 2;

    protected ?string $pollingInterval = null;

    protected int|array|null $columns = 1;

    public static function canView(): bool
    {
        return Onlineanmeldungen::canAccess() && Onlineanmeldung::query()->exists();
    }

    protected function getStats(): array
    {
        $anzahl = Onlineanmeldung::query()->count();

        return [
            Stat::make('Onlineanmeldungen zum Übernehmen', $anzahl)
                ->description($anzahl === 1 ? 'Eine abgeholte Anmeldung wartet auf die Übernahme.' : "$anzahl abgeholte Anmeldungen warten auf die Übernahme.")
                ->icon(Heroicon::OutlinedInboxArrowDown)->color('warning')->url(Onlineanmeldungen::getUrl()),
        ];
    }
}

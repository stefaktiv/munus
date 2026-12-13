<?php

namespace App\Filament\Widgets;

use App\Filament\Pages\OffeneVorgaenge as Seite;
use App\Freizeiten\OffeneVorgaenge as Vorgaenge;
use Filament\Support\Icons\Heroicon;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

/** Übersichten der Startseite (Munus 1: Hauptmenü): Zahl der offenen Vorgänge mit Verweis auf die Liste. */
class OffeneVorgaenge extends StatsOverviewWidget
{
    protected static bool $isLazy = false;

    protected static ?int $sort = 3;

    protected ?string $pollingInterval = null;

    protected ?string $heading = 'Offene Vorgänge';

    public static function canView(): bool
    {
        return Seite::canAccess();
    }

    protected function getStats(): array
    {
        $symbole = ['eltern' => Heroicon::OutlinedUserGroup, 'postversand' => Heroicon::OutlinedEnvelope,
            'zahlungen' => Heroicon::OutlinedBanknotes, 'rueckzahlungen' => Heroicon::OutlinedArrowUturnLeft,
            'stornokosten' => Heroicon::OutlinedReceiptRefund];
        $stats = [];
        foreach (Vorgaenge::anzahlen(auth()->user()) as $art => $anzahl) {
            $stats[] = Stat::make(Vorgaenge::ARTEN[$art][0], $anzahl)->icon($symbole[$art])
                ->color($anzahl > 0 ? 'warning' : 'gray')
                ->url(Seite::getUrl(['activeTab' => $art]));
        }

        return $stats;
    }
}

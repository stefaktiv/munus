<?php

namespace App\Filament\Widgets;

use App\Filament\Pages\OffeneVorgaenge as Seite;
use App\Filament\Pages\Onlineanmeldungen;
use App\Freizeiten\OffeneVorgaenge as Vorgaenge;
use App\Models\Onlineanmeldung;
use Filament\Support\Icons\Heroicon;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

/**
 * Übersichten der Startseite (Munus 1: Hauptmenü): Zahl der offenen Vorgänge mit Verweis auf die
 * Liste, vorneweg die abgeholten Onlineanmeldungen, solange welche auf die Übernahme warten.
 */
class OffeneVorgaenge extends StatsOverviewWidget
{
    protected static bool $isLazy = false;

    protected static ?int $sort = 1;

    protected ?string $pollingInterval = null;

    protected ?string $heading = 'Offene Vorgänge';

    public static function canView(): bool
    {
        return Seite::canAccess() || self::onlineanmeldungenOffen();
    }

    /** Abgeholte Onlineanmeldungen warten auf die Übernahme, und der Benutzer darf sie übernehmen. */
    public static function onlineanmeldungenOffen(): bool
    {
        return Onlineanmeldungen::canAccess() && Onlineanmeldung::query()->exists();
    }

    protected function getColumns(): int|array|null
    {
        return ['default' => 1, 'sm' => 2, 'lg' => 3, 'xl' => max(3, count($this->getCachedStats()))];
    }

    protected function getStats(): array
    {
        $symbole = ['eltern' => Heroicon::OutlinedUserGroup, 'postversand' => Heroicon::OutlinedEnvelope,
            'zahlungen' => Heroicon::OutlinedBanknotes, 'rueckzahlungen' => Heroicon::OutlinedArrowUturnLeft,
            'stornokosten' => Heroicon::OutlinedReceiptRefund];
        $stats = [];
        if (self::onlineanmeldungenOffen()) {
            $anzahl = Onlineanmeldung::query()->count();
            $stats[] = Stat::make('Onlineanmeldungen', $anzahl)->description('zum Übernehmen')
                ->icon(Heroicon::OutlinedInboxArrowDown)->color('warning')->url(Onlineanmeldungen::getUrl());
        }
        if (! Seite::canAccess()) {
            return $stats;
        }
        foreach (Vorgaenge::anzahlen(auth()->user()) as $art => $anzahl) {
            $stats[] = Stat::make(Vorgaenge::ARTEN[$art][0], $anzahl)->icon($symbole[$art])
                ->color($anzahl > 0 ? 'warning' : 'gray')
                ->url(Seite::getUrl(['activeTab' => $art]));
        }

        return $stats;
    }
}

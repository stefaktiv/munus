<?php

namespace App\Filament\Widgets;

use App\Kalender\Termine;
use Filament\Widgets\Widget;
use Illuminate\Support\Carbon;

/**
 * Termine der nächsten Tage auf der Übersicht: Kalendereinträge, Freizeiten und die Geburtstage
 * der Personen mit „Geburtstag im Kalender“, nach Datum geordnet.
 */
class Demnaechst extends Widget
{
    public const TAGE = 14;

    protected static bool $isLazy = false;

    protected static ?int $sort = 5;

    protected int|string|array $columnSpan = 'full';

    protected string $view = 'filament.widgets.demnaechst';

    /** @return list<array<string, mixed>> */
    public static function termine(?Carbon $ab = null): array
    {
        $von = ($ab ?? today())->copy();

        return Termine::liste(['von' => $von->toDateString(), 'bis' => $von->copy()->addDays(self::TAGE - 1)->toDateString(),
            'geburtstage' => true, 'freizeiten' => true]);
    }

    /** Datum für die Liste: „heute“, „morgen“ oder Wochentag mit Datum; laufende Termine ab heute. */
    public static function datum(array $termin): string
    {
        $beginn = $termin['beginn']->lessThan(today()) ? today()->toImmutable() : $termin['beginn'];
        $text = match (true) {
            $beginn->isToday() => 'heute',
            $beginn->isTomorrow() => 'morgen',
            default => $beginn->locale('de')->isoFormat('dd, DD.MM.'),
        };

        return $termin['ende']->greaterThan($beginn) ? $text.' – '.$termin['ende']->format('d.m.') : $text;
    }

    /** @return array<string, mixed> */
    protected function getViewData(): array
    {
        return ['termine' => self::termine(), 'tage' => self::TAGE];
    }
}

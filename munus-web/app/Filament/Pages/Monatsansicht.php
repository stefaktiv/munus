<?php

namespace App\Filament\Pages;

use App\Filament\Resources\Kalender\KalendereintragResource;
use App\Kalender\Serie;
use App\Kalender\Termine;
use App\Models\Kalendereintrag;
use BackedEnum;
use Carbon\CarbonImmutable;
use Filament\Actions\Action;
use Filament\Pages\Page;
use Filament\Support\Icons\Heroicon;
use Livewire\Attributes\Url;
use UnitEnum;

/**
 * Monatsansicht des Kalenders: Wochen von Montag bis Sonntag mit den Terminen, Geburtstagen und
 * auf Wunsch den Freizeiten. Ohne JavaScript-Paket, damit sie auch ohne Internetzugang läuft.
 */
class Monatsansicht extends Page
{
    protected static ?string $title = 'Kalender';

    protected static ?string $navigationLabel = 'Monatsansicht';

    protected static ?string $slug = 'monatsansicht';

    protected static string|UnitEnum|null $navigationGroup = 'Kalender';

    protected static ?int $navigationSort = 10;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCalendarDays;

    protected string $view = 'kalender.monatsansicht';

    /** Monat als JJJJ-MM */
    #[Url]
    public string $monat = '';

    #[Url]
    public bool $geburtstage = true;

    #[Url]
    public bool $freizeiten = true;

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->aktiv;
    }

    public function mount(): void
    {
        $this->monat = $this->erster()->format('Y-m');
    }

    public function erster(): CarbonImmutable
    {
        return preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $this->monat) === 1
            ? CarbonImmutable::createFromFormat('!Y-m', $this->monat)->startOfMonth()
            : CarbonImmutable::today()->startOfMonth();
    }

    public function getHeading(): string
    {
        return Serie::MONATE[$this->erster()->month].' '.$this->erster()->year;
    }

    public function blaettern(int $monate): void
    {
        $this->monat = $this->erster()->addMonths($monate)->format('Y-m');
    }

    public function heute(): void
    {
        $this->monat = CarbonImmutable::today()->format('Y-m');
    }

    /**
     * Wochen mit Tagen und den Terminen je Tag.
     *
     * @return list<list<array{tag: CarbonImmutable, im_monat: bool, heute: bool, termine: list<array<string, mixed>>}>>
     */
    public function wochen(): array
    {
        $erster = $this->erster();
        $von = $erster->startOfWeek(CarbonImmutable::MONDAY);
        $bis = $erster->endOfMonth()->endOfWeek(CarbonImmutable::SUNDAY)->startOfDay();
        $termine = Termine::liste(['von' => $von->toDateString(), 'bis' => $bis->toDateString(),
            'geburtstage' => $this->geburtstage, 'freizeiten' => $this->freizeiten]);

        $jeTag = [];
        foreach ($termine as $t) {
            $tag = $t['beginn']->max($von);
            $ende = $t['ende']->min($bis);
            for (; $tag->lessThanOrEqualTo($ende); $tag = $tag->addDay()) {
                $jeTag[$tag->toDateString()][] = $t;
            }
        }

        $wochen = [];
        for ($tag = $von; $tag->lessThanOrEqualTo($bis); $tag = $tag->addDay()) {
            $wochen[intdiv((int) $von->diffInDays($tag), 7)][] = [
                'tag' => $tag, 'im_monat' => $tag->month === $erster->month, 'heute' => $tag->isToday(),
                'termine' => $jeTag[$tag->toDateString()] ?? [],
            ];
        }

        return $wochen;
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('zurueck')->label('Vorheriger Monat')->icon(Heroicon::OutlinedChevronLeft)->iconButton()->color('gray')
                ->action(fn () => $this->blaettern(-1)),
            Action::make('heute')->label('Heute')->color('gray')->action(fn () => $this->heute()),
            Action::make('vor')->label('Nächster Monat')->icon(Heroicon::OutlinedChevronRight)->iconButton()->color('gray')
                ->action(fn () => $this->blaettern(1)),
            Action::make('liste')->label('Terminliste')->icon(Heroicon::OutlinedListBullet)->color('gray')
                ->url(fn (): string => Terminliste::getUrl(['von' => $this->erster()->toDateString(), 'bis' => $this->erster()->endOfMonth()->toDateString()])),
            Action::make('neu')->label('Neuer Termin')->icon(Heroicon::OutlinedPlus)
                ->visible(fn (): bool => (bool) auth()->user()?->can('create', Kalendereintrag::class))
                ->url(fn (): string => KalendereintragResource::getUrl('create')),
        ];
    }
}

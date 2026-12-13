<?php

namespace App\Filament\Resources\Freizeiten\Widgets;

use App\Models\Freizeit;
use Filament\Support\Icons\Heroicon;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;
use Illuminate\Database\Eloquent\Model;
use Livewire\Attributes\On;

/** Belegung einer Freizeit oben auf der Seite; aktualisiert sich nach Änderungen im Reiter „Teilnehmer“. */
class Belegung extends StatsOverviewWidget
{
    protected static bool $isLazy = false;

    protected ?string $pollingInterval = null;

    protected int|array|null $columns = 4;

    public ?Model $record = null;

    #[On('belegung-aktualisieren')]
    public function aktualisieren(): void {}

    protected function getStats(): array
    {
        if (! $this->record instanceof Freizeit) {
            return [];
        }
        $freizeit = $this->record;
        $b = $freizeit->belegung();

        $hinweise = array_filter([
            $freizeit->geschlecht_egal ? null : $this->nachGeschlecht($freizeit, $b),
            $freizeit->teilnehmer_min && $b['teilnehmer'] < $freizeit->teilnehmer_min ? 'mindestens '.$freizeit->teilnehmer_min : null,
        ]);
        $teilnehmer = Stat::make('Teilnehmer', $b['teilnehmer'].($freizeit->teilnehmer_max ? ' von '.$freizeit->teilnehmer_max : ''))
            ->icon(Heroicon::OutlinedUsers)->description(implode(' · ', $hinweise) ?: null);

        return [
            $teilnehmer,
            Stat::make('Frei', $b['frei'] ?? 'unbegrenzt')->icon(Heroicon::OutlinedTicket)
                ->color($b['frei'] === 0 ? 'danger' : 'success'),
            Stat::make('Warteliste', $b['warteliste'])->icon(Heroicon::OutlinedQueueList)
                ->color($b['warteliste'] > 0 ? 'warning' : null),
            Stat::make('Mitarbeiter', $b['mitarbeiter'])->icon(Heroicon::OutlinedUserGroup),
        ];
    }

    /** z. B. „männlich 12 von 20 · weiblich 15 von 20“ */
    private function nachGeschlecht(Freizeit $freizeit, array $b): string
    {
        $teil = fn (string $name, int $anzahl, ?int $max): string => $name.' '.$anzahl.($max ? ' von '.$max : '');

        return $teil('männlich', $b['maennlich'], $freizeit->teilnehmer_max_maennlich).' · '
            .$teil('weiblich', $b['weiblich'], $freizeit->teilnehmer_max_weiblich);
    }
}

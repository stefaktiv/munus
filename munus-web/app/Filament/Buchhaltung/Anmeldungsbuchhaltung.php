<?php

namespace App\Filament\Buchhaltung;

use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Resources\Buchungen\BuchungResource;
use App\Models\Anmeldung;
use App\Models\Buchung;
use Filament\Actions\Action;
use Filament\Actions\Concerns\InteractsWithActions;
use Filament\Actions\Contracts\HasActions;
use Filament\Schemas\Concerns\InteractsWithSchemas;
use Filament\Schemas\Contracts\HasSchemas;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Table;
use Illuminate\Contracts\View\View;
use Illuminate\Database\Eloquent\Builder;
use Livewire\Attributes\On;
use Livewire\Component;

/**
 * Buchhaltung einer Anmeldung (Munus 1: Reiter „Buchhaltung“ im Anmeldemenü): Stand des
 * Teilnehmerkontos und die Buchungen der Anmeldung; neue Buchungen auf die Anmeldung, Bearbeiten,
 * Stornieren und Löschen wie in der Buchungsliste. Freizeit, Anmeldung und Person stehen fest;
 * die Buchungsarten richten sich nach Vorzeichen, Rolle und Storno.
 *
 * Lädt neu, wenn sich die Anmeldung ändert (Statuswechsel, Optionen mit Betrag), und meldet
 * eigene Buchungen an die Seite, damit der offene Betrag im Überblick stimmt.
 */
class Anmeldungsbuchhaltung extends Component implements HasActions, HasSchemas, HasTable
{
    use InteractsWithActions;
    use InteractsWithSchemas;
    use InteractsWithTable;

    public int $anmeldungId;

    public function anmeldung(): Anmeldung
    {
        return Anmeldung::query()->with(['freizeit', 'person'])->findOrFail($this->anmeldungId);
    }

    /** @return array<string, float|null> */
    public function stand(): array
    {
        return Teilnehmerkonto::stand($this->anmeldung());
    }

    /** Nach Statuswechsel oder geänderter Auswahl: Buchungen und Stand neu laden. */
    #[On('anmeldung-geaendert')]
    public function neuLaden(): void
    {
        $this->resetTable();
    }

    public function table(Table $table): Table
    {
        $formular = fn (): array => BuchungResource::felder(anmeldungFest: $this->anmeldung());

        return $table
            ->query(fn (): Builder => Buchung::query()->withTrashed()->where('anmeldung_id', $this->anmeldungId)
                ->with(['buchungsart', 'buchungsschlagwort', 'storno']))
            ->columns(BuchungResource::spalten(false, false))
            ->defaultSort('datum')
            ->filters(BuchungResource::filter(false))
            ->headerActions([
                BuchungResource::anlegenAktion(fn (array $data): Buchung => Buchung::query()->create([...$data, 'anmeldung_id' => $this->anmeldungId]))
                    ->schema($formular)
                    ->authorize(fn (): bool => (bool) auth()->user()?->can('create', Buchung::class))
                    ->after(fn () => $this->dispatch('teilnehmerkonto-geaendert')),
            ])
            ->recordActions(array_map(fn (Action $aktion): Action => $aktion->after(fn () => $this->dispatch('teilnehmerkonto-geaendert')),
                BuchungResource::zeilenaktionen($formular)))
            ->paginated(false)
            ->emptyStateHeading('Noch keine Buchungen');
    }

    public function render(): View
    {
        return view('filament.buchhaltung.anmeldungsbuchhaltung');
    }
}

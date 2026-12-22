<?php

namespace App\Filament\Pages;

use App\Briefe\Schreiben;
use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Aktionen\Ueberweisungsaktion;
use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Stammdaten\Sprung;
use App\Filament\Versand\Bestaetigungsaktion;
use App\Freizeiten\OffeneVorgaenge as Vorgaenge;
use App\Models\Anmeldung;
use App\Models\Buchung;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\BulkAction;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\EmbeddedTable;
use Filament\Schemas\Components\Tabs;
use Filament\Schemas\Components\Tabs\Tab;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;
use Livewire\Attributes\Url;
use UnitEnum;

/**
 * Offene Vorgänge zu Anmeldungen (Munus 1: Übersichten im Hauptmenü): fehlende
 * Elternbestätigungen, Bestätigungen für den Postversand, offene Zahlungen, Rückzahlungen und
 * Stornokosten. Aus der Liste heraus lassen sich Schreiben verschicken und Vermerke setzen.
 */
class OffeneVorgaenge extends Page implements HasTable
{
    use InteractsWithTable;

    protected static ?string $title = 'Offene Vorgänge';

    protected static ?string $slug = 'offene-vorgaenge';

    protected static string|UnitEnum|null $navigationGroup = 'Freizeiten';

    protected static ?int $navigationSort = 25;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedClipboardDocumentCheck;

    #[Url]
    public ?string $activeTab = null;

    public static function canAccess(): bool
    {
        return Vorgaenge::erlaubteArten(auth()->user()) !== [];
    }

    public function mount(): void
    {
        $arten = Vorgaenge::erlaubteArten(auth()->user());
        if (! in_array($this->activeTab, $arten, true)) {
            $this->activeTab = $arten[0] ?? null;
        }
    }

    public function updatedActiveTab(): void
    {
        abort_unless(Vorgaenge::erlaubt((string) $this->activeTab, auth()->user()), 403);
        $this->resetTable();
    }

    private function art(): string
    {
        return Vorgaenge::erlaubt((string) $this->activeTab, auth()->user()) ? (string) $this->activeTab : 'eltern';
    }

    public function content(Schema $schema): Schema
    {
        $anzahlen = Vorgaenge::anzahlen(auth()->user());
        $reiter = [];
        foreach ($anzahlen as $art => $anzahl) {
            $reiter[$art] = Tab::make(Vorgaenge::ARTEN[$art][0])->badge($anzahl ?: null)->badgeColor('warning');
        }

        return $schema->components([
            Tabs::make('Vorgänge')->key('vorgaenge')->livewireProperty('activeTab')->tabPanels(false)->contained(false)->tabs($reiter),
            Text::make(fn (): string => Vorgaenge::ARTEN[$this->art()][1]),
            EmbeddedTable::make(),
        ]);
    }

    public function table(Table $table): Table
    {
        $art = $this->art();
        $buchhaltung = in_array($art, ['zahlungen', 'rueckzahlungen', 'stornokosten'], true);
        $tage = fn (?\DateTimeInterface $datum): ?int => $datum ? (int) now()->startOfDay()->diffInDays($datum, true) : null;

        return $table
            ->query(fn (): Builder => Vorgaenge::abfrage($art)->with(['person', 'freizeit'])
                ->when($buchhaltung, fn (Builder $q) => $q->selectRaw(Teilnehmerkonto::offenSql().' as offen_betrag')))
            ->defaultSort(fn (Builder $query): Builder => $query->orderBy('freizeiten.beginn')->orderBy('personen.nachname')->orderBy('personen.vorname'))
            ->columns([
                TextColumn::make('person.nachname')->label('Nachname')->searchable(['personen.nachname']),
                TextColumn::make('person.vorname')->label('Vorname')->searchable(['personen.vorname']),
                TextColumn::make('alter')->label('Alter')->visible($art === 'eltern')
                    ->state(fn (Anmeldung $a): ?int => $a->freizeit->alterBeiBeginn($a->person)),
                TextColumn::make('freizeit.titel')->label('Freizeit')->searchable(['freizeiten.titel'])
                    ->description(fn (Anmeldung $a): ?string => $a->freizeit->ort),
                TextColumn::make('freizeit.beginn')->label('Beginn')->date('d.m.Y'),
                TextColumn::make('betrag')->label($art === 'rueckzahlungen' ? 'Guthaben' : 'Offen')->alignEnd()->visible($buchhaltung)
                    ->state(fn (Anmeldung $a): string => Buchung::euro(abs((float) $a->offen_betrag))),
                TextColumn::make('tage')->label(match ($art) {
                    'eltern', 'rueckzahlungen' => 'Tage seit Anmeldung',
                    'stornokosten' => 'Tage seit Stornierung',
                    default => 'Tage seit Bestätigung',
                })->alignEnd()
                    ->state(fn (Anmeldung $a): ?int => $tage(match ($art) {
                        'eltern', 'rueckzahlungen' => $a->angemeldet_am,
                        'stornokosten' => $a->stornierung_bestaetigt_am ?? $a->stornierung_am,
                        default => $a->teilnahmebestaetigung_am,
                    })),
                TextColumn::make('elternbestaetigung_angefordert_am')->label('Angefordert am')->date('d.m.Y')->visible($art === 'eltern'),
                TextColumn::make('mahnstufe')->label('Mahnstufe')->alignEnd()->visible(in_array($art, ['zahlungen', 'stornokosten'], true))
                    ->formatStateUsing(fn (int $state): string => $state > 0 ? (string) $state : '–'),
                TextColumn::make('angemahnt_am')->label('Angemahnt am')->date('d.m.Y')->visible(in_array($art, ['zahlungen', 'stornokosten'], true)),
            ])
            ->filters([
                Filter::make('kuenftig')->label('Nur künftige Freizeiten')->toggle()->default()
                    ->visible(in_array($art, ['zahlungen', 'rueckzahlungen', 'stornokosten'], true))
                    ->query(fn (Builder $q): Builder => $q->where('freizeiten.beginn', '>=', today())),
                SelectFilter::make('mahnstufe')->label('Mahnstufe')->options([0 => 'nicht angemahnt', 1 => '1. Mahnstufe', 2 => '2. Mahnstufe'])
                    ->visible($art === 'zahlungen')
                    ->query(fn (Builder $q, array $data): Builder => blank($data['value'] ?? null) ? $q : $q->where('anmeldungen.mahnstufe', (int) $data['value'])),
                Filter::make('aelter')->label('Angemeldet vor mehr als 14 Tagen')->toggle()->visible($art === 'eltern')
                    ->query(fn (Builder $q): Builder => $q->where('anmeldungen.angemeldet_am', '<', today()->subDays(14))),
            ])
            ->recordActions([
                Sprung::zurPerson(),
                Action::make('oeffnen')->label('Freizeit')->icon(Heroicon::OutlinedArrowTopRightOnSquare)->color('gray')
                    ->url(fn (Anmeldung $a): string => FreizeitResource::getUrl('edit', ['record' => $a->freizeit_id])),
            ])
            ->toolbarActions(array_values(array_filter([
                Bestaetigungsaktion::sammel(match ($art) {
                    'eltern' => Schreiben::ELTERN_MAHNEN,
                    'postversand' => Schreiben::ANMELDUNG,
                    'zahlungen' => Schreiben::ERINNERUNG,
                    'rueckzahlungen' => Schreiben::ZAHLUNGEN,
                    'stornokosten' => Schreiben::STORNIERUNG,
                }, $art === 'postversand' ? 'pdf' : 'mail'),
                $art === 'rueckzahlungen' ? Ueberweisungsaktion::rueckzahlungen() : null,
                $art === 'eltern' ? BulkAction::make('elternbestaetigungLiegtVor')->label('Elternbestätigung liegt vor')
                    ->icon(Heroicon::OutlinedCheckCircle)->requiresConfirmation()
                    ->visible(fn (): bool => Bestaetigungsaktion::darf())
                    ->action(function (Collection $records): void {
                        $records->each(fn (Anmeldung $a) => $a->update(['elternbestaetigung' => true]));
                        Notification::make()->success()->title('Bei '.$records->count().' Anmeldungen vermerkt')->send();
                    })->deselectRecordsAfterCompletion() : null,
                $art === 'postversand' ? BulkAction::make('perPost')->label('Per Post verschickt')
                    ->icon(Heroicon::OutlinedEnvelope)->requiresConfirmation()
                    ->modalDescription('Vermerkt an den Anmeldungen, dass die Teilnahmebestätigung per Post verschickt wurde.')
                    ->visible(fn (): bool => Bestaetigungsaktion::darf())
                    ->action(function (Collection $records): void {
                        $records->each(fn (Anmeldung $a) => $a->update(['teilnahmebestaetigung_per_post' => true]));
                        Notification::make()->success()->title('Bei '.$records->count().' Anmeldungen vermerkt')->send();
                    })->deselectRecordsAfterCompletion() : null,
            ])))
            ->emptyStateHeading('Nichts offen');
    }
}

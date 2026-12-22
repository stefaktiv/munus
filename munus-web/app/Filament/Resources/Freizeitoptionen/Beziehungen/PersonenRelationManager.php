<?php

namespace App\Filament\Resources\Freizeitoptionen\Beziehungen;

use App\Filament\Anmeldungen\Anmeldungsaktionen;
use App\Filament\Resources\Anmeldungen\AnmeldungResource;
use App\Filament\Stammdaten\Sprung;
use App\Listen\Ausgabe;
use App\Listen\OptionPersonenliste;
use App\Models\Anmeldung;
use App\Models\Freizeitoption;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Ressource;
use Filament\Actions\Action;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Toggle;
use Filament\Forms\Components\ToggleButtons;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Livewire\Attributes\On;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Personen einer Option (Munus 1: Reiter „Personen“ im Menü der Freizeitoption und der
 * Auswahlmöglichkeit, „buchen / abbuchen“): alle gültigen Anmeldungen der Freizeit mit ihrer
 * Wahl. „Ändern“ teilt wie auf der Seite der Anmeldung zu, mit Platzprüfung und Buchung des
 * Betrags im Teilnehmerkonto.
 */
class PersonenRelationManager extends RelationManager
{
    protected static string $relationship = 'anmeldungen';

    protected static ?string $title = 'Personen';

    protected static ?string $modelLabel = 'Person';

    protected static ?string $pluralModelLabel = 'Personen';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return (bool) auth()->user()?->can('viewAny', Anmeldung::class);
    }

    public function isReadOnly(): bool
    {
        return false;
    }

    #[On('anmeldung-geaendert')]
    public function neuLaden(): void
    {
        $this->resetTable();
    }

    private function option(): Freizeitoption
    {
        /** @var Freizeitoption $option */
        $option = $this->getOwnerRecord();

        return $option->loadMissing('ressourcen');
    }

    /** Ids der Auswahlmöglichkeiten dieser Option. @return list<int> */
    private function auswahlIds(): array
    {
        return $this->option()->ressourcen->pluck('id')->map(fn ($id): int => (int) $id)->all();
    }

    public function table(Table $table): Table
    {
        $option = $this->option();

        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->gueltig()->with(['person', 'zuordnungen']))
            ->defaultSort(fn (Builder $query) => $query
                ->orderBy(Person::query()->select('nachname')->whereColumn('personen.id', 'anmeldungen.person_id')->limit(1))
                ->orderBy(Person::query()->select('vorname')->whereColumn('personen.id', 'anmeldungen.person_id')->limit(1)))
            ->recordUrl(fn (Anmeldung $record): string => AnmeldungResource::getUrl('bearbeiten', ['record' => $record]))
            ->columns([
                TextColumn::make('person.nachname')->label('Name')->weight('medium')
                    ->formatStateUsing(fn (Anmeldung $record): string => $record->person?->name() ?? '–')
                    ->searchable(['nachname', 'vorname']),
                TextColumn::make('status')->label('Als')
                    ->formatStateUsing(fn ($state): string => Katalogwert::klartext(Anmeldung::KATALOG_STATUS, (int) $state) ?? (string) $state),
                TextColumn::make('alter')->label('Alter')->alignCenter()
                    ->state(fn (Anmeldung $record): ?int => $record->person ? $record->freizeit?->alterBeiBeginn($record->person) : null),
                TextColumn::make('stand')->label('Stand')->badge()
                    ->state(fn (Anmeldung $record): string => Anmeldung::STAENDE[$record->stand()][0])
                    ->color(fn (Anmeldung $record): string => Anmeldung::STAENDE[$record->stand()][1]),
                TextColumn::make('wahl')->label('Auswahl')->badge()->placeholder('Keine Auswahl')
                    ->state(fn (Anmeldung $record): ?string => $option->auswahlVon($record)?->titel),
            ])
            ->filters([
                SelectFilter::make('wahl')->label('Auswahl')
                    ->options(fn (): array => ['keine' => 'Keine Auswahl'] + $this->option()->ressourcen->pluck('titel', 'id')->all())
                    ->query(function (Builder $query, array $data): void {
                        $wert = $data['value'] ?? null;
                        if (blank($wert)) {
                            return;
                        }
                        $mit = fn (array $ids) => fn (Builder $q) => $q->whereIn('ressource_id', $ids)->where('inaktuell', false);
                        $wert === 'keine'
                            ? $query->whereDoesntHave('zuordnungen', $mit($this->auswahlIds()))
                            : $query->whereHas('zuordnungen', $mit([(int) $wert]));
                    }),
                SelectFilter::make('kreis')->label('Personen')
                    ->options(['teilnehmer' => 'Teilnehmer und Begleitpersonen', 'mitarbeiter' => 'Mitarbeiter'])
                    ->query(fn (Builder $query, array $data) => match ($data['value'] ?? null) {
                        'teilnehmer' => $query->teilnehmer(),
                        'mitarbeiter' => $query->mitarbeiter(),
                        default => $query,
                    }),
                SelectFilter::make('stand')->label('Stand')
                    ->options(['angemeldet' => 'Angemeldet', 'warteliste' => 'Warteliste'])
                    ->query(fn (Builder $query, array $data) => filled($data['value'] ?? null) ? $query->mitStand($data['value']) : $query),
            ])
            ->headerActions([self::listenaktion()])
            ->recordActions([Sprung::zurPerson(), Anmeldungsaktionen::option($option)])
            ->emptyStateHeading('Keine Anmeldungen')
            ->emptyStateDescription('Die Freizeit hat noch keine gültigen Anmeldungen.')
            ->paginated([25, 50, 100, 'all'])->defaultPaginationPageOption(50);
    }

    /**
     * Munus 1: Personenliste, Teilnehmer- und Mitarbeiterliste der Option bzw. (mit $jeAuswahl,
     * als Zeilenaktion der Auswahlmöglichkeiten) einer Auswahlmöglichkeit.
     */
    public static function listenaktion(bool $jeAuswahl = false): Action
    {
        return Action::make($jeAuswahl ? 'auswahlliste' : 'liste')->label('Liste')->icon(Heroicon::OutlinedDocumentArrowDown)->color('gray')
            ->modalHeading(fn (?Model $record): string => $jeAuswahl && $record instanceof Ressource
                ? 'Liste der Personen mit „'.$record->titel.'“' : 'Liste der Personen zur Option')
            ->modalSubmitActionLabel('Erstellen')->modalWidth('lg')
            ->schema([
                Select::make('kreis')->label('Personen')->required()->native(false)->default('alle')->options(OptionPersonenliste::KREISE),
                Toggle::make('ohne_wahl')->label('Auch Personen ohne Auswahl')->default(true)->visible(! $jeAuswahl),
                ToggleButtons::make('format')->label('Ausgabe')->required()->inline()->default('pdf')->options(Ausgabe::FORMATE)
                    ->icons(['pdf' => Heroicon::OutlinedDocumentText, 'xlsx' => Heroicon::OutlinedTableCells,
                        'rohdaten' => Heroicon::OutlinedCircleStack, 'docx' => Heroicon::OutlinedDocument]),
            ])
            ->action(function (array $data, RelationManager $livewire, ?Model $record = null) use ($jeAuswahl): StreamedResponse {
                /** @var Freizeitoption $option */
                $option = $livewire->getOwnerRecord();
                $wahl = $jeAuswahl && $record instanceof Ressource ? $record : null;
                abort_if($jeAuswahl && ($wahl === null || (int) $wahl->freizeitoption_id !== (int) $option->id), 404);
                $liste = new OptionPersonenliste($option, (string) $data['kreis'], $wahl, (bool) ($data['ohne_wahl'] ?? true));
                [$inhalt, $dateiname, $mime] = Ausgabe::erzeugen($liste, (string) $data['format']);

                return response()->streamDownload(fn () => print ($inhalt), $dateiname, ['Content-Type' => $mime]);
            });
    }
}

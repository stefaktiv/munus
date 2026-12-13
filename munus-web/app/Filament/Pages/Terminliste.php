<?php

namespace App\Filament\Pages;

use App\Filament\Resources\Kalender\KalendereintragResource;
use App\Filament\Stammdaten\Bausteine;
use App\Kalender\Export;
use App\Kalender\Termine;
use App\Models\Kalendereintrag;
use App\Models\Person;
use BackedEnum;
use Carbon\CarbonImmutable;
use Filament\Actions\Action;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\EmbeddedTable;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Table;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpFoundation\StreamedResponse;
use UnitEnum;

/**
 * Terminliste (Munus 1: Kalendereinträge mit Zeitraum): Serien aufgelöst in einzelne Termine,
 * dazu die Geburtstage und auf Wunsch die Freizeiten. Ein Termin einer Serie lässt sich einzeln
 * ändern (wird herausgelöst) oder absagen. Sehen dürfen alle angemeldeten Benutzer.
 */
class Terminliste extends Page implements HasTable
{
    use InteractsWithTable;

    protected static ?string $title = 'Termine';

    protected static ?string $slug = 'termine';

    protected static string|UnitEnum|null $navigationGroup = 'Kalender';

    protected static ?int $navigationSort = 20;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedListBullet;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->aktiv;
    }

    public function mount(): void
    {
        $heute = CarbonImmutable::today();
        $this->form->fill([
            'von' => request()->query('von', $heute->toDateString()), 'bis' => request()->query('bis', $heute->addMonths(3)->toDateString()),
            'person_id' => request()->integer('person') ?: null, 'geburtstage' => true, 'freizeiten' => true,
        ]);
    }

    public function form(Schema $schema): Schema
    {
        $neu = fn () => $this->resetTable();

        return $schema->statePath('data')->components([
            Section::make()->columns(4)->components([
                DatePicker::make('von')->label('Zeitraum von')->live()->afterStateUpdated($neu),
                DatePicker::make('bis')->label('bis')->live()->afterStateUpdated($neu),
                TextInput::make('suche')->label('Suchbegriff')->helperText('In Titel, Ort und Beschreibung')
                    ->live(debounce: 600)->afterStateUpdated($neu),
                Bausteine::katalogfeld('typ', 'Typ', Kalendereintrag::KATALOG_TYP)->live()->afterStateUpdated($neu),
                Select::make('person_id')->label('Person')->searchable()->live()->afterStateUpdated($neu)->columnSpan(2)
                    ->getSearchResultsUsing(fn (string $search): array => Person::query()
                        ->where(fn ($q) => $q->where('nachname', 'like', $search.'%')->orWhere('vorname', 'like', $search.'%'))
                        ->orderBy('nachname')->orderBy('vorname')->limit(50)->get()
                        ->mapWithKeys(fn (Person $p): array => [$p->id => $p->auswahltext()])->all())
                    ->getOptionLabelUsing(fn ($value): ?string => Person::query()->find($value)?->auswahltext()),
                Toggle::make('geburtstage')->label('Geburtstage')->live()->afterStateUpdated($neu)->inline(false),
                Toggle::make('freizeiten')->label('Freizeiten')->live()->afterStateUpdated($neu)->inline(false),
            ]),
        ]);
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([EmbeddedSchema::make('form'), EmbeddedTable::make()]);
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('monat')->label('Monatsansicht')->icon(Heroicon::OutlinedCalendarDays)->color('gray')
                ->url(fn (): string => Monatsansicht::getUrl(['monat' => CarbonImmutable::parse($this->data['von'] ?? 'today')->format('Y-m')])),
            Action::make('ics')->label('Als ICS-Datei')->icon(Heroicon::OutlinedArrowDownTray)->color('gray')
                ->tooltip('Die Einträge der Liste für Outlook, Google oder das Handy (ohne Geburtstage und Freizeiten)')
                ->action(fn (): ?StreamedResponse => $this->ics()),
            Action::make('neu')->label('Neuer Termin')->icon(Heroicon::OutlinedPlus)
                ->visible(fn (): bool => (bool) auth()->user()?->can('create', Kalendereintrag::class))
                ->url(fn (): string => KalendereintragResource::getUrl('create')),
        ];
    }

    /** Die Kalendereinträge der Liste als ICS-Datei */
    public function ics(): ?StreamedResponse
    {
        $ids = collect($this->termine())->pluck('kalendereintrag_id')->filter()->unique();
        if ($ids->isEmpty()) {
            Notification::make()->warning()->title('In der Liste stehen keine Kalendereinträge.')->send();

            return null;
        }
        $inhalt = Export::ics(Kalendereintrag::query()->with('ausnahmen')->whereIn('id', $ids)->orderBy('beginn_datum')->get());

        return response()->streamDownload(fn () => print ($inhalt), 'termine.ics', ['Content-Type' => 'text/calendar; charset=UTF-8']);
    }

    /** @return list<array<string, mixed>> */
    public function termine(): array
    {
        try {
            return Termine::liste($this->data ?? []);
        } catch (ValidationException $e) {
            Notification::make()->warning()->title(collect($e->errors())->flatten()->first())->send();

            return [];
        }
    }

    public function table(Table $table): Table
    {
        $serie = fn (array $record): bool => $record['art'] === 'serie' && (bool) auth()->user()?->darf('daten.aendern');

        return $table
            ->records(fn (): array => collect($this->termine())->keyBy('key')->all())
            ->columns([
                TextColumn::make('beginn')->label('Datum')
                    ->formatStateUsing(fn (array $record): string => $record['beginn']->locale('de')->isoFormat('dd DD.MM.YYYY')
                        .($record['ende']->isSameDay($record['beginn']) ? '' : ' – '.$record['ende']->format('d.m.Y')))
                    ->description(fn (array $record): string => trim($record['zeit'].($record['unscharf'] ? ' (unscharf)' : ''))),
                TextColumn::make('titel')->label('Titel')->weight('medium')->wrap()
                    ->url(fn (array $record): ?string => $record['url'])
                    ->description(fn (array $record): ?string => $record['ort']),
                TextColumn::make('typ')->label('Typ')->badge()->color(fn (array $record): string => match ($record['art']) {
                    'geburtstag' => 'success', 'freizeit' => 'info', default => 'gray',
                }),
                TextColumn::make('personen')->label('Personen')->wrap(),
                TextColumn::make('serie')->label('Serie')->wrap()->color('gray')->size('sm'),
            ])
            ->recordActions([
                Action::make('herausloesen')->label('Nur diesen Termin ändern')->icon(Heroicon::OutlinedScissors)->iconButton()
                    ->visible($serie)->requiresConfirmation()
                    ->modalDescription('Der Termin wird als Einzeltermin aus der Serie herausgelöst und lässt sich dann ändern. Die übrigen Termine bleiben, wie sie sind.')
                    ->action(function (array $record): void {
                        $neu = Termine::herausloesen(Kalendereintrag::query()->findOrFail($record['kalendereintrag_id']), $record['beginn']);
                        $this->redirect(KalendereintragResource::getUrl('edit', ['record' => $neu]));
                    }),
                Action::make('absagen')->label('Nur diesen Termin absagen')->icon(Heroicon::OutlinedXMark)->iconButton()->color('danger')
                    ->visible($serie)->requiresConfirmation()
                    ->modalDescription(fn (array $record): string => 'Der Termin am '.$record['beginn']->format('d.m.Y').' fällt aus. Die übrigen Termine der Serie bleiben.')
                    ->action(function (array $record): void {
                        Termine::absagen(Kalendereintrag::query()->findOrFail($record['kalendereintrag_id']), $record['beginn']);
                        Notification::make()->success()->title('Termin abgesagt')->send();
                        $this->resetTable();
                    }),
            ])
            ->emptyStateHeading('Keine Termine')
            ->emptyStateDescription('Im gewählten Zeitraum gibt es keine passenden Termine.')
            ->paginated(false);
    }
}

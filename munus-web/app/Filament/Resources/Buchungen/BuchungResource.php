<?php

namespace App\Filament\Resources\Buchungen;

use App\Filament\Aktionen\Vorlagenaktionen;
use App\Filament\Resources\Buchungen\Seiten\BuchungenVerwalten;
use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungskonto;
use App\Models\Buchungsschlagwort;
use App\Models\Freizeit;
use App\Models\Gemeinde;
use App\Models\Jugendring;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\Verband;
use BackedEnum;
use Closure;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Radio;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Schemas\Schema;
use Filament\Support\Enums\Alignment;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\Summarizers\Sum;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Filters\TrashedFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
use UnitEnum;

/**
 * Buchungen (Munus 1: Buchungen). Formular, Spalten und Aktionen nutzen auch die Reiter
 * „Buchungen“ bei Freizeit und Person.
 */
class BuchungResource extends Resource
{
    protected static ?string $model = Buchung::class;

    protected static ?string $modelLabel = 'Buchung';

    protected static ?string $pluralModelLabel = 'Buchungen';

    protected static ?string $slug = 'buchungen';

    protected static string|UnitEnum|null $navigationGroup = 'Buchhaltung';

    protected static ?int $navigationSort = 10;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBanknotes;

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->withTrashed()
            ->with(['buchungsart', 'buchungskonto.kategorie', 'freizeit', 'person', 'buchungsschlagwort', 'storno']);
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->components(self::felder());
    }

    /**
     * Felder des Formulars. Bei einer Freizeit steht die Freizeit fest; bei einer Person die
     * Person. Ist die Buchung gesperrt, lässt sich nur der Zusatztext ändern. Welche
     * Buchungsarten wählbar sind, richtet sich nach dem Zweck (Buchungsart::passtZu): Planwerte
     * der Kalkulation ($planung), beim Verbuchen eines Umsatzes ($umsatz) ohne Planwerte und
     * Forderungen.
     *
     * @return list<Section>
     */
    public static function felder(?Freizeit $freizeit = null, ?Person $person = null, bool $planung = false, bool $umsatz = false): array
    {
        $personFest = $person !== null;
        $gesperrt = fn (?Buchung $record): bool => (bool) $record?->istGesperrt();
        $art = fn (Get $get): ?Buchungsart => filled($get('buchungsart_id')) ? Buchungsart::query()->find($get('buchungsart_id')) : null;
        $freizeitId = fn (Get $get): ?int => $freizeit?->id ?? (filled($get('freizeit_id')) ? (int) $get('freizeit_id') : null);
        $zuFreizeit = fn (Get $get): bool => $freizeit !== null || $get('zuordnung') === 'freizeit';
        $zweck = fn (bool $beiFreizeit): string => match (true) {
            $planung => 'planung',
            $beiFreizeit => 'freizeit',
            $person !== null => 'person',
            default => 'konto',
        };

        return [
            Section::make('Buchung')->columns(2)->columnSpanFull()
                ->description(fn (?Buchung $record): ?string => ($grund = $record?->sperrgrund())
                    ? "Nur der Zusatztext lässt sich ändern, weil {$grund}. Korrekturen gehen über „Stornieren“." : null)
                ->schema([
                    Select::make('buchungsart_id')->label('Buchungsart')->required()->live()->searchable()
                        ->options(fn (Get $get, ?Buchung $record): array => Buchungsart::auswahl($zweck($zuFreizeit($get)), $umsatz, $record?->buchungsart_id))
                        ->in(fn (Get $get, ?Buchung $record): array => Buchungsart::erlaubt($zweck($zuFreizeit($get)), $umsatz, $record?->buchungsart_id))
                        ->validationMessages(['in' => 'Diese Buchungsart ist hier nicht vorgesehen.'])
                        ->afterStateUpdated(fn (Set $set) => $set('anmeldung_id', null))
                        ->disabled($gesperrt),
                    DatePicker::make('datum')->label('Datum')->required()->default(fn (): string => today()->toDateString())
                        ->disabled($gesperrt),
                    TextInput::make('betrag')->label('Betrag')->required()->numeric()->suffix('€')
                        ->rule('not_in:0')->validationMessages(['not_in' => 'Der Betrag darf nicht 0 sein.'])
                        ->helperText('Einnahmen positiv, Ausgaben negativ (z. B. -25.50).')
                        ->disabled($gesperrt),
                    TextInput::make('text')->label('Buchungstext')->maxLength(250)
                        ->helperText(fn (Get $get): ?string => $art($get)?->titel_uebernehmen ? 'Bleibt es leer, wird die Buchungsart übernommen.' : null)
                        ->disabled($gesperrt),
                    Radio::make('zuordnung')->label('Gebucht auf')->inline()->live()->dehydrated(false)
                        ->options(['konto' => 'Buchungskonto', 'freizeit' => 'Freizeit'])->default('konto')
                        ->afterStateHydrated(function (Radio $component, ?Buchung $record): void {
                            if ($record !== null) {
                                $component->state($record->freizeit_id !== null ? 'freizeit' : 'konto');
                            }
                        })
                        ->afterStateUpdated(function (Get $get, Set $set, string $state) use ($zweck, $umsatz): void {
                            $set($state === 'konto' ? 'freizeit_id' : 'buchungskonto_id', null);
                            $set('anmeldung_id', null);
                            if (filled($get('buchungsart_id')) && ! in_array((int) $get('buchungsart_id'), Buchungsart::erlaubt($zweck($state === 'freizeit'), $umsatz), true)) {
                                $set('buchungsart_id', null);
                            }
                        })
                        ->hidden($freizeit !== null)->disabled($gesperrt)->columnSpanFull(),
                    Select::make('buchungskonto_id')->label('Buchungskonto')->searchable()
                        ->options(fn (?Buchung $record): array => Buchungskonto::query()->with('kategorie')->get()
                            ->filter(fn (Buchungskonto $k): bool => $k->aktuell || $k->id === $record?->buchungskonto_id)
                            ->sortBy(fn (Buchungskonto $k): string => $k->kontonummer())
                            ->mapWithKeys(fn (Buchungskonto $k): array => [$k->id => $k->bezeichnung()])->all())
                        ->visible(fn (Get $get): bool => ! $zuFreizeit($get))
                        ->required(fn (Get $get): bool => ! $zuFreizeit($get))
                        ->dehydratedWhenHidden()->disabled($gesperrt),
                    Select::make('freizeit_id')->label('Freizeit')->searchable()->live()
                        ->relationship('freizeit', 'titel', fn (Builder $query) => $query->withoutTrashed()->orderByDesc('beginn'))
                        ->getOptionLabelFromRecordUsing(fn (Freizeit $record): string => $record->bezeichnung())
                        ->afterStateUpdated(fn (Set $set) => $set('anmeldung_id', null))
                        ->visible(fn (Get $get): bool => $freizeit === null && $zuFreizeit($get))
                        ->required(fn (Get $get): bool => $freizeit === null && $zuFreizeit($get))
                        ->dehydratedWhenHidden($freizeit === null)->disabled($gesperrt),
                    Select::make('anmeldung_id')->label('Anmeldung')->searchable()
                        ->options(fn (Get $get, ?Buchung $record): array => ($id = $freizeitId($get)) === null ? [] : Anmeldung::query()
                            ->where('freizeit_id', $id)->when($person, fn (Builder $q) => $q->where('person_id', $person->id))->with('person')->get()
                            ->filter(fn (Anmeldung $a): bool => $a->id === $record?->anmeldung_id || ($art($get)?->passtZuAnmeldung($a) ?? true))
                            ->sortBy(fn (Anmeldung $a): string => $a->person->name())
                            ->mapWithKeys(fn (Anmeldung $a): array => [$a->id => $a->person->name().' ('.$a->stand().')'])->all())
                        ->helperText('Es erscheinen nur Anmeldungen, die zur Buchungsart passen.')
                        ->visible(fn (Get $get): bool => $zuFreizeit($get) && ($art($get)?->bei_anmeldung ?? false))
                        ->required(fn (Get $get): bool => $zuFreizeit($get) && ($art($get)?->bei_anmeldung ?? false))
                        ->disabled($gesperrt),
                    Select::make('person_id')->label('Person')->searchable()
                        ->relationship('person', 'nachname', fn (Builder $query) => $query->withoutTrashed())
                        ->getOptionLabelFromRecordUsing(fn (Person $record): string => $record->auswahltext())
                        ->visible(fn (Get $get): bool => ! $personFest && ($a = $art($get)) !== null && ! $a->bei_anmeldung && ($a->mit_person || $a->person_pflicht))
                        ->required(fn (Get $get): bool => (bool) $art($get)?->person_pflicht)
                        ->disabled($gesperrt),
                    Select::make('buchungsschlagwort_id')->label('Schlagwort')->searchable()
                        ->options(fn (?Buchung $record): array => Buchungsschlagwort::query()->orderBy('titel')->get()
                            ->filter(fn (Buchungsschlagwort $s): bool => $s->aktuell || $s->id === $record?->buchungsschlagwort_id)
                            ->pluck('titel', 'id')->all())
                        ->disabled($gesperrt),
                    TextInput::make('belegnummer')->label('Belegnummer')->maxLength(50)->disabled($gesperrt),
                    Toggle::make('beleg_fehlt')->label('Beleg fehlt')->inline(false)->disabled($gesperrt),
                    Textarea::make('zusatztext')->label('Zusatztext (interne Notiz)')->maxLength(255)->rows(2)->columnSpanFull(),
                ]),
            Section::make('Weitere Zuordnung')->columns(2)->columnSpanFull()->collapsible()
                ->collapsed(fn (?Buchung $record): bool => $record === null
                    || ($record->gemeinde_id ?? $record->verband_id ?? $record->jugendring_id ?? $record->organisation_id ?? $record->ressource_id) === null)
                ->schema([
                    self::stammdatenauswahl('gemeinde_id', 'Gemeinde', 'gemeinde', Gemeinde::class)->disabled($gesperrt),
                    self::stammdatenauswahl('verband_id', 'Verband', 'verband', Verband::class)->disabled($gesperrt),
                    self::stammdatenauswahl('jugendring_id', 'Jugendring', 'jugendring', Jugendring::class)->disabled($gesperrt),
                    self::stammdatenauswahl('organisation_id', 'Organisation', 'organisation', Organisation::class)->disabled($gesperrt),
                    Select::make('ressource_id')->label('Gruppe oder Auswahlmöglichkeit')->searchable()
                        ->options(fn (Get $get): array => ($id = $freizeitId($get)) === null ? [] : Freizeit::query()->find($id)
                            ?->ressourcen()->orderBy('titel')->pluck('titel', 'id')->all() ?? [])
                        ->visible(fn (Get $get): bool => $freizeitId($get) !== null)
                        ->disabled($gesperrt),
                ]),
        ];
    }

    /** @param  class-string<Model>  $modell */
    private static function stammdatenauswahl(string $feld, string $bezeichnung, string $beziehung, string $modell): Select
    {
        $spalte = $modell === Jugendring::class ? 'ort' : 'name';
        $suche = match ($modell) {
            Jugendring::class => ['ort'],
            Gemeinde::class => ['name', 'ort'],
            default => ['name'],
        };
        $auswahl = Select::make($feld)->label($bezeichnung)->searchable($suche)
            ->relationship($beziehung, $spalte, fn (Builder $query) => $query->withoutTrashed()->orderBy($spalte));

        return in_array($modell, [Jugendring::class, Gemeinde::class], true)
            ? $auswahl->getOptionLabelFromRecordUsing(fn (Jugendring|Gemeinde $record): string => $record->bezeichnung())
            : $auswahl;
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns(self::spalten())
            ->defaultSort('datum', 'desc')
            ->filters(self::filter())
            ->headerActions([])
            ->recordActions(self::zeilenaktionen())
            ->toolbarActions([Vorlagenaktionen::belegaufkleberSammel()])
            ->emptyStateHeading('Noch keine Buchungen');
    }

    /** @return list<TextColumn> */
    public static function spalten(bool $mitFreizeit = true, bool $mitPerson = true): array
    {
        return array_values(array_filter([
            TextColumn::make('datum')->label('Datum')->date('d.m.Y')->sortable(),
            TextColumn::make('buchungsart_id')->label('Art')->sortable()
                ->formatStateUsing(fn (Buchung $record): string => $record->buchungsart_id.' '.$record->buchungsart->titel)
                ->limit(30)->tooltip(fn (Buchung $record): string => $record->buchungsart->titel),
            $mitFreizeit ? TextColumn::make('zuordnung')->label('Konto oder Freizeit')
                ->state(fn (Buchung $record): string => $record->buchungskonto?->bezeichnung() ?? $record->freizeit?->titel ?? '')
                ->limit(35) : null,
            $mitPerson ? TextColumn::make('person.nachname')->label('Person')
                ->formatStateUsing(fn (Buchung $record): string => $record->person?->name() ?? '')->toggleable() : null,
            TextColumn::make('text')->label('Buchungstext')->searchable()->limit(40)->wrap(),
            TextColumn::make('betrag')->label('Betrag')->sortable()->alignment(Alignment::End)
                ->formatStateUsing(fn (string $state): string => Buchung::euro($state))
                ->color(fn (string $state): ?string => (float) $state < 0 ? 'danger' : null)
                ->summarize(Sum::make()->label('Saldo EÜR')->formatStateUsing(fn ($state): string => Buchung::euro($state))
                    ->query(fn ($query) => $query->whereNull('buchungen.geloescht_am')
                        ->whereIn('buchungen.buchungsart_id', Buchungsart::query()->where('euer', true)->select('id')))),
            TextColumn::make('belegnummer')->label('Beleg')->searchable()
                ->state(fn (Buchung $record): ?string => $record->belegnummer ?: ($record->beleg_fehlt ? 'fehlt' : null))
                ->description(fn (Buchung $record): ?string => $record->beleg_fehlt && $record->belegnummer ? 'Beleg fehlt' : null)
                ->color(fn (Buchung $record): ?string => $record->beleg_fehlt ? 'danger' : null)
                ->toggleable(),
            TextColumn::make('buchungsschlagwort.titel')->label('Schlagwort')->toggleable(isToggledHiddenByDefault: true),
            TextColumn::make('stand')->label('Stand')->badge()
                ->state(fn (Buchung $record): array => array_values(array_filter([
                    $record->trashed() ? 'Gelöscht' : null,
                    $record->storno_von_id !== null ? 'Storno' : null,
                    $record->storno !== null ? 'Storniert' : null,
                    ! $record->trashed() && $record->istGesperrt() ? 'Gesperrt' : null,
                ])))
                ->color(fn (string $state): string => match ($state) {
                    'Gelöscht' => 'danger', 'Storno', 'Storniert' => 'warning', default => 'gray',
                }),
            TextColumn::make('zusatztext')->label('Zusatztext')->limit(40)->toggleable(isToggledHiddenByDefault: true),
        ]));
    }

    /** @return list<SelectFilter|TernaryFilter|TrashedFilter|Filter> */
    public static function filter(bool $mitFreizeit = true): array
    {
        $jahre = fn (): array => collect(range((int) today()->year + 1, (int) (Buchung::withTrashed()->min('datum')
            ? substr((string) Buchung::withTrashed()->min('datum'), 0, 4) : today()->year)))
            ->mapWithKeys(fn (int $jahr): array => [$jahr => (string) $jahr])->all();

        return array_values(array_filter([
            SelectFilter::make('jahr')->label('Jahr')->options($jahre)
                ->query(fn (Builder $query, array $data) => filled($data['value'] ?? null) ? $query->whereYear('datum', (int) $data['value']) : $query),
            SelectFilter::make('buchungsart_id')->label('Buchungsart')->multiple()
                ->options(fn (): array => Buchungsart::query()->orderBy('id')->get()
                    ->mapWithKeys(fn (Buchungsart $a): array => [$a->id => $a->id.' '.$a->titel])->all()),
            SelectFilter::make('buchungskonto_id')->label('Buchungskonto')->searchable()
                ->options(fn (): array => Buchungskonto::query()->with('kategorie')->get()
                    ->sortBy(fn (Buchungskonto $k): string => $k->kontonummer())
                    ->mapWithKeys(fn (Buchungskonto $k): array => [$k->id => $k->bezeichnung()])->all()),
            $mitFreizeit ? SelectFilter::make('freizeit_id')->label('Freizeit')->searchable()
                ->relationship('freizeit', 'titel', fn (Builder $query) => $query->orderByDesc('beginn')) : null,
            SelectFilter::make('buchungsschlagwort_id')->label('Schlagwort')->relationship('buchungsschlagwort', 'titel'),
            TernaryFilter::make('euer')->label('Geht in die EÜR ein')
                ->queries(
                    true: fn (Builder $query) => $query->whereHas('buchungsart', fn (Builder $a) => $a->where('euer', true)),
                    false: fn (Builder $query) => $query->whereHas('buchungsart', fn (Builder $a) => $a->where('euer', false)),
                ),
            TernaryFilter::make('beleg_fehlt')->label('Beleg fehlt'),
            TrashedFilter::make()->label('Gelöschte Buchungen')
                ->placeholder('Ohne gelöschte')->trueLabel('Mit gelöschten')->falseLabel('Nur gelöschte')
                ->default(null),
        ]));
    }

    /** @return list<Action> */
    public static function zeilenaktionen(): array
    {
        return [
            Vorlagenaktionen::belegaufkleber(),
            EditAction::make()->iconButton()
                ->using(fn (Buchung $record, array $data, EditAction $action): Buchung => self::sicher($action, fn (): Buchung => tap($record)->update($data))),
            Action::make('stornieren')->label('Stornieren')->icon(Heroicon::OutlinedArrowUturnLeft)->color('warning')->iconButton()
                ->tooltip('Stornieren')
                ->visible(fn (Buchung $record): bool => (bool) auth()->user()?->can('stornieren', $record))
                ->modalHeading('Buchung stornieren')
                ->modalDescription(fn (Buchung $record): string => 'Es entsteht eine Gegenbuchung über '.Buchung::euro(-1 * (float) $record->betrag)
                    .' mit derselben Zuordnung. Die Buchung selbst bleibt unverändert.')
                ->schema([
                    DatePicker::make('datum')->label('Datum der Stornobuchung')->required()->default(fn (): string => today()->toDateString()),
                    TextInput::make('hinweis')->label('Grund (Zusatztext)')->maxLength(255),
                ])
                ->modalSubmitActionLabel('Stornieren')
                ->action(function (Buchung $record, array $data, Action $action): void {
                    self::sicher($action, fn (): Buchung => $record->stornieren($data['hinweis'] ?? null, Carbon::parse($data['datum'])));
                    Notification::make()->success()->title('Buchung storniert')->send();
                }),
            DeleteAction::make()->iconButton()
                ->modalDescription('Die Buchung erhält einen Löschvermerk. Sie bleibt im Protokoll und über den Filter „Gelöschte Buchungen“ sichtbar.')
                ->using(fn (Buchung $record, DeleteAction $action): bool => self::sicher($action, fn (): bool => (bool) $record->delete())),
        ];
    }

    /** Anlegen mit Meldung statt Fehlerseite, wenn das Modell die Buchung abweist. */
    public static function anlegenAktion(?Closure $anlegen = null): CreateAction
    {
        return CreateAction::make()->label('Buchung erfassen')->createAnother(false)
            ->using(fn (array $data, CreateAction $action, \Filament\Resources\Pages\ManageRecords|RelationManager $livewire): Model => self::sicher($action,
                fn (): Model => $anlegen !== null ? $anlegen($data, $livewire) : Buchung::query()->create($data)));
    }

    /**
     * Führt eine Änderung aus; weist das Modell sie ab (z. B. Jahressperre), erscheint die
     * Begründung als Meldung und das Fenster bleibt offen.
     *
     * @template T
     *
     * @param  Closure(): T  $aenderung
     * @return T
     */
    public static function sicher(Action $action, Closure $aenderung): mixed
    {
        try {
            return $aenderung();
        } catch (ValidationException $fehler) {
            Notification::make()->danger()->title('Nicht gespeichert')->body(implode(' ', $fehler->validator->errors()->all()))->persistent()->send();
            $action->halt();
        }
    }

    public static function getPages(): array
    {
        return ['index' => BuchungenVerwalten::route('/')];
    }
}

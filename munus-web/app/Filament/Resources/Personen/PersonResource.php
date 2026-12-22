<?php

namespace App\Filament\Resources\Personen;

use App\Filament\Buchhaltung\BuchungenRelationManager;
use App\Filament\Pages\Drucken;
use App\Filament\Pages\Serienmail;
use App\Filament\Resources\Personen\Beziehungen\FuehrungszeugnisseRelationManager;
use App\Filament\Resources\Personen\Beziehungen\QualifikationenRelationManager;
use App\Filament\Resources\Personen\Beziehungen\TermineRelationManager;
use App\Filament\Resources\Personen\Seiten\PersonAnlegen;
use App\Filament\Resources\Personen\Seiten\PersonAnsehen;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonenListe;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Filament\Verknuepfungen\BeziehungenRelationManager;
use App\Filament\Verknuepfungen\PersonGemeindeRelationManager;
use App\Filament\Verknuepfungen\PersonJugendringRelationManager;
use App\Filament\Verknuepfungen\PersonOrganisationRelationManager;
use App\Filament\Verknuepfungen\PersonVerbandRelationManager;
use App\Models\Adresse;
use App\Models\Gemeinde;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\Verband;
use App\Versand\Empfaengerauswahl;
use BackedEnum;
use Filament\Actions\BulkAction;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Model;
use UnitEnum;

/**
 * Personen (Munus 1: Personen) mit Adressen, Rufnummern, E-Mail-Adressen und Konten.
 * Religion und Krankheiten werden verschlüsselt gespeichert; danach kann man nicht suchen.
 * Sichtbar sind sie nur mit den Rechten „personen.religion“ bzw. „personen.sensibel“; ohne
 * Recht fehlen die Felder im Formular und bleiben beim Speichern unverändert.
 */
class PersonResource extends Resource
{
    protected static ?string $model = Person::class;

    protected static ?string $modelLabel = 'Person';

    protected static ?string $pluralModelLabel = 'Personen';

    protected static ?string $slug = 'personen';

    protected static string|UnitEnum|null $navigationGroup = 'Stammdaten';

    protected static ?int $navigationSort = 1;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUser;

    protected static ?string $recordTitleAttribute = 'nachname';

    public static function getRecordTitle(?Model $record): string
    {
        return $record instanceof Person ? $record->name() : static::getModelLabel();
    }

    /** @return list<string> */
    public static function getGloballySearchableAttributes(): array
    {
        return ['nachname', 'vorname', 'rufname', 'geburtsname'];
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Person')->columns(3)->columnSpanFull()->schema([
                TextInput::make('vorname')->label('Vorname')->maxLength(50),
                TextInput::make('nachname')->label('Nachname')->required()->maxLength(100),
                Bausteine::katalogfeld('geschlecht', 'Geschlecht', Person::KATALOG_GESCHLECHT)->required()
                    ->helperText('Falls nicht bekannt: „unbekannt“ wählen.'),
                TextInput::make('weitere_vornamen')->label('Weitere Vornamen')->maxLength(50),
                TextInput::make('rufname')->label('Rufname')->maxLength(50),
                TextInput::make('geburtsname')->label('Geburtsname')->maxLength(50),
                DatePicker::make('geburtsdatum')->label('Geburtsdatum')
                    ->maxDate(now())->minDate('1900-01-01'),
                TextInput::make('geburtsort')->label('Geburtsort')->maxLength(50),
                Bausteine::katalogfeld('geburtsland', 'Geburtsland', Person::KATALOG_LAND),
            ]),
            Section::make('Weitere Angaben')->columns(3)->columnSpanFull()->schema([
                Bausteine::katalogfeld('religion', 'Religion', Person::KATALOG_RELIGION)
                    ->helperText('Wird verschlüsselt gespeichert.')
                    ->visible(fn (): bool => (bool) auth()->user()?->darf('personen.religion')),
                Toggle::make('geburtstag_im_kalender')->label('Geburtstag im Kalender')->inline(false),
                Textarea::make('krankheiten')->label('Krankheiten, Allergien, Unverträglichkeiten')
                    ->rows(2)->maxLength(500)->helperText('Wird verschlüsselt gespeichert.')->columnSpan(2)
                    ->visible(fn (): bool => (bool) auth()->user()?->darf('personen.sensibel')),
                Toggle::make('zwilling')->label('Zwilling')->inline(false),
                Textarea::make('hinweistext')->label('Hinweis')->rows(2)->maxLength(500)->columnSpan(2)
                    ->required(fn (Get $get): bool => (bool) $get('freizeitsperre'))
                    ->validationMessages(['required' => 'Bei einer Freizeitsperre bitte im Hinweis die Begründung eintragen.']),
                Toggle::make('freizeitsperre')->label('Für Freizeiten gesperrt')->inline(false)->live(),
            ]),
            Section::make('Reiter')->columnSpanFull()->collapsible()
                ->description('Welche Reiter bei dieser Person angezeigt werden. Reiter, in denen schon etwas eingetragen ist, bleiben immer sichtbar.')
                ->schema([
                    Toggle::make('reiter_standard')->label('Standard verwenden')->live()
                        ->helperText('Den Standard legt die Verwaltung unter „Einstellungen“ fest.')
                        ->afterStateHydrated(fn (Toggle $component, ?Person $record) => $component->state($record?->reiter === null))
                        ->afterStateUpdated(fn (bool $state, Set $set) => $state ? $set('reiter', Person::standardreiter()) : null),
                    CheckboxList::make('reiter')->hiddenLabel()->options(Person::reiterauswahl())->columns(3)->bulkToggleable()
                        ->disabled(fn (Get $get): bool => (bool) $get('reiter_standard'))
                        ->afterStateHydrated(fn (CheckboxList $component, ?Person $record) => $record?->reiter === null ? $component->state(Person::standardreiter()) : null),
                ]),
        ]);
    }

    /**
     * „Standard verwenden“ speichert keine eigene Auswahl (NULL), sonst die angeklickten Reiter.
     *
     * @param  array<string, mixed>  $data
     * @return array<string, mixed>
     */
    public static function reiterSpeichern(array $data): array
    {
        $standard = (bool) ($data['reiter_standard'] ?? true);
        unset($data['reiter_standard']);
        $data['reiter'] = $standard ? null : array_values(array_intersect(array_keys(Person::REITER), (array) ($data['reiter'] ?? [])));

        return $data;
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort(fn (Builder $query) => $query->orderBy('nachname')->orderBy('vorname'))
            ->modifyQueryUsing(fn (Builder $query) => $query->with([
                'adressen' => fn ($q) => $q->wherePivot('inaktuell', false),
                'personGemeinde' => fn ($q) => $q->where('inaktuell', false)->with('gemeinde'),
            ]))
            ->columns([
                TextColumn::make('nachname')->label('Nachname')->searchable()->sortable(),
                TextColumn::make('vorname')->label('Vorname')->searchable()->sortable()
                    ->description(fn (Person $record): ?string => $record->rufname ? '„'.$record->rufname.'“' : null),
                TextColumn::make('geburtsdatum')->label('Geburtsdatum')->date('d.m.Y')->sortable()
                    ->description(fn (Person $record): ?string => $record->alter() !== null ? $record->alter().' Jahre' : null),
                TextColumn::make('wohnort')->label('Wohnort')
                    ->state(fn (Person $record): ?string => $record->adressen->first() instanceof Adresse
                        ? $record->adressen->first()->ortszeile() : null),
                TextColumn::make('gemeinden')->label('Gemeinde')->listWithLineBreaks()->toggleable()
                    ->state(fn (Person $record): array => $record->personGemeinde->map(fn (PersonGemeinde $v): string => $v->gemeinde?->bezeichnung() ?? '?')->all()),
                TextColumn::make('geburtsname')->label('Geburtsname')->searchable()->toggleable(isToggledHiddenByDefault: true),
                TextColumn::make('rufname')->label('Rufname')->searchable()->toggleable(isToggledHiddenByDefault: true),
                TextColumn::make('geaendert_am')->label('Geändert')->dateTime('d.m.Y H:i')->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                Bausteine::katalogfilter('geschlecht', 'Geschlecht', Person::KATALOG_GESCHLECHT),
                Bausteine::verknuepfungsfilter('gemeinde', 'Gemeinde', 'personGemeinde',
                    fn (): array => Gemeinde::query()->orderBy('name')->orderBy('ort')->get()->mapWithKeys(fn (Gemeinde $g): array => [$g->id => $g->bezeichnung()])->all()),
                Bausteine::verknuepfungsfilter('verband', 'Verband', 'personVerband',
                    fn (): array => Verband::query()->orderBy('name')->pluck('name', 'id')->all()),
                TernaryFilter::make('anonymisiert')->label('Anonymisierte')->default(false)
                    ->trueLabel('Nur anonymisierte')->falseLabel('Ohne anonymisierte')->placeholder('Alle'),
                Bausteine::geloeschtfilter(),
            ])
            ->recordActions(Bausteine::zeilenaktionen())
            ->toolbarActions([...Bausteine::sammelaktionen(),
                BulkAction::make('drucken')->label('Etiketten drucken')->icon(Heroicon::OutlinedPrinter)->color('gray')
                    ->visible(fn (): bool => Drucken::canAccess())
                    ->action(function (Collection $records) {
                        session([Empfaengerauswahl::SITZUNG => $records->modelKeys()]);

                        return redirect(Drucken::getUrl(['auswahl' => 1]));
                    })->deselectRecordsAfterCompletion(),
                BulkAction::make('serienmail')->label('Serienmail schreiben')->icon(Heroicon::OutlinedEnvelope)->color('gray')
                    ->visible(fn (): bool => Serienmail::canAccess())
                    ->action(function (Collection $records) {
                        session([Empfaengerauswahl::SITZUNG => $records->modelKeys()]);

                        return redirect(Serienmail::getUrl(['auswahl' => 1]));
                    })->deselectRecordsAfterCompletion(),
            ]);
    }

    public static function getRecordRouteBindingEloquentQuery(): Builder
    {
        return Bausteine::mitGeloeschten(parent::getRecordRouteBindingEloquentQuery());
    }

    public static function getRelations(): array
    {
        return [...Bausteine::kontaktdaten(), PersonGemeindeRelationManager::class, PersonVerbandRelationManager::class, PersonJugendringRelationManager::class, PersonOrganisationRelationManager::class, BeziehungenRelationManager::class, AnmeldungenRelationManager::class,
            QualifikationenRelationManager::class, FuehrungszeugnisseRelationManager::class, TermineRelationManager::class, BuchungenRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => PersonenListe::route('/'),
            'create' => PersonAnlegen::route('/anlegen'),
            'view' => PersonAnsehen::route('/{record}'),
            'edit' => PersonBearbeiten::route('/{record}/bearbeiten'),
        ];
    }
}

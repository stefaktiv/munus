<?php

namespace App\Filament\Resources\Kalender;

use App\Filament\Resources\Kalender\Beziehungen\AusnahmenRelationManager;
use App\Filament\Resources\Kalender\Seiten\KalendereintraegeListe;
use App\Filament\Resources\Kalender\Seiten\KalendereintragAnlegen;
use App\Filament\Resources\Kalender\Seiten\KalendereintragAnsehen;
use App\Filament\Resources\Kalender\Seiten\KalendereintragBearbeiten;
use App\Filament\Stammdaten\Bausteine;
use App\Kalender\Export;
use App\Kalender\Serie;
use App\Models\Kalendereintrag;
use App\Models\Person;
use BackedEnum;
use Carbon\CarbonImmutable;
use Filament\Actions\BulkAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\DeleteBulkAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\TimePicker;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;
use Symfony\Component\HttpFoundation\StreamedResponse;
use UnitEnum;

/**
 * Kalender (Munus 1: Kalendereinträge im Hauptmenü): Termine und Serien, verknüpft mit Personen.
 * Sehen dürfen alle angemeldeten Benutzer, anlegen und ändern mit „daten.aendern“, löschen mit
 * „daten.loeschen“ (StammdatenPolicy).
 */
class KalendereintragResource extends Resource
{
    protected static ?string $model = Kalendereintrag::class;

    protected static ?string $modelLabel = 'Kalendereintrag';

    protected static ?string $pluralModelLabel = 'Kalendereinträge';

    protected static ?string $navigationLabel = 'Einträge';

    protected static string|UnitEnum|null $navigationGroup = 'Kalender';

    protected static ?string $slug = 'kalender';

    protected static ?int $navigationSort = 30;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedPencilSquare;

    protected static ?string $recordTitleAttribute = 'titel';

    public static function form(Schema $schema): Schema
    {
        $muster = fn (array $liste): \Closure => fn (Get $get): bool => (bool) $get('serie') && in_array((int) $get('serienmuster'), $liste, true);

        return $schema->columns(1)->components([
            Section::make('Termin')->columns(4)->components([
                TextInput::make('titel')->label('Titel')->required()->maxLength(100)->columnSpan(2),
                Bausteine::katalogfeld('typ', 'Typ', Kalendereintrag::KATALOG_TYP),
                TextInput::make('ort')->label('Ort')->maxLength(255),
                DatePicker::make('beginn_datum')->label('Beginn')->required()->live(),
                TimePicker::make('beginn_zeit')->label('Uhrzeit')->seconds(false)->hidden(fn (Get $get): bool => (bool) $get('ganztaegig')),
                DatePicker::make('ende_datum')->label('Ende')->afterOrEqual('beginn_datum')->helperText('Leer = am selben Tag'),
                TimePicker::make('ende_zeit')->label('Uhrzeit')->seconds(false)->hidden(fn (Get $get): bool => (bool) $get('ganztaegig'))
                    ->after(fn (Get $get): ?string => filled($get('beginn_zeit')) && (blank($get('ende_datum')) || $get('ende_datum') === $get('beginn_datum'))
                        ? 'beginn_zeit' : null),
                Toggle::make('ganztaegig')->label('Ganztägig')->live()->columnSpan(2),
                Toggle::make('unscharf')->label('Unscharf')->helperText('Irgendwann zwischen Beginn und Ende')->columnSpan(2),
                Textarea::make('beschreibung')->label('Beschreibung')->rows(3)->columnSpanFull(),
            ]),
            Section::make('Serie')->columns(4)->components([
                Toggle::make('serie')->label('Termin wiederholt sich')->live()->columnSpanFull(),
                Bausteine::katalogfeld('serienmuster', 'Muster', Kalendereintrag::KATALOG_SERIENMUSTER)->live()
                    ->afterStateUpdated(fn (Get $get, Set $set) => self::vorbelegen($get, $set))
                    ->visible(fn (Get $get): bool => (bool) $get('serie'))->required(fn (Get $get): bool => (bool) $get('serie')),
                TextInput::make('serie_intervall')->label(fn (Get $get): string => match ((int) $get('serienmuster')) {
                    Serie::TAEGLICH => 'Alle … Tage', Serie::WOECHENTLICH => 'Alle … Wochen',
                    Serie::MONATLICH_TAG, Serie::MONATLICH_WOCHENTAG => 'Alle … Monate', default => 'Alle … Jahre',
                })->integer()->minValue(1)->maxValue(999)->default(1)->live(onBlur: true)
                    ->visible($muster(Serie::MUSTER)),
                CheckboxList::make('wochentage')->label('An den Wochentagen')->options(Serie::WOCHENTAGE)->columns(7)
                    ->formatStateUsing(fn (?Kalendereintrag $record): array => $record?->wochentage ?? [])
                    ->live()->visible($muster([Serie::WOECHENTLICH]))->columnSpan(2)
                    ->helperText('Ohne Auswahl der Wochentag des Beginns'),
                Select::make('serie_instanz')->label('Am')->options(Serie::INSTANZEN)
                    ->required()->live()->visible($muster([Serie::MONATLICH_WOCHENTAG, Serie::JAEHRLICH_WOCHENTAG])),
                Select::make('serie_wochentage')->label('Wochentag')->options(Serie::WOCHENTAGE_LANG)->required()->live()
                    ->visible($muster([Serie::MONATLICH_WOCHENTAG, Serie::JAEHRLICH_WOCHENTAG])),
                TextInput::make('serie_tag')->label('Am Tag')->integer()->minValue(1)->maxValue(31)->required()->live(onBlur: true)
                    ->helperText('Gibt es den Tag nicht, gilt der letzte des Monats.')
                    ->visible($muster([Serie::MONATLICH_TAG, Serie::JAEHRLICH_TAG])),
                Select::make('serie_monat')->label('Im Monat')->options(Serie::MONATE)->required()->live()
                    ->visible($muster([Serie::JAEHRLICH_TAG, Serie::JAEHRLICH_WOCHENTAG])),
                TextInput::make('serie_anzahl')->label('Endet nach … Terminen')->integer()->minValue(1)->maxValue(9999)->live(onBlur: true)
                    ->visible($muster(Serie::MUSTER))->columnStart(1),
                DatePicker::make('serie_ende')->label('Endet am')->afterOrEqual('beginn_datum')->live()
                    ->disabled(fn (Get $get): bool => filled($get('serie_anzahl')))
                    ->helperText(fn (Get $get): string => filled($get('serie_anzahl')) ? 'Wird aus der Anzahl berechnet.' : 'Leer = ohne Ende')
                    ->visible($muster(Serie::MUSTER)),
                Text::make(fn (Get $get): string => self::vorschau($get))->visible($muster(Serie::MUSTER))->columnSpanFull(),
            ]),
            Section::make('Personen')->components([
                Select::make('personen')->label('Verknüpfte Personen')->multiple()->searchable(['nachname', 'vorname'])
                    ->relationship('personen', 'nachname', fn (Builder $query): Builder => $query->orderBy('nachname')->orderBy('vorname'))
                    ->getOptionLabelFromRecordUsing(fn (Person $record): string => $record->auswahltext()),
            ]),
        ]);
    }

    /** Leere Angaben der Serie aus dem Beginn vorbelegen (Tag, Monat, Wochentag, Woche im Monat) */
    public static function vorbelegen(Get $get, Set $set): void
    {
        if (blank($get('beginn_datum'))) {
            return;
        }
        $beginn = CarbonImmutable::parse($get('beginn_datum'));
        $werte = ['serie_tag' => $beginn->day, 'serie_monat' => $beginn->month, 'serie_instanz' => Serie::instanz($beginn)];
        if ((int) $get('serienmuster') !== Serie::WOECHENTLICH && ! array_key_exists((int) $get('serie_wochentage'), Serie::WOCHENTAGE)) {
            $set('serie_wochentage', Serie::bit($beginn));
        }
        if ((int) $get('serienmuster') === Serie::WOECHENTLICH && blank($get('wochentage'))) {
            $set('wochentage', [Serie::bit($beginn)]);
        }
        foreach ($werte as $feld => $wert) {
            if (blank($get($feld))) {
                $set($feld, $wert);
            }
        }
        if (blank($get('serie_intervall'))) {
            $set('serie_intervall', 1);
        }
    }

    /** Serie in Worten und die nächsten Termine, nach den Angaben im Formular */
    public static function vorschau(Get $get): string
    {
        if (blank($get('beginn_datum')) || blank($get('serienmuster'))) {
            return '';
        }
        $e = new Kalendereintrag;
        $e->forceFill([
            'beginn_datum' => $get('beginn_datum'), 'ende_datum' => $get('ende_datum') ?: $get('beginn_datum'), 'serie' => true,
            'serienmuster' => (int) $get('serienmuster'), 'serie_intervall' => $get('serie_intervall'),
            'serie_wochentage' => (int) $get('serienmuster') === Serie::WOECHENTLICH ? array_sum(array_map('intval', (array) $get('wochentage'))) : $get('serie_wochentage'),
            'serie_tag' => $get('serie_tag'), 'serie_monat' => $get('serie_monat'), 'serie_instanz' => $get('serie_instanz'),
            'serie_anzahl' => $get('serie_anzahl'), 'serie_ende' => $get('serie_ende'),
        ]);
        $e->setRelation('ausnahmen', collect());
        $e->vervollstaendigen();
        $termine = array_map(fn (CarbonImmutable $t): string => $t->format('d.m.Y'), $e->naechsteTermine());

        return 'Serie: '.$e->serieText().'. '.($termine === [] ? 'Keine weiteren Termine.' : 'Nächste Termine: '.implode(', ', $termine).'.');
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('beginn_datum', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['personen', 'ausnahmen']))
            ->columns([
                TextColumn::make('beginn_datum')->label('Beginn')->date('d.m.Y')->sortable()
                    ->description(fn (Kalendereintrag $record): string => $record->zeittext()),
                TextColumn::make('ende_datum')->label('Ende')->date('d.m.Y')->toggleable(),
                TextColumn::make('titel')->label('Titel')->searchable(['titel', 'ort', 'beschreibung'])->sortable()->weight('medium')
                    ->description(fn (Kalendereintrag $record): ?string => $record->ort),
                Bausteine::katalogspalte('typ', 'Typ', Kalendereintrag::KATALOG_TYP),
                TextColumn::make('serie')->label('Serie')->wrap()->color('gray')
                    ->formatStateUsing(fn (Kalendereintrag $record): ?string => $record->serieText()),
                TextColumn::make('personen')->label('Personen')->wrap()
                    ->state(fn (Kalendereintrag $record): string => $record->personen->sortBy(['nachname', 'vorname'])
                        ->map(fn (Person $p): string => $p->name())->implode(', ')),
            ])
            ->filters([
                Bausteine::katalogfilter('typ', 'Typ', Kalendereintrag::KATALOG_TYP),
                TernaryFilter::make('serie')->label('Serie'),
                Filter::make('kommend')->label('Nur kommende und laufende')
                    ->query(fn (Builder $query): Builder => $query->where(fn (Builder $q) => $q
                        ->where('ende_datum', '>=', today())
                        ->orWhere(fn (Builder $s) => $s->where('serie', true)->where(fn (Builder $e) => $e->whereNull('serie_ende')->orWhere('serie_ende', '>=', today()))))),
            ])
            ->recordActions([ViewAction::make()->iconButton(), EditAction::make()->iconButton(), DeleteAction::make()->iconButton()])
            ->toolbarActions([
                BulkAction::make('ics')->label('Als ICS-Datei')->icon(Heroicon::OutlinedArrowDownTray)
                    ->action(fn (Collection $records): StreamedResponse => response()->streamDownload(
                        fn () => print (Export::ics($records)), 'termine.ics', ['Content-Type' => 'text/calendar; charset=UTF-8'])),
                DeleteBulkAction::make(),
            ])
            ->emptyStateHeading('Noch keine Kalendereinträge')
            ->emptyStateDescription('Termine und Serien lassen sich hier anlegen und mit Personen verknüpfen.');
    }

    public static function getRelations(): array
    {
        return [AusnahmenRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => KalendereintraegeListe::route('/'),
            'create' => KalendereintragAnlegen::route('/anlegen'),
            'view' => KalendereintragAnsehen::route('/{record}'),
            'edit' => KalendereintragBearbeiten::route('/{record}/bearbeiten'),
        ];
    }
}

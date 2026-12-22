<?php

namespace App\Filament\Resources\Fuehrungszeugnisse;

use App\Filament\Resources\Fuehrungszeugnisse\Seiten\FuehrungszeugnisseVerwalten;
use App\Filament\Stammdaten\Sprung;
use App\Filament\Versand\Fuehrungszeugnisaktion;
use App\Models\Fuehrungszeugnis;
use App\Models\Person;
use App\Models\Verband;
use App\Versand\Fuehrungszeugnisanforderung;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;
use UnitEnum;

/**
 * Führungszeugnisse (Munus 1: Führungszeugnisse). Sichtbar nur mit „fuehrungszeugnisse.sehen“,
 * änderbar mit „fuehrungszeugnisse.schreiben“ (FuehrungszeugnisPolicy).
 */
class FuehrungszeugnisResource extends Resource
{
    protected static ?string $model = Fuehrungszeugnis::class;

    protected static ?string $modelLabel = 'Führungszeugnis';

    protected static ?string $pluralModelLabel = 'Führungszeugnisse';

    protected static ?string $slug = 'fuehrungszeugnisse';

    protected static string|UnitEnum|null $navigationGroup = 'Sonderfunktionen';

    protected static ?int $navigationSort = 10;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedShieldCheck;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components(self::felder(true));
    }

    /** Formularfelder, mit oder ohne Auswahl der Person. @return array<int, mixed> */
    public static function felder(bool $mitPerson): array
    {
        return [
            ...($mitPerson ? [
                Select::make('person_id')->label('Person')->required()->columnSpanFull()
                    ->relationship('person', 'nachname', fn (Builder $query) => $query->withoutTrashed())
                    ->getOptionLabelFromRecordUsing(fn (Person $record): string => $record->auswahltext())
                    ->searchable(['nachname', 'vorname', 'rufname']),
            ] : []),
            DatePicker::make('ausgestellt_am')->label('Ausgestellt am')->required()->beforeOrEqual('today')
                ->validationMessages(['before_or_equal' => '„Ausgestellt am“ darf nicht in der Zukunft liegen.']),
            DatePicker::make('eingesehen_am')->label('Eingesehen am')->default(today())->afterOrEqual('ausgestellt_am'),
            TextInput::make('eingesehen_durch')->label('Eingesehen durch')->maxLength(250)
                ->default(fn (): ?string => auth()->user()?->name()),
            Select::make('verband_id')->label('Für den Verband')
                ->options(fn (): array => Verband::query()->orderBy('name')->pluck('name', 'id')->all())->searchable(),
            Toggle::make('verurteilung')->label('Verurteilung nach § 72a Abs. 1 SGB VIII eingetragen')->inline(false)->columnSpanFull()
                ->afterStateHydrated(fn (Toggle $component, ?Fuehrungszeugnis $record) => $component->state((bool) $record?->verurteilung))
                ->helperText('Dann darf die Person nicht in der Kinder- und Jugendarbeit eingesetzt werden.'),
            DatePicker::make('taetig_bis')->label('Tätig bis (voraussichtlich)')
                ->helperText('Nur nötig, wenn die Person auch außerhalb von Freizeiten tätig ist. Sonst gilt das Ende der letzten Freizeit als Mitarbeiter.'),
            TextInput::make('hinweistext')->label('Hinweis')->maxLength(255)
                ->helperText('Keine Angaben zum Inhalt des Führungszeugnisses eintragen.'),
        ];
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('ausgestellt_am', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with('person'))
            ->columns([
                TextColumn::make('person.nachname')->label('Person')->weight('medium')->sortable()
                    ->formatStateUsing(fn (Fuehrungszeugnis $record): string => $record->person?->auswahltext() ?? '?')
                    ->searchable(['nachname', 'vorname']),
                ...self::spalten(),
            ])
            ->recordActions([Sprung::zurPerson(), ...self::zeilenaktionen()])
            ->toolbarActions([Fuehrungszeugnisaktion::sammel(fn (Collection $records): Collection => $records->map(fn (Fuehrungszeugnis $f) => $f->person))])
            ->emptyStateHeading('Keine Führungszeugnisse');
    }

    /** Spalten ohne die Person. @return array<int, mixed> */
    public static function spalten(): array
    {
        return [
            TextColumn::make('ausgestellt_am')->label('Ausgestellt')->date('d.m.Y')->sortable(),
            TextColumn::make('gueltig_bis')->label('Gültig bis')->state(fn (Fuehrungszeugnis $record): string => $record->gueltigBis()->format('d.m.Y')),
            TextColumn::make('stand')->label('Stand')->badge()
                ->state(fn (Fuehrungszeugnis $record): string => Fuehrungszeugnis::STAENDE[$record->stand()][0])
                ->color(fn (Fuehrungszeugnis $record): string => Fuehrungszeugnis::STAENDE[$record->stand()][1]),
            TextColumn::make('eingesehen_am')->label('Eingesehen')->date('d.m.Y')->toggleable()
                ->description(fn (Fuehrungszeugnis $record): ?string => $record->aus_zentraldatei ? 'durch '.$record->aus_zentraldatei.' (Zentraldatei)' : null),
            TextColumn::make('angefordert')->label('Zuletzt angefordert')->toggleable()->placeholder('–')
                ->state(fn (Fuehrungszeugnis $record): ?string => Fuehrungszeugnisanforderung::zuletztText($record->person_id)),
            TextColumn::make('loeschen_ab')->label('Löschung am')->toggleable()
                ->state(fn (Fuehrungszeugnis $record): string => $record->loeschenAb()->format('d.m.Y'))
                ->color(fn (Fuehrungszeugnis $record): ?string => $record->loeschenAb()->lte(today()) ? 'danger' : null),
        ];
    }

    /** @return array<int, mixed> */
    public static function zeilenaktionen(): array
    {
        return [
            ViewAction::make()->iconButton()->hidden(fn (Fuehrungszeugnis $record): bool => (bool) auth()->user()?->can('update', $record)),
            EditAction::make()->iconButton(),
            DeleteAction::make()->iconButton()->modalDescription('Die Angaben zu diesem Führungszeugnis werden endgültig gelöscht.'),
        ];
    }

    public static function getPages(): array
    {
        return ['index' => FuehrungszeugnisseVerwalten::route('/')];
    }
}

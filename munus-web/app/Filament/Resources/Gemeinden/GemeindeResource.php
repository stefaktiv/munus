<?php

namespace App\Filament\Resources\Gemeinden;

use App\Filament\Buchhaltung\BuchungenRelationManager;
use App\Filament\Resources\Gemeinden\Seiten\GemeindeAnlegen;
use App\Filament\Resources\Gemeinden\Seiten\GemeindeAnsehen;
use App\Filament\Resources\Gemeinden\Seiten\GemeindeBearbeiten;
use App\Filament\Resources\Gemeinden\Seiten\GemeindenListe;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Verknuepfungen\GemeindeJugendringRelationManager;
use App\Filament\Verknuepfungen\PersonGemeindeRelationManager;
use App\Models\Gemeinde;
use BackedEnum;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use UnitEnum;

/**
 * Gemeinden (Munus 1: Gemeinden). Lesen dürfen alle, ändern mit „daten.aendern“, löschen mit
 * „daten.loeschen“ (StammdatenPolicy).
 */
class GemeindeResource extends Resource
{
    protected static ?string $model = Gemeinde::class;

    protected static ?string $modelLabel = 'Gemeinde';

    protected static ?string $pluralModelLabel = 'Gemeinden';

    protected static ?string $slug = 'gemeinden';

    protected static string|UnitEnum|null $navigationGroup = 'Stammdaten';

    protected static ?int $navigationSort = 10;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedHomeModern;

    public static function getRecordTitle(?Model $record): string
    {
        return $record instanceof Gemeinde ? $record->bezeichnung() : static::getModelLabel();
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Gemeinde')->columns(2)->columnSpanFull()->schema([
                TextInput::make('name')->label('Name')->required()->maxLength(100),
                TextInput::make('ort')->label('Ort')->required()->maxLength(100),
                Bausteine::katalogfeld('konfession', 'Konfession', Gemeinde::KATALOG_KONFESSION),
                Bausteine::katalogfeld('bezirk', 'Bezirk', Gemeinde::KATALOG_BEZIRK),
                Select::make('erwachsenenverband_id')->label('Erwachsenenverband')
                    ->relationship('erwachsenenverband', 'name', fn (Builder $query) => $query->orderBy('name'))
                    ->searchable()->preload(),
                Bausteine::homepage(),
                Toggle::make('internationale_gemeinde')->label('Internationale Gemeinde'),
                Toggle::make('aktuell')->label('Aktuell')->default(true),
                TextInput::make('zusatz')->label('Zusatz')->maxLength(255)->columnSpanFull(),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('name')
            ->columns([
                TextColumn::make('name')->label('Name')->searchable()->sortable(),
                TextColumn::make('ort')->label('Ort')->searchable()->sortable(),
                Bausteine::katalogspalte('konfession', 'Konfession', Gemeinde::KATALOG_KONFESSION)
                    ->toggleable(isToggledHiddenByDefault: true),
                Bausteine::katalogspalte('bezirk', 'Bezirk', Gemeinde::KATALOG_BEZIRK),
                Bausteine::homepagespalte(),
                TextColumn::make('erwachsenenverband.name')->label('Erwachsenenverband')->toggleable(),
                Bausteine::aktuellspalte(),
                TextColumn::make('geaendert_am')->label('Geändert')->dateTime('d.m.Y H:i')->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                Bausteine::aktuellfilter(),
                Bausteine::katalogfilter('bezirk', 'Bezirk', Gemeinde::KATALOG_BEZIRK),
                Bausteine::katalogfilter('konfession', 'Konfession', Gemeinde::KATALOG_KONFESSION),
                Bausteine::geloeschtfilter(),
            ])
            ->recordActions(Bausteine::zeilenaktionen())
            ->toolbarActions(Bausteine::sammelaktionen());
    }

    public static function getRecordRouteBindingEloquentQuery(): Builder
    {
        return Bausteine::mitGeloeschten(parent::getRecordRouteBindingEloquentQuery());
    }

    public static function getRelations(): array
    {
        return [...Bausteine::kontaktdaten(), PersonGemeindeRelationManager::class, GemeindeJugendringRelationManager::class, BuchungenRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => GemeindenListe::route('/'),
            'create' => GemeindeAnlegen::route('/anlegen'),
            'view' => GemeindeAnsehen::route('/{record}'),
            'edit' => GemeindeBearbeiten::route('/{record}/bearbeiten'),
        ];
    }
}

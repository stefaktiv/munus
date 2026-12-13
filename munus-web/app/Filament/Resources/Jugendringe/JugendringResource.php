<?php

namespace App\Filament\Resources\Jugendringe;

use App\Filament\Resources\Jugendringe\Seiten\JugendringAnlegen;
use App\Filament\Resources\Jugendringe\Seiten\JugendringAnsehen;
use App\Filament\Resources\Jugendringe\Seiten\JugendringBearbeiten;
use App\Filament\Resources\Jugendringe\Seiten\JugendringeListe;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Verknuepfungen\GemeindeJugendringRelationManager;
use App\Filament\Verknuepfungen\PersonJugendringRelationManager;
use App\Models\Jugendring;
use BackedEnum;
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
 * Jugendringe (Munus 1: Jugendringe, Präfix JUR). Sie haben keinen eigenen Namen, sondern heißen
 * nach Ebene (Katalog 37) und Ort.
 */
class JugendringResource extends Resource
{
    protected static ?string $model = Jugendring::class;

    protected static ?string $modelLabel = 'Jugendring';

    protected static ?string $pluralModelLabel = 'Jugendringe';

    protected static ?string $slug = 'jugendringe';

    protected static string|UnitEnum|null $navigationGroup = 'Stammdaten';

    protected static ?int $navigationSort = 30;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBuildingLibrary;

    public static function getRecordTitle(?Model $record): string
    {
        return $record instanceof Jugendring ? $record->bezeichnung() : static::getModelLabel();
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Jugendring')->columns(2)->columnSpanFull()->schema([
                Bausteine::katalogfeld('ebene', 'Ebene', Jugendring::KATALOG_EBENE)->required(),
                TextInput::make('ort')->label('Ort bzw. Gebiet')->maxLength(100),
                Bausteine::katalogfeld('bezirk', 'Bezirk', Jugendring::KATALOG_BEZIRK),
                Bausteine::homepage(),
                Toggle::make('aktuell')->label('Aktuell')->default(true),
                TextInput::make('zusatz')->label('Zusatz')->maxLength(255)->columnSpanFull(),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('ort')
            ->columns([
                Bausteine::katalogspalte('ebene', 'Ebene', Jugendring::KATALOG_EBENE),
                TextColumn::make('ort')->label('Ort bzw. Gebiet')->searchable()->sortable(),
                Bausteine::katalogspalte('bezirk', 'Bezirk', Jugendring::KATALOG_BEZIRK),
                Bausteine::homepagespalte(),
                Bausteine::aktuellspalte(),
                TextColumn::make('geaendert_am')->label('Geändert')->dateTime('d.m.Y H:i')->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                Bausteine::aktuellfilter(),
                Bausteine::katalogfilter('ebene', 'Ebene', Jugendring::KATALOG_EBENE),
                Bausteine::katalogfilter('bezirk', 'Bezirk', Jugendring::KATALOG_BEZIRK),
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
        return [...Bausteine::kontaktdaten(), PersonJugendringRelationManager::class, GemeindeJugendringRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => JugendringeListe::route('/'),
            'create' => JugendringAnlegen::route('/anlegen'),
            'view' => JugendringAnsehen::route('/{record}'),
            'edit' => JugendringBearbeiten::route('/{record}/bearbeiten'),
        ];
    }
}

<?php

namespace App\Filament\Resources\Organisationen;

use App\Filament\Buchhaltung\BuchungenRelationManager;
use App\Filament\Resources\Organisationen\Seiten\OrganisationAnlegen;
use App\Filament\Resources\Organisationen\Seiten\OrganisationAnsehen;
use App\Filament\Resources\Organisationen\Seiten\OrganisationBearbeiten;
use App\Filament\Resources\Organisationen\Seiten\OrganisationenListe;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Verknuepfungen\PersonOrganisationRelationManager;
use App\Models\Organisation;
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
use UnitEnum;

/**
 * Organisationen wie Firmen, Behörden oder Stiftungen (Munus 1: Organisationen). Rechtsform aus
 * Katalog 16, Art aus Katalog 15.
 */
class OrganisationResource extends Resource
{
    protected static ?string $model = Organisation::class;

    protected static ?string $modelLabel = 'Organisation';

    protected static ?string $pluralModelLabel = 'Organisationen';

    protected static ?string $slug = 'organisationen';

    protected static string|UnitEnum|null $navigationGroup = 'Stammdaten';

    protected static ?int $navigationSort = 40;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBuildingOffice2;

    protected static ?string $recordTitleAttribute = 'name';

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Organisation')->columns(2)->columnSpanFull()->schema([
                TextInput::make('name')->label('Name')->required()->maxLength(100),
                Bausteine::katalogfeld('art', 'Art', Organisation::KATALOG_ART)->required(),
                Bausteine::katalogfeld('rechtsform', 'Rechtsform', Organisation::KATALOG_RECHTSFORM),
                Bausteine::homepage(),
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
                Bausteine::katalogspalte('art', 'Art', Organisation::KATALOG_ART),
                Bausteine::katalogspalte('rechtsform', 'Rechtsform', Organisation::KATALOG_RECHTSFORM),
                Bausteine::homepagespalte(),
                Bausteine::aktuellspalte(),
                TextColumn::make('geaendert_am')->label('Geändert')->dateTime('d.m.Y H:i')->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                Bausteine::aktuellfilter(),
                Bausteine::katalogfilter('art', 'Art', Organisation::KATALOG_ART),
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
        return [...Bausteine::kontaktdaten(), PersonOrganisationRelationManager::class, BuchungenRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => OrganisationenListe::route('/'),
            'create' => OrganisationAnlegen::route('/anlegen'),
            'view' => OrganisationAnsehen::route('/{record}'),
            'edit' => OrganisationBearbeiten::route('/{record}/bearbeiten'),
        ];
    }
}

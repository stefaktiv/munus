<?php

namespace App\Filament\Resources\Verbaende;

use App\Filament\Resources\Verbaende\Seiten\VerbaendeListe;
use App\Filament\Resources\Verbaende\Seiten\VerbandAnlegen;
use App\Filament\Resources\Verbaende\Seiten\VerbandAnsehen;
use App\Filament\Resources\Verbaende\Seiten\VerbandBearbeiten;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Verknuepfungen\PersonVerbandRelationManager;
use App\Models\Verband;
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
 * Jugend- und Erwachsenenverbände (Munus 1: Verbände, Präfix VER); die Art kommt aus Katalog 42.
 */
class VerbandResource extends Resource
{
    protected static ?string $model = Verband::class;

    protected static ?string $modelLabel = 'Verband';

    protected static ?string $pluralModelLabel = 'Verbände';

    protected static ?string $slug = 'verbaende';

    protected static string|UnitEnum|null $navigationGroup = 'Stammdaten';

    protected static ?int $navigationSort = 20;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedFlag;

    protected static ?string $recordTitleAttribute = 'name';

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Verband')->columns(2)->columnSpanFull()->schema([
                TextInput::make('name')->label('Name')->required()->maxLength(100),
                TextInput::make('kuerzel')->label('Kürzel')->maxLength(10),
                Bausteine::katalogfeld('art', 'Art des Verbands', Verband::KATALOG_ART),
                Bausteine::homepage(),
                Toggle::make('zentralaustausch')->label('Zentralaustausch')
                    ->helperText('Daten werden mit der Zentrale des Verbands ausgetauscht.'),
                TextInput::make('zusatz')->label('Zusatz')->maxLength(255)->columnSpanFull(),
            ]),
            Section::make('App „Munus Freizeitanmeldung“')->columns(2)->columnSpanFull()->collapsible()
                ->description('Verbände mit eigener Onlinekomponente erscheinen in der Verbandsliste der App. Die Liste lädt die zentrale Onlinekomponente unter Verwaltung → Onlinekomponente hoch.')
                ->schema([
                    TextInput::make('online_adresse')->label('Adresse der Onlinekomponente')->url()->maxLength(255)
                        ->placeholder('https://anmeldung.example.org'),
                    Toggle::make('in_app_anzeigen')->label('In der App anzeigen')->inline(false),
                ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('name')
            ->columns([
                TextColumn::make('name')->label('Name')->searchable()->sortable(),
                TextColumn::make('kuerzel')->label('Kürzel')->searchable()->sortable(),
                Bausteine::katalogspalte('art', 'Art', Verband::KATALOG_ART),
                Bausteine::homepagespalte(),
                TextColumn::make('gemeinden_count')->label('Gemeinden')->counts('gemeinden')->toggleable(),
                TextColumn::make('geaendert_am')->label('Geändert')->dateTime('d.m.Y H:i')->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                Bausteine::katalogfilter('art', 'Art', Verband::KATALOG_ART),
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
        return [...Bausteine::kontaktdaten(), PersonVerbandRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => VerbaendeListe::route('/'),
            'create' => VerbandAnlegen::route('/anlegen'),
            'view' => VerbandAnsehen::route('/{record}'),
            'edit' => VerbandBearbeiten::route('/{record}/bearbeiten'),
        ];
    }
}

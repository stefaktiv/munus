<?php

namespace App\Filament\Resources\Buchungsschlagworte;

use App\Filament\Resources\Buchungsschlagworte\Seiten\BuchungsschlagworteVerwalten;
use App\Models\Buchungsschlagwort;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

/** Schlagworte, die Buchungen über Konten und Freizeiten hinweg zusammenfassen. */
class BuchungsschlagwortResource extends Resource
{
    protected static ?string $model = Buchungsschlagwort::class;

    protected static ?string $modelLabel = 'Schlagwort';

    protected static ?string $pluralModelLabel = 'Schlagworte';

    protected static ?string $slug = 'buchungsschlagworte';

    protected static string|UnitEnum|null $navigationGroup = 'Buchhaltung';

    protected static ?int $navigationSort = 70;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTag;

    protected static ?string $recordTitleAttribute = 'titel';

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(1)->components([
            TextInput::make('titel')->label('Bezeichnung')->required()->maxLength(250),
            TextInput::make('beschreibung')->label('Beschreibung')->maxLength(255),
            Toggle::make('aktuell')->label('Aktuell (wird zur Auswahl angeboten)')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('titel')
            ->paginated(false)
            ->columns([
                TextColumn::make('titel')->label('Bezeichnung')->searchable(),
                TextColumn::make('beschreibung')->label('Beschreibung')->wrap(),
                IconColumn::make('aktuell')->label('Aktuell')->boolean(),
            ])
            ->recordActions([
                EditAction::make()->iconButton(),
                DeleteAction::make()->iconButton(),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => BuchungsschlagworteVerwalten::route('/')];
    }
}

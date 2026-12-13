<?php

namespace App\Filament\Resources\Rechte;

use App\Filament\Resources\Rechte\Seiten\RechtBearbeiten;
use App\Filament\Resources\Rechte\Seiten\RechteListe;
use App\Models\Recht;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

/**
 * Rechte (Katalog 47). Sie entstehen nur durch Migrationen; hier lassen sich Bezeichnung und
 * Beschreibung anpassen. Das Kürzel ist fest, weil der Code darauf prüft.
 */
class RechtResource extends Resource
{
    protected static ?string $model = Recht::class;

    protected static ?string $modelLabel = 'Recht';

    protected static ?string $pluralModelLabel = 'Rechte';

    protected static ?string $slug = 'rechte';

    protected static string|UnitEnum|null $navigationGroup = 'Verwaltung';

    protected static ?int $navigationSort = 30;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedKey;

    protected static ?string $recordTitleAttribute = 'klartext';

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Recht')->columns(2)->schema([
                TextInput::make('kuerzel')->label('Kürzel')->disabled()->dehydrated(false),
                TextInput::make('klartext')->label('Bezeichnung')->required()->maxLength(255),
                Textarea::make('beschreibung')->label('Beschreibung')->columnSpanFull(),
                Toggle::make('inaktuell')->label('Nicht mehr aktuell (wirkt nicht mehr)'),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('wert')
            ->paginated(false)
            ->columns([
                TextColumn::make('klartext')->label('Bezeichnung')->searchable(),
                TextColumn::make('kuerzel')->label('Kürzel')->searchable()->fontFamily('mono'),
                TextColumn::make('rollen.klartext')->label('In Rollen')->badge(),
                IconColumn::make('inaktuell')->label('Nicht mehr aktuell')
                    ->icon(fn (bool $state): ?Heroicon => $state ? Heroicon::OutlinedNoSymbol : null)->color('gray'),
            ])
            ->recordActions([EditAction::make()]);
    }

    public static function getPages(): array
    {
        return [
            'index' => RechteListe::route('/'),
            'edit' => RechtBearbeiten::route('/{record}/bearbeiten'),
        ];
    }
}

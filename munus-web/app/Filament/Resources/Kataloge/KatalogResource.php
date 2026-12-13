<?php

namespace App\Filament\Resources\Kataloge;

use App\Filament\Resources\Kataloge\Beziehungen\WerteRelationManager;
use App\Filament\Resources\Kataloge\Seiten\KatalogBearbeiten;
use App\Filament\Resources\Kataloge\Seiten\KatalogeListe;
use App\Filament\Resources\Rechte\RechtResource;
use App\Filament\Resources\Rollen\RolleResource;
use App\Models\Katalog;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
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
 * Katalogverwaltung: Liste der Kataloge (Katalog 1) und je Katalog seine Werte.
 * Rechte (47) und Rollen (48) stehen in der Liste, werden aber auf eigenen Seiten gepflegt. Neue Kataloge entstehen nur durch das Programm.
 */
class KatalogResource extends Resource
{
    protected static ?string $model = Katalog::class;

    protected static ?string $modelLabel = 'Katalog';

    protected static ?string $pluralModelLabel = 'Kataloge';

    protected static ?string $slug = 'kataloge';

    protected static string|UnitEnum|null $navigationGroup = 'Verwaltung';

    protected static ?int $navigationSort = 5;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedListBullet;

    protected static ?string $recordTitleAttribute = 'klartext';

    public static function getRecordTitle(?Model $record): string
    {
        return $record instanceof Katalog ? "Katalog {$record->wert}: {$record->klartext}" : static::getModelLabel();
    }

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->where('wert', '!=', Katalog::KATALOGE);
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Katalog')->columns(3)->columnSpanFull()->schema([
                TextInput::make('wert')->label('Nummer')->disabled()->dehydrated(false),
                TextInput::make('klartext')->label('Bezeichnung')->required()->maxLength(255)->columnSpan(2),
                Textarea::make('beschreibung')->label('Beschreibung')->columnSpanFull(),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('klartext')
            ->paginated(false)
            ->columns([
                TextColumn::make('wert')->label('Nr.')->sortable(),
                TextColumn::make('klartext')->label('Katalog')->searchable()->sortable(),
                TextColumn::make('werte_count')->label('Werte')->counts('werte'),
                TextColumn::make('beschreibung')->label('Beschreibung')->limit(70)->wrap()->toggleable()
                    ->state(fn (Katalog $record): ?string => match ($record->wert) {
                        Katalog::RECHTE => 'Wird unter „Rechte“ gepflegt.',
                        Katalog::ROLLEN => 'Wird unter „Rollen“ gepflegt.',
                        default => $record->beschreibung,
                    }),
            ])
            ->recordUrl(fn (Katalog $record): string => static::adresse($record))
            ->recordActions([EditAction::make()->label('Öffnen')->url(fn (Katalog $record): string => static::adresse($record))]);
    }

    /** Rechte und Rollen werden auf ihren eigenen Seiten gepflegt. */
    public static function adresse(Katalog $katalog): string
    {
        return match ($katalog->wert) {
            Katalog::RECHTE => RechtResource::getUrl(),
            Katalog::ROLLEN => RolleResource::getUrl(),
            default => static::getUrl('edit', ['record' => $katalog]),
        };
    }

    public static function getRelations(): array
    {
        return [WerteRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => KatalogeListe::route('/'),
            'edit' => KatalogBearbeiten::route('/{record}'),
        ];
    }
}

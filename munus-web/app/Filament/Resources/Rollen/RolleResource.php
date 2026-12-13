<?php

namespace App\Filament\Resources\Rollen;

use App\Filament\Resources\Rollen\Seiten\RolleAnlegen;
use App\Filament\Resources\Rollen\Seiten\RolleBearbeiten;
use App\Filament\Resources\Rollen\Seiten\RollenListe;
use App\Models\Rolle;
use App\Support\Aussperrschutz;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use UnitEnum;

/**
 * Rollen (Katalog 48) mit ihren Rechten. Wer Rollen bearbeitet, kann Rechte verteilen;
 * deshalb braucht es dafür das Recht „benutzer.verwalten“.
 */
class RolleResource extends Resource
{
    protected static ?string $model = Rolle::class;

    protected static ?string $modelLabel = 'Rolle';

    protected static ?string $pluralModelLabel = 'Rollen';

    protected static ?string $slug = 'rollen';

    protected static string|UnitEnum|null $navigationGroup = 'Verwaltung';

    protected static ?int $navigationSort = 20;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUserGroup;

    protected static ?string $recordTitleAttribute = 'klartext';

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Rolle')->columns(2)->schema([
                TextInput::make('klartext')->label('Bezeichnung')->required()->maxLength(255),
                Toggle::make('inaktuell')->label('Nicht mehr aktuell (wirkt nicht mehr)')->inline(false),
                Textarea::make('beschreibung')->label('Beschreibung')->columnSpanFull(),
            ]),
            Section::make('Rechte')->schema([
                CheckboxList::make('rechte')->hiddenLabel()
                    ->relationship('rechte', 'klartext', fn (Builder $query) => $query->orderBy('wert'))
                    ->columns(2)->bulkToggleable()->searchable(),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('wert')
            ->columns([
                TextColumn::make('klartext')->label('Bezeichnung')->searchable()->sortable(),
                TextColumn::make('rechte_count')->label('Rechte')->counts('rechte'),
                TextColumn::make('benutzer_count')->label('Benutzer')->counts('benutzer'),
                IconColumn::make('inaktuell')->label('Nicht mehr aktuell')
                    ->icon(fn (bool $state): ?Heroicon => $state ? Heroicon::OutlinedNoSymbol : null)->color('gray'),
            ])
            ->recordActions([EditAction::make(), static::loeschenAktion()]);
    }

    /** Löschen mit Aussperrschutz: schlägt die Prüfung fehl, wird zurückgerollt. */
    public static function loeschenAktion(): DeleteAction
    {
        return DeleteAction::make()
            ->hidden(fn (Rolle $record): bool => $record->nicht_loeschbar)
            ->using(function (Rolle $record): bool {
                try {
                    DB::transaction(function () use ($record): void {
                        $record->delete();
                        Aussperrschutz::pruefen();
                    });
                } catch (ValidationException) {
                    Notification::make()->danger()->title('Nicht gelöscht')->body(Aussperrschutz::MELDUNG)->send();

                    return false;
                }

                return true;
            });
    }

    public static function getPages(): array
    {
        return [
            'index' => RollenListe::route('/'),
            'create' => RolleAnlegen::route('/anlegen'),
            'edit' => RolleBearbeiten::route('/{record}/bearbeiten'),
        ];
    }
}

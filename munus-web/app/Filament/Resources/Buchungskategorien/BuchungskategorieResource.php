<?php

namespace App\Filament\Resources\Buchungskategorien;

use App\Filament\Resources\Buchungskategorien\Seiten\BuchungskategorienVerwalten;
use App\Models\Buchungskategorie;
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
use Illuminate\Database\Eloquent\Model;
use UnitEnum;

/** Kategorien des Kontenrahmens (zweistellig). Die Konten stehen unter „Kontenrahmen“. */
class BuchungskategorieResource extends Resource
{
    protected static ?string $model = Buchungskategorie::class;

    protected static ?string $modelLabel = 'Buchungskategorie';

    protected static ?string $pluralModelLabel = 'Buchungskategorien';

    protected static ?string $slug = 'buchungskategorien';

    protected static string|UnitEnum|null $navigationGroup = 'Buchhaltung';

    protected static ?int $navigationSort = 60;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedFolder;

    protected static ?string $recordTitleAttribute = 'titel';

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('nummer')->label('Nummer')->integer()->required()->minValue(1)->maxValue(99)
                ->unique(ignoreRecord: true)
                ->validationMessages(['unique' => 'Diese Nummer ist schon vergeben.']),
            TextInput::make('titel')->label('Bezeichnung')->required()->maxLength(150),
            TextInput::make('zusatztext')->label('Zusatztext')->maxLength(255)->columnSpanFull(),
            Toggle::make('freizeiten')->label('Freizeiten wirken als Unterkonten'),
            Toggle::make('ausserhalb_euer')->label('Außerhalb der EÜR (alle Konten der Kategorie)'),
            Toggle::make('aktuell')->label('Aktuell (wird zur Auswahl angeboten)')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        $merkmal = fn (string $feld, string $titel): IconColumn => IconColumn::make($feld)->label($titel)
            ->getStateUsing(fn (Model $record): ?bool => $record->{$feld} ? true : null)
            ->icon(Heroicon::OutlinedCheck)->color('gray');

        return $table
            ->defaultSort('nummer')
            ->paginated(false)
            ->columns([
                TextColumn::make('nummer')->label('Nr.')->formatStateUsing(fn (int $state): string => sprintf('%02d', $state)),
                TextColumn::make('titel')->label('Bezeichnung')->searchable(),
                TextColumn::make('konten_count')->label('Konten')->counts('konten'),
                $merkmal('freizeiten', 'Freizeiten'),
                $merkmal('ausserhalb_euer', 'Außerhalb der EÜR'),
                IconColumn::make('aktuell')->label('Aktuell')->boolean(),
            ])
            ->recordActions([
                EditAction::make()->iconButton(),
                DeleteAction::make()->iconButton(),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => BuchungskategorienVerwalten::route('/')];
    }
}

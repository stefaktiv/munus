<?php

namespace App\Filament\Resources\Benutzer;

use App\Filament\Resources\Benutzer\Seiten\BenutzerAnlegen;
use App\Filament\Resources\Benutzer\Seiten\BenutzerBearbeiten;
use App\Filament\Resources\Benutzer\Seiten\BenutzerListe;
use App\Models\Benutzer;
use App\Models\Recht;
use App\Rules\Mailadresse;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Hash;
use UnitEnum;

/**
 * Benutzerverwaltung: Stammdaten, Startkennwort, Rollen und Einzelrechte. Benutzer werden
 * nicht gelöscht, sondern deaktiviert (sie stehen als Bearbeiter an vielen Datensätzen).
 */
class BenutzerResource extends Resource
{
    protected static ?string $model = Benutzer::class;

    protected static ?string $modelLabel = 'Benutzer';

    protected static ?string $pluralModelLabel = 'Benutzer';

    protected static ?string $slug = 'benutzer';

    protected static string|UnitEnum|null $navigationGroup = 'Verwaltung';

    protected static ?int $navigationSort = 10;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUsers;

    protected static ?string $recordTitleAttribute = 'nachname';

    public static function getRecordTitle(?Model $record): string
    {
        return $record instanceof Benutzer ? $record->name() : static::getModelLabel();
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Benutzer')->columns(2)->schema([
                TextInput::make('vorname')->label('Vorname')->required()->maxLength(50),
                TextInput::make('nachname')->label('Nachname')->required()->maxLength(100),
                TextInput::make('emailadresse')->label('E-Mail-Adresse (Anmeldename)')->rule(new Mailadresse)->required()
                    ->maxLength(150)->unique(ignoreRecord: true),
                Toggle::make('aktiv')->label('Aktiv (darf sich anmelden)')->default(true)->inline(false),
            ]),
            Section::make('Kennwort')->columns(2)->schema([
                TextInput::make('kennwort')
                    ->label(fn (string $operation): string => $operation === 'create' ? 'Startkennwort' : 'Neues Startkennwort')
                    ->helperText(fn (string $operation): ?string => $operation === 'create' ? null : 'Nur ausfüllen, um das Kennwort zurückzusetzen.')
                    ->password()->revealable()
                    ->required(fn (string $operation): bool => $operation === 'create')
                    ->minLength(8)
                    ->validationAttribute('Startkennwort')
                    ->autocomplete('new-password')
                    ->dehydrated(fn (?string $state): bool => filled($state))
                    ->dehydrateStateUsing(fn (string $state): string => Hash::make($state)),
                Toggle::make('kennwort_aendern')->label('Muss das Kennwort bei der nächsten Anmeldung ändern')
                    ->default(true)->inline(false),
            ]),
            Section::make('Berechtigungen')->columns(3)->columnSpanFull()
                ->description('Wirksam ist die Summe aus den Rechten der Rollen und den Einzelrechten.')
                ->schema([
                    CheckboxList::make('rollen')->label('Rollen')
                        ->relationship('rollen', 'klartext', fn (Builder $query) => $query->orderBy('wert'))
                        ->bulkToggleable(),
                    CheckboxList::make('rechte')->label('Einzelrechte')
                        ->relationship('rechte', 'klartext', fn (Builder $query) => $query->orderBy('wert'))
                        ->bulkToggleable()->searchable()->columns(2)->columnSpan(2),
                    Text::make(fn (?Benutzer $record): string => 'Wirksame Rechte: '.static::wirksameRechte($record))
                        ->visibleOn('edit')->columnSpanFull(),
                ]),
        ]);
    }

    /** Klartexte der wirksamen Rechte, zur Kontrolle beim Bearbeiten. */
    public static function wirksameRechte(?Benutzer $benutzer): string
    {
        if ($benutzer === null) {
            return 'keine';
        }

        $klartexte = Recht::query()->whereIn('kuerzel', $benutzer->rechteNeuLaden()->wirksameRechte())
            ->orderBy('wert')->pluck('klartext');

        return $klartexte->isEmpty() ? 'keine' : $klartexte->implode(', ');
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('nachname')
            ->columns([
                TextColumn::make('nachname')->label('Nachname')->searchable()->sortable(),
                TextColumn::make('vorname')->label('Vorname')->searchable()->sortable(),
                TextColumn::make('emailadresse')->label('E-Mail-Adresse')->searchable(),
                TextColumn::make('rollen.klartext')->label('Rollen')->badge(),
                TextColumn::make('zugangsschluessel_count')->label('Passkeys')->counts('zugangsschluessel')
                    ->formatStateUsing(fn (int $state): ?string => $state > 0 ? (string) $state : null)->placeholder('–'),
                IconColumn::make('aktiv')->label('Aktiv')->boolean(),
            ])
            ->filters([
                TernaryFilter::make('aktiv')->label('Aktiv'),
            ])
            ->recordActions([EditAction::make()]);
    }

    public static function getPages(): array
    {
        return [
            'index' => BenutzerListe::route('/'),
            'create' => BenutzerAnlegen::route('/anlegen'),
            'edit' => BenutzerBearbeiten::route('/{record}/bearbeiten'),
        ];
    }
}

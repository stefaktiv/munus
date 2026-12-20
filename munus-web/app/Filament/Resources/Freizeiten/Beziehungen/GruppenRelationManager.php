<?php

namespace App\Filament\Resources\Freizeiten\Beziehungen;

use App\Filament\Stammdaten\Bausteine;
use App\Models\Freizeit;
use App\Models\Gemeinde;
use App\Models\Person;
use App\Models\Ressource;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Components\Fieldset;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

/**
 * Gruppen einer Freizeit (Munus 1: Ressourcen der Kategorie 100) mit Gruppenleiter und
 * Gemeinde. Erscheint, wenn bei der Freizeit „Einteilung in Gruppen“ gesetzt ist oder schon
 * Gruppen bestehen.
 */
class GruppenRelationManager extends RelationManager
{
    protected static string $relationship = 'gruppenliste';

    protected static ?string $title = 'Gruppen';

    protected static ?string $modelLabel = 'Gruppe';

    protected static ?string $pluralModelLabel = 'Gruppen';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return $ownerRecord instanceof Freizeit && ($ownerRecord->gruppen || $ownerRecord->gruppenliste()->exists())
            && parent::canViewForRecord($ownerRecord, $pageClass);
    }

    public function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('titel')->label('Bezeichnung')->required()->maxLength(250),
            Bausteine::katalogfeld('zielgruppe', 'Für', Ressource::KATALOG_ZIELGRUPPE)->default(7)->required(),
            Select::make('person_id')->label('Gruppenleiter')
                ->relationship('person', 'nachname', fn (Builder $query) => $query->withoutTrashed())
                ->getOptionLabelFromRecordUsing(fn (Person $record): string => $record->auswahltext())
                ->searchable(['nachname', 'vorname', 'rufname']),
            Select::make('gemeinde_id')->label('Gemeinde')
                ->relationship('gemeinde', 'name', fn (Builder $query) => $query->withoutTrashed())
                ->getOptionLabelFromRecordUsing(fn (Gemeinde $record): string => $record->protokollhinweis())
                ->searchable(['name', 'ort'])->preload(),
            TextInput::make('beschreibung')->label('Beschreibung')->maxLength(255)->columnSpanFull(),
            self::platzfelder(),
            Toggle::make('aktuell')->label('Aktuell')->default(true)->inline(false),
            Fieldset::make('Onlineanmeldung')->columns(2)->columnSpanFull()->schema([
                TextInput::make('zugangscode')->label('Zugangscode für Gruppenleiter')->maxLength(50)
                    ->suffixAction(Action::make('zugangscode_erzeugen')->icon(Heroicon::OutlinedSparkles)->label('Code erzeugen')
                        ->action(fn (Set $set) => $set('zugangscode', Str::upper(Str::random(10)))))
                    ->helperText('Damit melden Gruppenleiter Teilnehmer ihrer Gruppe online an.'),
                Toggle::make('online_gesperrt')->label('Nicht online anbieten')->inline(false),
            ]),
        ]);
    }

    /** Plätze einer Gruppe oder Auswahlmöglichkeit (Munus 1: Res_max_*, Res_Geschlecht_egal, Res_nur_*). */
    public static function platzfelder(): Fieldset
    {
        return Fieldset::make('Plätze')->columns(3)->columnSpanFull()->schema([
            TextInput::make('max_gesamt')->label('Höchstens')->integer()->minValue(1)->helperText('Leer = unbegrenzt'),
            Toggle::make('geschlecht_egal')->label('Plätze unabhängig vom Geschlecht')->default(true)->live()->inline(false)->columnSpan(2),
            TextInput::make('max_maennlich')->label('Höchstens männlich')->integer()->minValue(0)->required()
                ->hidden(fn (Get $get): bool => (bool) $get('geschlecht_egal')),
            TextInput::make('max_weiblich')->label('Höchstens weiblich')->integer()->minValue(0)->required()
                ->hidden(fn (Get $get): bool => (bool) $get('geschlecht_egal'))
                ->rule(Bausteine::platzsumme('max_gesamt', 'max_maennlich')),
            Toggle::make('nur_maennlich')->label('Nur männlich')->inline(false),
            Toggle::make('nur_weiblich')->label('Nur weiblich')->inline(false),
        ]);
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['person', 'gemeinde']))
            ->columns([
                TextColumn::make('titel')->label('Gruppe')->weight('medium')->description(fn (Ressource $record): ?string => $record->beschreibung),
                TextColumn::make('person_id')->label('Gruppenleiter')->formatStateUsing(fn (Ressource $record): ?string => $record->person?->name()),
                TextColumn::make('gemeinde.name')->label('Gemeinde'),
                Bausteine::katalogspalte('zielgruppe', 'Für', Ressource::KATALOG_ZIELGRUPPE)->toggleable(),
                TextColumn::make('belegung')->label('Belegt')->state(fn (Ressource $record): string => $record->belegungstext()),
                IconColumn::make('aktuell')->label('Aktuell')->boolean(),
            ])
            ->headerActions([
                CreateAction::make()->label('Neu')->modalHeading('Gruppe anlegen')->modalSubmitActionLabel('Speichern')->createAnother(false)
                    ->mutateDataUsing(fn (array $data): array => [...$data, 'kategorie' => Ressource::KATEGORIE_GRUPPE]),
            ])
            ->recordActions([
                ViewAction::make()->iconButton()->hidden(fn (Ressource $record): bool => ! $this->isReadOnly() && (bool) auth()->user()?->can('update', $record)),
                EditAction::make()->iconButton()->modalHeading('Gruppe bearbeiten'),
                DeleteAction::make()->iconButton()->modalHeading('Gruppe löschen')
                    ->modalDescription(fn (Ressource $record): string => ($n = $record->zuordnungen()->count()) > 0
                        ? "Die Gruppe und die Zuordnung von {$n} Personen werden gelöscht." : 'Die Gruppe wird gelöscht.'),
            ])
            ->emptyStateHeading('Noch keine Gruppen')
            ->emptyStateDescription(null)
            ->paginated(false);
    }
}

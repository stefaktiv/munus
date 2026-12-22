<?php

namespace App\Filament\Resources\Qualifikationen;

use App\Filament\Resources\Personen\Beziehungen\QualifikationenRelationManager;
use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Resources\Qualifikationen\Seiten\QualifikationenVerwalten;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Stammdaten\Sprung;
use App\Models\Person;
use App\Models\Qualifikation;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\Select;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use UnitEnum;

/**
 * Alle Qualifikationen (Munus 1: Qualifikationsmenü) mit Reitern nach Gültigkeit; oben die
 * Prüfung der Kinderschutzschulungen für kommende Freizeiten.
 */
class QualifikationResource extends Resource
{
    protected static ?string $model = Qualifikation::class;

    protected static ?string $modelLabel = 'Qualifikation';

    protected static ?string $pluralModelLabel = 'Qualifikationen';

    protected static ?string $slug = 'qualifikationen';

    protected static string|UnitEnum|null $navigationGroup = 'Sonderfunktionen';

    protected static ?int $navigationSort = 11;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedAcademicCap;

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('person_id')->label('Person')->required()->columnSpanFull()
                ->relationship('person', 'nachname', fn (Builder $query) => $query->withoutTrashed())
                ->getOptionLabelFromRecordUsing(fn (Person $record): string => $record->auswahltext())
                ->searchable(['nachname', 'vorname', 'rufname']),
            ...QualifikationenRelationManager::felder(),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('gueltig_bis')
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['person', 'freizeit', 'verband']))
            ->columns([
                TextColumn::make('person.nachname')->label('Person')->weight('medium')->sortable()
                    ->formatStateUsing(fn (Qualifikation $record): string => $record->person?->auswahltext() ?? '?')
                    ->url(fn (Qualifikation $record): ?string => $record->person && ! $record->person->trashed() ? PersonResource::getUrl('edit', ['record' => $record->person]) : null)
                    ->searchable(['nachname', 'vorname', 'rufname']),
                Bausteine::katalogspalte('art', 'Qualifikation', Qualifikation::KATALOG_ART),
                Bausteine::katalogspalte('stufe', 'Stufe', Qualifikation::KATALOG_STUFE)->toggleable(),
                TextColumn::make('gueltig_bis')->label('Gültig')->sortable()
                    ->state(fn (Qualifikation $record): string => match (true) {
                        $record->gueltig_von && $record->gueltig_bis => $record->gueltig_von->format('d.m.Y').' – '.$record->gueltig_bis->format('d.m.Y'),
                        (bool) $record->gueltig_bis => 'bis '.$record->gueltig_bis->format('d.m.Y'),
                        (bool) $record->gueltig_von => 'ab '.$record->gueltig_von->format('d.m.Y'),
                        default => 'unbefristet',
                    })
                    ->color(fn (Qualifikation $record): ?string => $record->istGueltig() ? null : 'danger'),
                TextColumn::make('freizeit_id')->label('Erworben bei')->toggleable()
                    ->formatStateUsing(fn (Qualifikation $record): ?string => $record->freizeit?->protokollhinweis()),
                TextColumn::make('verband.name')->label('Ausgestellt durch')->toggleable(),
            ])
            ->filters([Bausteine::katalogfilter('art', 'Qualifikation', Qualifikation::KATALOG_ART)])
            ->recordActions([
                Sprung::zurPerson(),
                ViewAction::make()->iconButton()->hidden(fn (Qualifikation $record): bool => (bool) auth()->user()?->can('update', $record)),
                EditAction::make()->iconButton(),
                DeleteAction::make()->iconButton(),
            ])
            ->emptyStateHeading('Keine Qualifikationen');
    }

    public static function getPages(): array
    {
        return ['index' => QualifikationenVerwalten::route('/')];
    }
}

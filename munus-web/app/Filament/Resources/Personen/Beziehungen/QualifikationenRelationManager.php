<?php

namespace App\Filament\Resources\Personen\Beziehungen;

use App\Filament\Aktionen\Zentraldateiaktion;
use App\Filament\Concerns\NachPersonenreiter;
use App\Filament\Stammdaten\Bausteine;
use App\Models\Freizeit;
use App\Models\Qualifikation;
use App\Models\Verband;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;

/** Qualifikationen einer Person (Munus 1: Qualifikationen): Schulungen, Juleica, Führerscheine usw. */
class QualifikationenRelationManager extends RelationManager
{
    use NachPersonenreiter;

    protected static string $relationship = 'qualifikationen';

    protected static ?string $title = 'Qualifikationen';

    protected static ?string $modelLabel = 'Qualifikation';

    protected static ?string $pluralModelLabel = 'Qualifikationen';

    public function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components(self::felder());
    }

    /** Felder einer Qualifikation (auch für das Eintragen bei allen Teilnehmern einer Schulung). @return array<int, mixed> */
    public static function felder(bool $mitFreizeit = true): array
    {
        return [
            Bausteine::katalogfeld('art', 'Qualifikation', Qualifikation::KATALOG_ART)->required(),
            Bausteine::katalogfeld('stufe', 'Stufe', Qualifikation::KATALOG_STUFE),
            DatePicker::make('gueltig_von')->label('Gültig ab'),
            DatePicker::make('gueltig_bis')->label('Gültig bis')->afterOrEqual('gueltig_von')->helperText('Leer = unbefristet'),
            Select::make('verband_id')->label('Ausgestellt durch')
                ->options(fn (): array => Verband::query()->orderBy('name')->pluck('name', 'id')->all())->searchable(),
            ...($mitFreizeit ? [
                Select::make('freizeit_id')->label('Erworben bei')->searchable()
                    ->options(fn (): array => Freizeit::query()->orderByDesc('beginn')->get()
                        ->mapWithKeys(fn (Freizeit $f): array => [$f->id => $f->protokollhinweis()])->all()),
            ] : []),
            TextInput::make('hinweistext')->label('Hinweis')->maxLength(255)->columnSpanFull(),
        ];
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['freizeit', 'verband']))
            ->columns([
                Bausteine::katalogspalte('art', 'Qualifikation', Qualifikation::KATALOG_ART)->weight('medium'),
                Bausteine::katalogspalte('stufe', 'Stufe', Qualifikation::KATALOG_STUFE),
                TextColumn::make('gueltig_bis')->label('Gültig')
                    ->state(fn (Qualifikation $record): string => match (true) {
                        $record->gueltig_von && $record->gueltig_bis => $record->gueltig_von->format('d.m.Y').' – '.$record->gueltig_bis->format('d.m.Y'),
                        (bool) $record->gueltig_bis => 'bis '.$record->gueltig_bis->format('d.m.Y'),
                        (bool) $record->gueltig_von => 'ab '.$record->gueltig_von->format('d.m.Y'),
                        default => 'unbefristet',
                    })
                    ->color(fn (Qualifikation $record): ?string => $record->istGueltig() ? null : 'danger'),
                TextColumn::make('freizeit_id')->label('Erworben bei')->formatStateUsing(fn (Qualifikation $record): ?string => $record->freizeit?->protokollhinweis()),
                TextColumn::make('verband.name')->label('Ausgestellt durch')->toggleable()
                    ->description(fn (Qualifikation $record): ?string => $record->aus_zentraldatei ? 'aus der Zentraldatei: '.$record->aus_zentraldatei : null),
            ])
            ->headerActions([CreateAction::make()->label('Neu')->modalHeading('Qualifikation eintragen')->createAnother(false), Zentraldateiaktion::qualifikationen()])
            ->recordActions([
                ViewAction::make()->iconButton()->hidden(fn (Qualifikation $record): bool => ! $this->isReadOnly() && (bool) auth()->user()?->can('update', $record)),
                EditAction::make()->iconButton(),
                DeleteAction::make()->iconButton(),
            ])
            ->emptyStateHeading('Keine Qualifikationen')
            ->paginated(false);
    }
}

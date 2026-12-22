<?php

namespace App\Filament\Resources\Qualifikationen\Widgets;

use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Stammdaten\Sprung;
use App\Models\Anmeldung;
use App\Models\Freizeit;
use App\Models\Qualifikation;
use App\Qualifikationen\Kinderschutz;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Filament\Widgets\TableWidget;
use Illuminate\Database\Eloquent\Builder;

/** Mitarbeiter kommender Freizeiten ohne die geforderte Kinderschutzschulung (Einstellungen). */
class FehlendeKinderschutzschulungen extends TableWidget
{
    protected static bool $isLazy = false;

    protected int|string|array $columnSpan = 'full';

    protected static ?string $heading = 'Fehlende Kinderschutzschulungen für kommende Freizeiten';

    public static function canView(): bool
    {
        return (bool) auth()->user()?->can('viewAny', Qualifikation::class);
    }

    public function table(Table $table): Table
    {
        return $table
            ->query(fn (): Builder => Anmeldung::query()->whereKey(Kinderschutz::fehlende()->pluck('id'))->with(['person', 'freizeit'])
                ->orderBy(Freizeit::query()->select('beginn')->whereColumn('freizeiten.id', 'anmeldungen.freizeit_id')))
            ->columns([
                TextColumn::make('person_id')->label('Mitarbeiter')->formatStateUsing(fn (Anmeldung $record): string => $record->person?->auswahltext() ?? '?')
                    ->url(fn (Anmeldung $record): ?string => $record->person ? PersonResource::getUrl('edit', ['record' => $record->person]) : null),
                TextColumn::make('aufgaben')->label('Aufgabe')->placeholder('–')
                    ->state(fn (Anmeldung $record): ?string => implode(', ', $record->aufgabentexte()) ?: null),
                TextColumn::make('freizeit_id')->label('Freizeit')->formatStateUsing(fn (Anmeldung $record): string => $record->freizeit?->protokollhinweis() ?? '?')
                    ->url(fn (Anmeldung $record): ?string => $record->freizeit ? FreizeitResource::getUrl('edit', ['record' => $record->freizeit]) : null),
                TextColumn::make('erforderlich')->label('Erforderlich')->badge()->color('danger')
                    ->state(fn (Anmeldung $record): string => Kinderschutz::text($record)),
            ])
            ->recordActions([Sprung::zurPerson()])
            ->emptyStateHeading('Alle Mitarbeiter kommender Freizeiten haben die geforderte Schulung')
            ->emptyStateDescription('Welche Schulungen genügen, steht unter „Einstellungen“.')
            ->paginated([10, 25, 50]);
    }
}

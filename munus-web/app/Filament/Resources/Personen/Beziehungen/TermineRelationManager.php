<?php

namespace App\Filament\Resources\Personen\Beziehungen;

use App\Filament\Concerns\NachPersonenreiter;
use App\Filament\Resources\Kalender\KalendereintragResource;
use App\Filament\Stammdaten\Bausteine;
use App\Models\Kalendereintrag;
use Filament\Actions\Action;
use Filament\Actions\AttachAction;
use Filament\Actions\DetachAction;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/** Termine einer Person (Munus 1: Reiter „Termine“ im Person Menü). */
class TermineRelationManager extends RelationManager
{
    use NachPersonenreiter;

    protected static string $relationship = 'kalendereintraege';

    protected static ?string $inverseRelationship = 'personen';

    protected static ?string $title = 'Termine';

    protected static ?string $modelLabel = 'Termin';

    protected static ?string $pluralModelLabel = 'Termine';

    protected static ?string $recordTitleAttribute = 'titel';

    public function table(Table $table): Table
    {
        return $table
            ->defaultSort('beginn_datum', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with('ausnahmen'))
            ->columns([
                TextColumn::make('beginn_datum')->label('Beginn')->date('d.m.Y')->sortable()
                    ->description(fn (Kalendereintrag $record): string => $record->zeittext()),
                TextColumn::make('titel')->label('Titel')->searchable()->weight('medium')
                    ->description(fn (Kalendereintrag $record): ?string => $record->ort),
                Bausteine::katalogspalte('typ', 'Typ', Kalendereintrag::KATALOG_TYP),
                TextColumn::make('serie')->label('Serie')->wrap()->color('gray')
                    ->formatStateUsing(fn (Kalendereintrag $record): ?string => $record->serieText()),
            ])
            ->headerActions([
                Action::make('neu')->label('Neu')->icon(Heroicon::OutlinedPlus)
                    ->visible(fn (): bool => ! $this->isReadOnly() && (bool) auth()->user()?->can('create', Kalendereintrag::class))
                    ->url(fn (): string => KalendereintragResource::getUrl('create', ['person' => $this->getOwnerRecord()->getKey()])),
                AttachAction::make()->label('Vorhandenen Termin verknüpfen')->preloadRecordSelect()
                    ->recordSelectOptionsQuery(fn (Builder $query): Builder => $query->orderByDesc('beginn_datum'))
                    ->recordTitle(fn (Kalendereintrag $record): string => $record->protokollhinweis()),
            ])
            ->recordActions([
                Action::make('oeffnen')->label('Öffnen')->icon(Heroicon::OutlinedPencilSquare)->iconButton()
                    ->url(fn (Model $record): string => KalendereintragResource::getUrl('view', ['record' => $record])),
                DetachAction::make()->label('Verknüpfung lösen')->iconButton(),
            ])
            ->emptyStateHeading('Keine Termine');
    }
}

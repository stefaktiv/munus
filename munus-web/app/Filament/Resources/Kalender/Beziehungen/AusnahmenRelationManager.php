<?php

namespace App\Filament\Resources\Kalender\Beziehungen;

use App\Filament\Resources\Kalender\KalendereintragResource;
use App\Models\KalenderAusnahme;
use App\Models\Kalendereintrag;
use Filament\Actions\Action;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;

/**
 * Ausnahmen einer Serie (Munus 1: KalAusnahme): abgesagte und herausgelöste Termine. Sie
 * entstehen in der Terminliste; hier lassen sie sich rückgängig machen.
 */
class AusnahmenRelationManager extends RelationManager
{
    protected static string $relationship = 'ausnahmen';

    protected static ?string $title = 'Ausnahmen';

    protected static ?string $modelLabel = 'Ausnahme';

    protected static ?string $pluralModelLabel = 'Ausnahmen';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return $ownerRecord instanceof Kalendereintrag && $ownerRecord->serie;
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn ($query) => $query->with('ersatz'))
            ->columns([
                TextColumn::make('datum')->label('Termin am')->date('d.m.Y'),
                TextColumn::make('ersatz_id')->label('Stattdessen')
                    ->state(fn (KalenderAusnahme $record): string => $record->ersatz === null ? 'fällt aus'
                        : 'Einzeltermin am '.$record->ersatz->beginn_datum->format('d.m.Y').': '.$record->ersatz->titel)
                    ->url(fn (KalenderAusnahme $record): ?string => $record->ersatz ? KalendereintragResource::getUrl('view', ['record' => $record->ersatz]) : null),
            ])
            ->recordActions([
                Action::make('rueckgaengig')->label('Rückgängig')->icon(Heroicon::OutlinedArrowUturnLeft)->iconButton()
                    ->visible(fn (): bool => ! $this->isReadOnly() && (bool) auth()->user()?->can('update', $this->getOwnerRecord()))
                    ->requiresConfirmation()
                    ->modalDescription(fn (KalenderAusnahme $record): string => 'Der Termin am '.$record->datum->format('d.m.Y').' gehört wieder zur Serie.'
                        .($record->ersatz ? ' Der herausgelöste Einzeltermin wird gelöscht.' : ''))
                    ->action(fn (KalenderAusnahme $record) => DB::transaction(function () use ($record): void {
                        $ersatz = $record->ersatz;
                        $record->delete();
                        $ersatz?->delete();
                    })),
            ])
            ->emptyStateHeading('Keine Ausnahmen')
            ->emptyStateDescription('Einzelne Termine lassen sich in der Terminliste absagen oder herauslösen.')
            ->paginated(false);
    }
}

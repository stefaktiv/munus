<?php

namespace App\Filament\Resources\Freizeiten\Beziehungen;

use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Models\Mailversand;
use App\Models\MailversandEmpfaenger;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/** Reiter „Versandte Mails“: Mails an die Freizeitleitung zu dieser Freizeit. */
class MailversaendeRelationManager extends RelationManager
{
    protected static string $relationship = 'mailversaende';

    protected static ?string $title = 'Versandte Mails';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        $benutzer = auth()->user();

        return (bool) $benutzer?->darf('newsletter.versenden')
            || Mailversand::query()->where('freizeit_id', $ownerRecord->getKey())->where('benutzer_id', $benutzer?->id)->exists();
    }

    public function isReadOnly(): bool
    {
        return true;
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->with('benutzer')->withCount([
                'empfaenger',
                'empfaenger as gesendet_count' => fn (Builder $q) => $q->where('stand', MailversandEmpfaenger::GESENDET),
            ]))
            ->defaultSort('angelegt_am', 'desc')
            ->columns([
                TextColumn::make('angelegt_am')->label('Datum')->dateTime('d.m.Y H:i'),
                TextColumn::make('betreff')->label('Betreff')->limit(60),
                TextColumn::make('empfaenger')->label('Empfänger')
                    ->state(fn (Mailversand $record): string => $record->empfaenger()->pluck('name')->implode(', '))->limit(60),
                TextColumn::make('anhaenge')->label('Anhänge')
                    ->state(fn (Mailversand $record): string => ($n = $record->anhaenge()->count()) === 1 ? '1 Liste' : "{$n} Listen")
                    ->tooltip(fn (Mailversand $record): ?string => MailversandResource::anhangtext($record)),
                TextColumn::make('benutzer_id')->label('Von')->state(fn (Mailversand $record): ?string => $record->benutzer?->name()),
                TextColumn::make('gesendet_count')->label('Gesendet')->alignEnd()
                    ->state(fn (Mailversand $record): string => $record->gesendet_count.' von '.$record->empfaenger_count),
            ])
            ->recordUrl(fn (Mailversand $record): ?string => MailversandResource::canView($record) ? MailversandResource::getUrl('ansehen', ['record' => $record]) : null)
            ->emptyStateHeading('Noch keine Mails an die Freizeitleitung');
    }
}

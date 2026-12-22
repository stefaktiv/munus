<?php

namespace App\Filament\Resources\Mailversaende\Beziehungen;

use App\Models\MailversandEmpfaenger;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Livewire\Attributes\On;

class EmpfaengerRelationManager extends RelationManager
{
    protected static string $relationship = 'empfaenger';

    protected static ?string $title = 'Empfänger';

    public function isReadOnly(): bool
    {
        return true;
    }

    #[On('versand-aktualisiert')]
    public function aktualisieren(): void
    {
        $this->resetTable();
    }

    public function table(Table $table): Table
    {
        return $table
            ->defaultSort('id')
            ->columns([
                TextColumn::make('name')->label('Name')->searchable(),
                TextColumn::make('adresse')->label('E-Mail-Adresse')->searchable()
                    ->description(fn ($record): ?string => $record->kopie_an ? 'Kopie an '.$record->kopie_an : null),
                TextColumn::make('stand')->label('Stand')->badge()
                    ->formatStateUsing(fn (string $state): string => MailversandEmpfaenger::STAENDE[$state][0] ?? $state)
                    ->color(fn (string $state): string => MailversandEmpfaenger::STAENDE[$state][1] ?? 'gray'),
                TextColumn::make('gesendet_am')->label('Gesendet')->dateTime('d.m.Y H:i:s')->placeholder('–'),
                TextColumn::make('fehler')->label('Fehler')->limit(80)->tooltip(fn (MailversandEmpfaenger $record): ?string => $record->fehler)->placeholder('–'),
            ])
            ->filters([
                SelectFilter::make('stand')->label('Stand')
                    ->options(array_map(fn (array $s): string => $s[0], MailversandEmpfaenger::STAENDE)),
            ]);
    }
}

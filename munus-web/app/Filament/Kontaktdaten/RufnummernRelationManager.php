<?php

namespace App\Filament\Kontaktdaten;

use App\Models\Rufnummer;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Fieldset;
use Filament\Tables\Columns\TextColumn;

class RufnummernRelationManager extends KontaktdatenRelationManager
{
    protected static string $relationship = 'rufnummern';

    protected static ?string $title = 'Rufnummern';

    protected static ?string $modelLabel = 'Rufnummer';

    protected static ?string $pluralModelLabel = 'Rufnummern';

    protected function felder(): array
    {
        return [
            TextInput::make('landesvorwahl')->label('Landesvorwahl')->maxLength(10)->placeholder('nur im Ausland, z. B. +43'),
            TextInput::make('vorwahl')->label('Vorwahl')->maxLength(10)->placeholder('z. B. 07777 oder 0170'),
            TextInput::make('rufnummer')->label('Rufnummer')->maxLength(20)->required(),
            TextInput::make('durchwahl')->label('Durchwahl')->maxLength(10),
            Fieldset::make('Art')->columnSpanFull()->columns(4)->schema([
                Toggle::make('privat')->label('privat'),
                Toggle::make('dienstlich')->label('dienstlich'),
                Toggle::make('mobil')->label('mobil'),
                Toggle::make('fax')->label('Fax'),
            ]),
            Toggle::make('aktuell')->label('Rufnummer besteht noch')->default(true),
            TextInput::make('hinweistext')->label('Hinweis')->maxLength(255)->columnSpanFull(),
        ];
    }

    protected function spalten(): array
    {
        return [
            TextColumn::make('rufnummer')->label('Rufnummer')
                ->state(fn (Rufnummer $record): string => $record->bezeichnung())
                ->url(fn (Rufnummer $record): string => 'tel:'.preg_replace('/[^0-9+]/', '', $record->bezeichnung()))
                ->description(fn (Rufnummer $record): ?string => $record->hinweistext),
            TextColumn::make('art')->label('Art')->badge()->color('gray')
                ->state(fn (Rufnummer $record): array => $record->arten()),
        ];
    }

    protected function suchspalten(): array
    {
        return ['vorwahl', 'rufnummer'];
    }
}

<?php

namespace App\Filament\Kontaktdaten;

use App\Filament\Aktionen\Ueberweisungsaktion;
use App\Models\Konto;
use App\Rules\Iban;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Fieldset;
use Filament\Tables\Columns\TextColumn;

class KontenRelationManager extends KontaktdatenRelationManager
{
    protected static string $relationship = 'konten';

    protected static ?string $title = 'Konten';

    protected static ?string $modelLabel = 'Konto';

    protected static string $geschlecht = 'n';

    protected static ?string $pluralModelLabel = 'Konten';

    protected function felder(): array
    {
        return [
            TextInput::make('inhaber')->label('Kontoinhaber')->maxLength(100)->columnSpanFull(),
            TextInput::make('iban')->label('IBAN')->maxLength(50)
                ->formatStateUsing(fn (?string $state): ?string => Konto::ibanFormatiert($state))
                ->rule(new Iban),
            TextInput::make('bic')->label('BIC')->maxLength(20),
            TextInput::make('bank')->label('Bank')->maxLength(100),
            TextInput::make('bank_ort')->label('Ort der Bank')->maxLength(100),
            Fieldset::make('Alte Bankverbindung (vor der IBAN)')->columnSpanFull()->columns(3)->schema([
                TextInput::make('kontonummer')->label('Kontonummer')->maxLength(50),
                TextInput::make('blz')->label('BLZ')->maxLength(10),
                TextInput::make('bank_region')->label('Region der Bank')->maxLength(50),
            ]),
            Toggle::make('barkonto')->label('Barkonto'),
            Toggle::make('onlinebanking')->label('Onlinebanking'),
            Toggle::make('aktuell')->label('Konto besteht noch')->default(true),
            TextInput::make('zusatz')->label('Zusatz')->maxLength(255)->columnSpanFull(),
        ];
    }

    protected function spalten(): array
    {
        return [
            TextColumn::make('iban')->label('IBAN')
                ->state(fn (Konto $record): string => Konto::ibanFormatiert($record->iban) ?? ($record->barkonto ? 'Barkonto' : ($record->kontonummer ?? '')))
                ->fontFamily('mono'),
            TextColumn::make('bank')->label('Bank'),
            TextColumn::make('inhaber')->label('Kontoinhaber')->toggleable(),
        ];
    }

    protected function zusatzaktionen(): array
    {
        return [Ueberweisungsaktion::konto($this->getOwnerRecord())];
    }

    protected function suchspalten(): array
    {
        return ['iban', 'inhaber'];
    }
}

<?php

namespace App\Filament\Kontaktdaten;

use App\Models\Emailadresse;
use App\Rules\Mailadresse;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Fieldset;
use Filament\Tables\Columns\TextColumn;

class EmailadressenRelationManager extends KontaktdatenRelationManager
{
    protected static string $relationship = 'emailadressen';

    protected static ?string $title = 'E-Mail-Adressen';

    protected static ?string $modelLabel = 'E-Mail-Adresse';

    protected static ?string $pluralModelLabel = 'E-Mail-Adressen';

    protected function felder(): array
    {
        return [
            TextInput::make('adresse')->label('E-Mail-Adresse')->rule(new Mailadresse)->required()->maxLength(255)->columnSpanFull(),
            Fieldset::make('Art')->columnSpanFull()->columns(3)->schema([
                Toggle::make('privat')->label('privat'),
                Toggle::make('dienstlich')->label('dienstlich'),
                Toggle::make('verbandsadresse')->label('Adresse im Verband'),
            ]),
            Fieldset::make('Sperren')->columnSpanFull()->columns(3)->schema([
                Toggle::make('newslettersperre')->label('Keine Newsletter'),
                Toggle::make('sperre_mitarbeiteraktualisierung')->label('Keine Mitarbeiteraktualisierung'),
                Toggle::make('sperre_geburtstagsmails')->label('Keine Geburtstagsmails'),
            ]),
            Toggle::make('aktuell')->label('E-Mail-Adresse besteht noch')->default(true),
            TextInput::make('hinweistext')->label('Hinweis')->maxLength(255)->columnSpanFull(),
        ];
    }

    protected function spalten(): array
    {
        return [
            TextColumn::make('adresse')->label('E-Mail-Adresse')
                ->url(fn (Emailadresse $record): string => 'mailto:'.$record->adresse)
                ->description(fn (Emailadresse $record): ?string => $record->hinweistext),
            TextColumn::make('art')->label('Art')->badge()->color('gray')
                ->state(fn (Emailadresse $record): array => $record->arten()),
        ];
    }

    protected function suchspalten(): array
    {
        return ['adresse'];
    }
}

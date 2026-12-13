<?php

namespace App\Filament\Verknuepfungen;

use App\Filament\Stammdaten\Bausteine;
use App\Models\PersonJugendring;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Tables\Columns\TextColumn;

/** Person in einem Jugendring: hauptamtlicher Mitarbeiter (Funktion aus Katalog 39) oder Vertreter des Verbands. */
class PersonJugendringRelationManager extends VerknuepfungenRelationManager
{
    protected static string $relationship = 'personJugendring';

    protected static string $verknuepfung = PersonJugendring::class;

    protected function felder(): array
    {
        return [
            Bausteine::katalogfeld('funktion', 'Funktion', PersonJugendring::KATALOG_FUNKTION),
            Toggle::make('hauptamtlich')->label('Hauptamtlich beim Jugendring')->inline(false),
            Toggle::make('verbandsvertreter')->label('Vertritt den Verband im Jugendring')->live()->inline(false)->columnSpanFull(),
            self::datum('vertreter_seit', 'Vertreter seit')->visible(fn ($get): bool => (bool) $get('verbandsvertreter')),
            self::datum('vertreter_bis', 'Vertreter bis')->afterOrEqual('vertreter_seit')
                ->visible(fn ($get): bool => (bool) $get('verbandsvertreter')),
            TextInput::make('zusatz')->label('Zusatz')->maxLength(255)->columnSpanFull(),
            self::inaktuell(),
        ];
    }

    protected function spalten(): array
    {
        return [
            Bausteine::katalogspalte('funktion', 'Funktion', PersonJugendring::KATALOG_FUNKTION),
            self::merkmalspalte('merkmale', 'Merkmale', fn (PersonJugendring $record): array => array_keys(array_filter([
                'hauptamtlich' => $record->hauptamtlich,
                'Verbandsvertreter'.($record->vertreter_seit ? ' seit '.$record->vertreter_seit->format('d.m.Y') : '') => $record->verbandsvertreter,
            ]))),
            TextColumn::make('zusatz')->label('Zusatz')->wrap()->toggleable(),
            self::aktuellspalte(),
        ];
    }
}

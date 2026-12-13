<?php

namespace App\Filament\Verknuepfungen;

use App\Filament\Stammdaten\Bausteine;
use App\Models\PersonVerband;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Fieldset;
use Filament\Tables\Columns\TextColumn;

/** Person in einem Verband: Arbeitsbereich (Katalog 6), Funktion (Katalog 7), Vorstand, Hauptamt. */
class PersonVerbandRelationManager extends VerknuepfungenRelationManager
{
    protected static string $relationship = 'personVerband';

    protected static string $verknuepfung = PersonVerband::class;

    protected function felder(): array
    {
        return [
            Bausteine::katalogfeld('arbeitsbereich', 'Arbeitsbereich', PersonVerband::KATALOG_ARBEITSBEREICH),
            Bausteine::katalogfeld('funktion', 'Funktion', PersonVerband::KATALOG_FUNKTION),
            self::datum('seit', 'Seit'),
            Toggle::make('vorstand')->label('Im Vorstand')->inline(false),
            Fieldset::make('Hauptamt')->columns(2)->columnSpanFull()->schema([
                Toggle::make('hauptamtlich')->label('Hauptamtlich')->live()->inline(false),
                TextInput::make('stundenzahl')->label('Wochenstunden')->integer()->minValue(0)->maxValue(80)
                    ->visible(fn ($get): bool => (bool) $get('hauptamtlich')),
            ]),
            Fieldset::make('Wahl')->columns(2)->columnSpanFull()->schema([
                ...self::mitDatum('gewaehlt', 'Gewählt', 'letzte_wahl', 'Letzte Wahl'),
            ]),
            self::inaktuell(),
        ];
    }

    protected function spalten(): array
    {
        return [
            Bausteine::katalogspalte('arbeitsbereich', 'Arbeitsbereich', PersonVerband::KATALOG_ARBEITSBEREICH),
            Bausteine::katalogspalte('funktion', 'Funktion', PersonVerband::KATALOG_FUNKTION),
            self::merkmalspalte('merkmale', 'Merkmale', fn (PersonVerband $record): array => array_keys(array_filter([
                'Vorstand' => $record->vorstand,
                'hauptamtlich'.($record->stundenzahl ? " ({$record->stundenzahl} Std.)" : '') => $record->hauptamtlich,
                'gewählt'.($record->letzte_wahl ? ' '.$record->letzte_wahl->format('d.m.Y') : '') => $record->gewaehlt,
            ]))),
            TextColumn::make('seit')->label('Seit')->date('d.m.Y'),
            self::aktuellspalte(),
        ];
    }
}

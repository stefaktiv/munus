<?php

namespace App\Filament\Verknuepfungen;

use App\Models\GemeindeJugendring;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Fieldset;
use Filament\Tables\Columns\TextColumn;

/** Gemeinde in einem Jugendring: Mitgliedschaft und Vertretung. */
class GemeindeJugendringRelationManager extends VerknuepfungenRelationManager
{
    protected static string $relationship = 'gemeindeJugendring';

    protected static string $verknuepfung = GemeindeJugendring::class;

    protected static ?string $sortierung = 'mitgliedschaft_beendet';

    protected function felder(): array
    {
        return [
            Fieldset::make('Mitgliedschaft')->columns(2)->columnSpanFull()->schema([
                ...self::mitDatum('mitglied', 'Mitglied', 'mitglied_seit', 'Mitglied seit'),
                Toggle::make('mitgliedschaft_beantragt')->label('Mitgliedschaft beantragt')->inline(false)->columnSpanFull(),
                ...self::mitDatum('mitgliedschaft_beendet', 'Mitgliedschaft beendet', 'beendet_seit', 'Beendet seit'),
            ]),
            Toggle::make('alleiniger_vertreter')->label('Gemeinde vertritt den Verband allein')->inline(false)->columnSpanFull(),
            TextInput::make('weitere_vertreter')->label('Weitere Vertreter')->maxLength(255)->columnSpanFull(),
            TextInput::make('hinweistext')->label('Hinweis')->maxLength(255)->columnSpanFull(),
        ];
    }

    protected function spalten(): array
    {
        return [
            TextColumn::make('status')->label('Mitgliedschaft')->badge()
                ->state(fn (GemeindeJugendring $record): string => $record->status())
                ->color(fn (string $state): string => $state === 'Mitglied' ? 'success' : 'gray')
                ->description(fn (GemeindeJugendring $record): ?string => $record->mitglied && $record->mitglied_seit
                    ? 'seit '.$record->mitglied_seit->format('d.m.Y') : null),
            self::merkmalspalte('merkmale', 'Vertretung', fn (GemeindeJugendring $record): array => $record->alleiniger_vertreter ? ['alleiniger Vertreter'] : []),
            TextColumn::make('weitere_vertreter')->label('Weitere Vertreter')->wrap()->toggleable(),
            TextColumn::make('hinweistext')->label('Hinweis')->wrap()->toggleable(),
        ];
    }
}

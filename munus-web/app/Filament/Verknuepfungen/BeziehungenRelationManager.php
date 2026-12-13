<?php

namespace App\Filament\Verknuepfungen;

use App\Filament\Stammdaten\Bausteine;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\PersonBeziehung;
use Filament\Forms\Components\TextInput;
use Filament\Tables\Columns\TextColumn;
use Illuminate\Database\Eloquent\Model;

/**
 * Beziehungen einer Person zu anderen Personen (Katalog 41). Gelesen: „<Bezugsperson> ist
 * <Beziehung> von <Person>“. Das Gegenstück bei der anderen Person wird automatisch angelegt
 * und gepflegt.
 */
class BeziehungenRelationManager extends VerknuepfungenRelationManager
{
    protected static string $relationship = 'beziehungen';

    protected static string $verknuepfung = PersonBeziehung::class;

    public static function getTitle(Model $ownerRecord, string $pageClass): string
    {
        return 'Beziehungen';
    }

    protected function neuUeberschrift(string $resource): string
    {
        return 'Beziehung eintragen';
    }

    protected function felder(): array
    {
        $person = $this->getOwnerRecord();
        $name = $person instanceof Person ? trim($person->vorname.' '.$person->nachname) : 'dieser Person';

        return [
            Bausteine::katalogfeld('beziehung', 'ist … von '.$name, PersonBeziehung::KATALOG_BEZIEHUNG)->required()
                ->in(fn (): array => array_keys(array_filter(
                    Katalogwert::auswahl(PersonBeziehung::KATALOG_BEZIEHUNG),
                    fn (string $text, int $wert): bool => PersonBeziehung::gedreht($wert) !== null,
                    ARRAY_FILTER_USE_BOTH,
                )))
                ->helperText('Bei der anderen Person wird die Gegenrichtung automatisch eingetragen.'),
            self::inaktuell(),
            TextInput::make('hinweistext')->label('Hinweis')->maxLength(255)->columnSpanFull(),
        ];
    }

    protected function spalten(): array
    {
        return [
            TextColumn::make('beziehung')->label('Beziehung')
                ->formatStateUsing(fn (PersonBeziehung $record): string => 'ist '.$record->bezeichnung()),
            TextColumn::make('hinweistext')->label('Hinweis')->wrap()->toggleable(),
            self::aktuellspalte(),
        ];
    }
}

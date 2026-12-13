<?php

namespace App\Filament\Verknuepfungen;

use App\Filament\Stammdaten\Bausteine;
use App\Models\PersonOrganisation;
use Filament\Forms\Components\TextInput;
use Filament\Tables\Columns\TextColumn;

/** Person bei einer Organisation, Art aus Katalog 17 (Ansprechpartner, Geschäftsführer …). */
class PersonOrganisationRelationManager extends VerknuepfungenRelationManager
{
    protected static string $relationship = 'personOrganisation';

    protected static string $verknuepfung = PersonOrganisation::class;

    protected function felder(): array
    {
        return [
            Bausteine::katalogfeld('art', 'Art', PersonOrganisation::KATALOG_ART),
            self::inaktuell(),
            TextInput::make('zusatz')->label('Zusatz')->maxLength(255)->columnSpanFull(),
        ];
    }

    protected function spalten(): array
    {
        return [
            Bausteine::katalogspalte('art', 'Art', PersonOrganisation::KATALOG_ART),
            TextColumn::make('zusatz')->label('Zusatz')->wrap(),
            self::aktuellspalte(),
        ];
    }
}

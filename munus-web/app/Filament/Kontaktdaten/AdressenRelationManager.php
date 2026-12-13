<?php

namespace App\Filament\Kontaktdaten;

use App\Filament\Stammdaten\Bausteine;
use App\Models\Adresse;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Fieldset;
use Filament\Tables\Columns\TextColumn;

class AdressenRelationManager extends KontaktdatenRelationManager
{
    protected static string $relationship = 'adressen';

    protected static ?string $title = 'Adressen';

    protected static ?string $modelLabel = 'Adresse';

    protected static ?string $pluralModelLabel = 'Adressen';

    /** Werden beim Speichern aus der PLZ bestimmt (siehe Adresse::booted). */
    private const REGIONALE_FELDER = [
        'bundesland_schluessel' => 'Bundesland-Nr.', 'bundesland' => 'Bundesland',
        'regierungsbezirk_schluessel' => 'Bezirk-Nr.', 'regierungsbezirk' => 'Regierungsbezirk',
        'kreis_schluessel' => 'Kreis-Nr.', 'kreis' => 'Kreis',
        'kommune_schluessel' => 'Gemeindeschlüssel', 'kommune' => 'Politische Gemeinde',
    ];

    protected function felder(): array
    {
        return [
            TextInput::make('strasse')->label('Straße')->maxLength(100)->columnSpanFull(),
            TextInput::make('hausnummer_von')->label('Hausnummer')->integer()->minValue(0),
            TextInput::make('hausnummer_bis')->label('bis Hausnummer')->integer()->minValue(0),
            TextInput::make('hausnummer_zusatz')->label('Zusatz zur Hausnummer')->maxLength(10)->placeholder('z. B. a'),
            TextInput::make('plz')->label('PLZ')->maxLength(12),
            TextInput::make('ort')->label('Ort')->maxLength(50)->required(),
            Bausteine::katalogfeld('land', 'Land', Adresse::KATALOG_LAND)->default(Adresse::DEUTSCHLAND),
            TextInput::make('zusatz')->label('Adresszusatz')->maxLength(150)->placeholder('z. B. c/o, Postfach'),
            Toggle::make('aktuell')->label('Adresse besteht noch')->default(true),
            Toggle::make('newslettersperre')->label('Keine Newsletter per Post'),
            Fieldset::make('Regionale Zuordnung (automatisch aus der PLZ)')->columnSpanFull()->columns(4)->schema(
                collect(self::REGIONALE_FELDER)->map(fn (string $beschriftung, string $feld) => TextInput::make($feld)
                    ->label($beschriftung)->disabled()->dehydrated(false)->placeholder('–'))->values()->all()
            ),
        ];
    }

    protected function spalten(): array
    {
        return [
            TextColumn::make('strasse')->label('Straße')
                ->state(fn (Adresse $record): string => $record->strasseUndNummer())
                ->description(fn (Adresse $record): ?string => $record->zusatz),
            TextColumn::make('ort')->label('Ort')->state(fn (Adresse $record): string => $record->ortszeile()),
        ];
    }

    protected function suchspalten(): array
    {
        return ['strasse', 'plz', 'ort'];
    }
}

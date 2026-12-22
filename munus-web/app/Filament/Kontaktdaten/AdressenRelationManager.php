<?php

namespace App\Filament\Kontaktdaten;

use App\Filament\Resources\Personen\Seiten\PersonAnlegen;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Stammdaten\Sprung;
use App\Models\Adresse;
use App\Models\Person;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Fieldset;
use Filament\Schemas\Components\Grid;
use Filament\Tables\Columns\TextColumn;

class AdressenRelationManager extends KontaktdatenRelationManager
{
    protected static string $relationship = 'adressen';

    protected static ?string $title = 'Adressen';

    protected static ?string $modelLabel = 'Adresse';

    protected static ?string $pluralModelLabel = 'Adressen';

    /**
     * Werden beim Speichern aus der PLZ bestimmt (siehe Adresse::booted). Angezeigt werden nur die
     * Klartexte; die Schlüsselnummern bleiben für Filter und Statistik gespeichert.
     */
    private const REGIONALE_FELDER = [
        'bundesland' => 'Bundesland', 'regierungsbezirk' => 'Regierungsbezirk',
        'kreis' => 'Kreis', 'kommune' => 'Politische Gemeinde',
    ];

    protected function felder(): array
    {
        $spalten = fn (int $breit): array => ['default' => 12, 'md' => $breit];
        $vorschlag = $this->adressvorschlag();
        $istPlz = $vorschlag !== null && preg_match('/^\d{4,5}$/', $vorschlag) === 1;

        return [
            Grid::make(12)->columnSpanFull()->schema([
                TextInput::make('strasse')->label('Straße')->maxLength(100)->columnSpan($spalten(6)),
                TextInput::make('hausnummer_von')->label('Nr.')->integer()->minValue(0)->columnSpan($spalten(2)),
                TextInput::make('hausnummer_bis')->label('bis Nr.')->integer()->minValue(0)->columnSpan($spalten(2)),
                TextInput::make('hausnummer_zusatz')->label('Zusatz')->maxLength(10)->placeholder('z. B. a')->columnSpan($spalten(2)),
                TextInput::make('plz')->label('PLZ')->maxLength(12)->columnSpan($spalten(2))
                    ->default($istPlz ? $vorschlag : null),
                TextInput::make('ort')->label('Ort')->maxLength(50)->required()->columnSpan($spalten(6))
                    ->default($vorschlag !== null && ! $istPlz ? $vorschlag : null),
                Bausteine::katalogfeld('land', 'Land', Adresse::KATALOG_LAND)->default(Adresse::DEUTSCHLAND)->columnSpan($spalten(4)),
                TextInput::make('zusatz')->label('Adresszusatz')->maxLength(150)->placeholder('z. B. c/o, Postfach')->columnSpan($spalten(6)),
                Toggle::make('aktuell')->label('Adresse besteht noch')->default(true)->inline(false)->columnSpan($spalten(3)),
                Toggle::make('newslettersperre')->label('Keine Newsletter per Post')->inline(false)->columnSpan($spalten(3)),
            ]),
            Fieldset::make('Regionale Zuordnung (automatisch aus der PLZ)')->columnSpanFull()->columns(['default' => 1, 'sm' => 2, 'lg' => 4])->schema(
                collect(self::REGIONALE_FELDER)->map(fn (string $beschriftung, string $feld) => TextInput::make($feld)
                    ->label($beschriftung)->disabled()->dehydrated(false)->placeholder('–'))->values()->all()
            ),
        ];
    }

    /** Ort oder PLZ aus der Personensuche, solange die neu angelegte Person noch keine Adresse hat */
    private function adressvorschlag(): ?string
    {
        $vorschlag = session(PersonAnlegen::ADRESSVORSCHLAG);
        $inhaber = $this->getOwnerRecord();
        if (! is_array($vorschlag) || ! $inhaber instanceof Person || ($vorschlag['person_id'] ?? null) !== $inhaber->getKey()
            || $inhaber->adressen()->exists()) {
            return null;
        }

        return is_string($vorschlag['ort'] ?? null) ? $vorschlag['ort'] : null;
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

    protected function zusatzaktionen(): array
    {
        return [Sprung::zurKarte()];
    }

    protected function suchspalten(): array
    {
        return ['strasse', 'plz', 'ort'];
    }
}

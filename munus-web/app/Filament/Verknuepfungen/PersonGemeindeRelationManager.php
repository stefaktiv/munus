<?php

namespace App\Filament\Verknuepfungen;

use App\Filament\Pages\Mitarbeiterrueckmeldungen;
use App\Filament\Stammdaten\Bausteine;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;
use App\Online\Mitarbeiteraktualisierung;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Fieldset;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;

/**
 * Person in einer Gemeinde: bei der Person als Reiter „Gemeinden“, bei der Gemeinde als
 * „Personen“. Die Aufgaben (Katalog 35 und 36) werden direkt im Formular gepflegt.
 */
class PersonGemeindeRelationManager extends VerknuepfungenRelationManager
{
    protected static string $relationship = 'personGemeinde';

    protected static string $verknuepfung = PersonGemeinde::class;

    protected function felder(): array
    {
        return [
            Fieldset::make('Zugehörigkeit')->columns(2)->columnSpanFull()->schema([
                ...self::mitDatum('mitglied', 'Mitglied', 'mitglied_seit', 'Mitglied seit'),
                ...self::mitDatum('freundesliste', 'Freundesliste', 'freundesliste_seit', 'Auf der Freundesliste seit'),
                Toggle::make('dauerbesuch')->label('Besucht die Gemeinde')->inline(false),
            ]),
            Repeater::make('aufgaben')->label('Aufgaben in der Gemeinde')->relationship()
                ->columns(3)->columnSpanFull()->defaultItems(0)->addActionLabel('Aufgabe hinzufügen')
                ->itemLabel(fn (array $state): ?string => self::aufgabentitel($state))->collapsible()
                ->schema([
                    Bausteine::katalogfeld('funktion', 'Aufgabe', PersonGemeindeAufgabe::KATALOG_FUNKTION)->required()->live(),
                    Bausteine::katalogfeld('art', 'Art der Mitarbeit', PersonGemeindeAufgabe::KATALOG_ART)->required(),
                    TextInput::make('funktion_freitext')->label('Bezeichnung')->maxLength(50)
                        ->visible(fn ($get): bool => (int) $get('funktion') === PersonGemeindeAufgabe::FUNKTION_FREITEXT),
                    self::datum('beginn', 'Beginn'),
                    self::datum('ende', 'Ende')->afterOrEqual('beginn'),
                    Toggle::make('inaktuell')->label('Nicht mehr aktuell')->inline(false),
                ]),
            TextInput::make('sonstige_aufgabe')->label('Sonstige Aufgabe')->maxLength(255)->columnSpanFull(),
            TextInput::make('quelle')->label('Quelle')->maxLength(255)->placeholder('z. B. Gemeindeliste, Telefonat'),
            self::inaktuell(),
            TextInput::make('hinweistext')->label('Hinweis')->maxLength(255)->columnSpanFull(),
        ];
    }

    protected function spalten(): array
    {
        return [
            self::merkmalspalte('arten', 'Zugehörigkeit', fn (PersonGemeinde $record): array => $record->arten()),
            TextColumn::make('aufgabenliste')->label('Aufgaben')->listWithLineBreaks()->wrap()
                ->state(fn (PersonGemeinde $record): array => [
                    ...$record->aufgaben->where('inaktuell', false)->map->bezeichnung()->values()->all(),
                    ...($record->sonstige_aufgabe ? [$record->sonstige_aufgabe] : []),
                ]),
            TextColumn::make('aktualisierung')->label('Aktualisierung')->toggleable()->placeholder('–')->listWithLineBreaks()
                ->state(fn (PersonGemeinde $record): array => array_values(array_filter([
                    $record->aktualisierung_bestaetigt_am ? 'bestätigt am '.$record->aktualisierung_bestaetigt_am->format('d.m.Y') : null,
                    filled($record->rueckmeldecode) && $record->aktualisierung_angefragt_am
                        ? 'angefragt am '.$record->aktualisierung_angefragt_am->format('d.m.Y') : null,
                ]))),
            TextColumn::make('hinweistext')->label('Hinweis')->toggleable()->wrap(),
            self::aktuellspalte(),
        ];
    }

    /** Zusätzlich: Person um Aktualisierung ihrer Angaben bitten (Stufe A5c) */
    protected function zeilenaktionen(): array
    {
        return [
            Mitarbeiterrueckmeldungen::anfrageaktion('aktualisierung')->label('Aktualisierung anfragen')->iconButton()
                ->icon(Heroicon::OutlinedPaperAirplane)
                ->hidden(fn (PersonGemeinde $record): bool => $this->isReadOnly() || $record->inaktuell)
                ->modalDescription(fn (PersonGemeinde $record): ?string => Mitarbeiteraktualisierung::hinderungsgrund($record))
                ->schema(Mitarbeiterrueckmeldungen::mailfelder())
                ->fillForm(['betreff' => Mitarbeiteraktualisierung::BETREFF, 'text' => Mitarbeiteraktualisierung::TEXT])
                ->action(fn (PersonGemeinde $record, array $data) => Mitarbeiterrueckmeldungen::anfragen(collect([$record->loadMissing(['person', 'gemeinde'])]), $data)),
            ...parent::zeilenaktionen(),
        ];
    }

    /** @param  array<string, mixed>  $zustand */
    private static function aufgabentitel(array $zustand): ?string
    {
        if (empty($zustand['funktion'])) {
            return null;
        }

        return (new PersonGemeindeAufgabe)->forceFill([
            'funktion' => (int) $zustand['funktion'], 'art' => $zustand['art'] ?? null,
            'funktion_freitext' => $zustand['funktion_freitext'] ?? null,
        ])->bezeichnung();
    }
}

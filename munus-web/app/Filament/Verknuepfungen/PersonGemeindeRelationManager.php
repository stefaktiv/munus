<?php

namespace App\Filament\Verknuepfungen;

use App\Filament\Pages\Mitarbeiterrueckmeldungen;
use App\Filament\Stammdaten\Bausteine;
use App\Models\Gemeinde;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;
use App\Online\Mitarbeiteraktualisierung;
use App\Online\Uebersichtsblatt;
use Filament\Actions\Action;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Schemas\Components\Fieldset;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;
use Symfony\Component\HttpFoundation\StreamedResponse;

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
            Action::make('uebersichtsblatt')->label('Übersichtsblatt (PDF)')->iconButton()->icon(Heroicon::OutlinedDocumentText)->color('gray')
                ->tooltip('Übersichtsblatt der Gemeindemitarbeit zum Ausdrucken, z. B. für Mitarbeiter ohne E-Mail-Adresse')
                ->hidden(fn (PersonGemeinde $record): bool => $record->inaktuell || (bool) $record->person?->anonymisiert)
                ->action(fn (PersonGemeinde $record) => self::blaetter(collect([$record->loadMissing(['person', 'gemeinde'])]))),
            ...parent::zeilenaktionen(),
        ];
    }

    public function table(Table $table): Table
    {
        $table = parent::table($table);
        if (! $this->getOwnerRecord() instanceof Gemeinde) {
            return $table;
        }

        return $table->headerActions([...array_values($table->getHeaderActions()),
            Action::make('uebersichtsblaetter')->label('Übersichtsblätter')->icon(Heroicon::OutlinedDocumentText)->color('gray')
                ->modalHeading('Übersichtsblätter der Gemeindemitarbeit')->modalSubmitActionLabel('PDF erstellen')
                ->modalDescription('Ein Brief je Mitarbeiter mit den gespeicherten Angaben und Platz für Korrekturen. Ist die Onlinekomponente eingerichtet, '
                    .'kommt ein QR-Code zum Ändern dazu; die Rückmeldung erscheint dann unter „Mitarbeiterrückmeldungen“.')
                ->schema([
                    Toggle::make('ohne_mail')->label('Nur Mitarbeiter ohne E-Mail-Adresse')->default(true),
                    Toggle::make('mit_aufgabe')->label('Nur mit laufender Aufgabe')->default(true),
                ])
                ->action(function (array $data) {
                    $zuordnungen = PersonGemeinde::query()->with(['person', 'gemeinde'])
                        ->where('gemeinde_id', $this->getOwnerRecord()->getKey())->where('inaktuell', false)
                        ->when($data['mit_aufgabe'] ?? true, fn (Builder $q) => $q->whereHas('aufgaben', fn (Builder $a) => $a->where('inaktuell', false)))
                        ->get()
                        ->filter(fn (PersonGemeinde $z): bool => $z->person !== null && ! (($data['ohne_mail'] ?? true) && Mitarbeiteraktualisierung::mailadresse($z->person) !== null))
                        ->sortBy(fn (PersonGemeinde $z): string => $z->person->nachname.' '.$z->person->vorname)->values();

                    return self::blaetter($zuordnungen);
                }),
        ]);
    }

    /** @param  Collection<int, PersonGemeinde>  $zuordnungen */
    private static function blaetter(Collection $zuordnungen): ?StreamedResponse
    {
        $ergebnis = app(Uebersichtsblatt::class)->erstellen($zuordnungen, auth()->user(),
            mitQr: (bool) auth()->user()?->darf('daten.aendern'));
        if ($ergebnis['pdf'] === null) {
            Notification::make()->warning()->title('Kein Übersichtsblatt erstellt')->body('Keine passende aktuelle Gemeindemitarbeit gefunden.')->send();

            return null;
        }
        if ($ergebnis['ohne_qr'] !== []) {
            Notification::make()->warning()->title('Ohne QR-Code')
                ->body('Die Onlinekomponente war nicht erreichbar; ohne QR-Code: '.implode(', ', $ergebnis['ohne_qr']))->send();
        }
        $pdf = $ergebnis['pdf'];

        return response()->streamDownload(fn () => print ($pdf), Uebersichtsblatt::dateiname($zuordnungen), ['Content-Type' => 'application/pdf']);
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

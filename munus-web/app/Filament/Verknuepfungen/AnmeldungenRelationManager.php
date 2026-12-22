<?php

namespace App\Filament\Verknuepfungen;

use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Aktionen\Vorlagenaktionen;
use App\Filament\Anmeldungen\Anmeldungsaktionen;
use App\Filament\Buchhaltung\Loeschsperre;
use App\Filament\Resources\Anmeldungen\AnmeldungResource;
use App\Filament\Resources\Personen\Beziehungen\QualifikationenRelationManager;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Stammdaten\Sprung;
use App\Filament\Versand\Bestaetigungsaktion;
use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Fuehrungszeugnis;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Qualifikation;
use App\Models\Ressource;
use App\Qualifikationen\Kinderschutz;
use App\Versand\Teilnahmezertifikat;
use Closure;
use Filament\Actions\Action;
use Filament\Actions\ActionGroup;
use Filament\Actions\BulkAction;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\DateTimePicker;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Schemas\Components\Fieldset;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\Tabs\Tab;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Carbon;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Teilnehmer und Mitarbeiter einer Freizeit (Munus 1: PersFZ). Bei der Freizeit zeigt der
 * Reiter „Teilnehmer“ nur Teilnehmer (und Begleitpersonen), unterteilt nach Angemeldeten,
 * Warteliste und Absagen; die Mitarbeiter haben einen eigenen Reiter (MitarbeiterRelationManager).
 * Bei der Person heißt der Reiter „Freizeiten“ und zeigt alle Anmeldungen.
 *
 * Neue Teilnehmer kommen auf die Warteliste, wenn kein Platz mehr frei ist. Passt das Alter
 * nicht, gibt es nur einen Hinweis.
 */
class AnmeldungenRelationManager extends VerknuepfungenRelationManager
{
    protected static string $relationship = 'anmeldungen';

    protected static string $verknuepfung = Anmeldung::class;

    protected static ?string $sortierung = null;

    /** Bei der Freizeit: nur Mitarbeiter (eigener Reiter) statt nur Teilnehmer */
    protected static bool $nurMitarbeiter = false;

    public static function getTitle(Model $ownerRecord, string $pageClass): string
    {
        return $ownerRecord instanceof Freizeit ? (static::$nurMitarbeiter ? 'Mitarbeiter' : 'Teilnehmer') : 'Freizeiten';
    }

    /** Teilnehmer- bzw. Mitarbeiterreiter der Freizeit */
    private function aufGruppeBeschraenken(Builder $query): Builder
    {
        return static::$nurMitarbeiter ? $query->mitarbeiter() : $query->teilnehmer();
    }

    private function beiFreizeit(): bool
    {
        return $this->getOwnerRecord() instanceof Freizeit;
    }

    protected function felder(): array
    {
        $mitarbeiter = fn (Get $get): bool => (int) $get('status') >= Anmeldung::STATUS_MITARBEITER;
        // Munus 1: Spätere Anreise und frühere Abreise liegen innerhalb der Freizeit.
        $zeitraum = fn (Get $get): Closure => function (string $attribute, mixed $wert, Closure $fehler) use ($get): void {
            $freizeit = $this->beiFreizeit() ? $this->getOwnerRecord() : Freizeit::withTrashed()->find($get('freizeit_id'));
            if (blank($wert) || ! $freizeit instanceof Freizeit) {
                return;
            }
            $zeitpunkt = Carbon::parse($wert);
            if ($freizeit->beginn && $zeitpunkt->lt($freizeit->beginn)) {
                $fehler('Liegt vor dem Beginn der Freizeit ('.$freizeit->beginn->format('d.m.Y H:i').' Uhr).');
            } elseif ($freizeit->ende && $zeitpunkt->gt($freizeit->ende)) {
                $fehler('Liegt nach dem Ende der Freizeit ('.$freizeit->ende->format('d.m.Y H:i').' Uhr).');
            }
        };

        return [
            Bausteine::katalogfeld('status', 'Als', Anmeldung::KATALOG_STATUS)->required()->live()
                ->default(fn (): int => static::$nurMitarbeiter ? Anmeldung::STATUS_MITARBEITER : Anmeldung::STATUS_TEILNEHMER),
            DateTimePicker::make('angemeldet_am')->label('Angemeldet am')
                ->seconds(false)->default(fn () => now()),
            CheckboxList::make('aufgaben')->label('Aufgaben')->columns(4)->columnSpanFull()
                ->options(fn (?Anmeldung $record): array => self::aufgabenauswahl($record))
                ->visible($mitarbeiter),
            Toggle::make('warteliste')->label('Auf der Warteliste')->inline(false)
                ->helperText('Neue Teilnehmer kommen automatisch auf die Warteliste, wenn kein Platz mehr frei ist.')
                ->hidden($mitarbeiter),
            Fieldset::make('Zeitraum')->columns(2)->columnSpanFull()->schema([
                DateTimePicker::make('spaetere_anreise')->label('Spätere Anreise')->seconds(false)
                    ->rule($zeitraum)->helperText('Eine Anreise zum Beginn der Freizeit wird nicht gespeichert.'),
                DateTimePicker::make('fruehere_abreise')->label('Frühere Abreise')->seconds(false)
                    ->rule($zeitraum)->afterOrEqual('spaetere_anreise'),
            ]),
            Fieldset::make('Weitere Angaben')->columns(2)->columnSpanFull()->schema([
                Toggle::make('gruppenanmeldung')->label('Gruppenanmeldung')->live()->inline(false),
                TextInput::make('gruppenanmeldung_durch')->label('Angemeldet durch')->maxLength(255)
                    ->visible(fn (Get $get): bool => (bool) $get('gruppenanmeldung')),
                Bausteine::katalogfeld('aufmerksam', 'Aufmerksam geworden durch', Anmeldung::KATALOG_AUFMERKSAM),
                TextInput::make('quelle')->label('Quelle')->maxLength(255),
                TextInput::make('hinweistext')->label('Hinweis')->maxLength(255),
                Toggle::make('anwesend')->label('Anwesend')->inline(false),
            ]),
        ];
    }

    /** Aktuelle Aufgaben plus die schon eingetragenen. @return array<int, string> */
    private static function aufgabenauswahl(?Anmeldung $anmeldung): array
    {
        return Katalogwert::query()->withoutGlobalScopes()->where('katalog', Anmeldung::KATALOG_AUFGABE)
            ->where(fn (Builder $q) => $q->where('inaktuell', false)->orWhereIn('wert', $anmeldung->aufgaben ?? []))
            ->orderBy('wert')->pluck('klartext', 'wert')->all();
    }

    protected function spalten(): array
    {
        $freizeit = $this->beiFreizeit() ? $this->getOwnerRecord() : null;

        $mitarbeiterreiter = $freizeit instanceof Freizeit && static::$nurMitarbeiter;

        return [
            ...($freizeit instanceof Freizeit ? [
                TextColumn::make('alter')->label('Alter')
                    ->state(fn (Anmeldung $record): ?int => $freizeit->alterBeiBeginn($record->person))
                    ->color(fn (Anmeldung $record): ?string => self::altersHinweis($freizeit, $record) ? 'warning' : null)
                    ->tooltip(fn (Anmeldung $record): ?string => self::altersHinweis($freizeit, $record) ? 'Alter passt nicht zur Freizeit' : null),
            ] : []),
            ...($mitarbeiterreiter ? [
                TextColumn::make('aufgaben_text')->label('Aufgaben')->wrap()->placeholder('–')
                    ->state(fn (Anmeldung $record): ?string => implode(', ', $record->aufgabentexte()) ?: null),
                TextColumn::make('zeitraum')->label('Dabei')->placeholder('ganze Zeit')
                    ->state(fn (Anmeldung $record): ?string => self::zeitraumText($record)),
                TextColumn::make('kinderschutz')->label('Kinderschutz')->badge()
                    ->state(fn (Anmeldung $record): ?string => Kinderschutz::erforderlich($record) === [] ? null
                        : (Kinderschutz::erfuellt($record) ? 'geschult' : 'fehlt'))
                    ->color(fn (?string $state): string => $state === 'fehlt' ? 'danger' : 'success')
                    ->tooltip(fn (Anmeldung $record): ?string => Kinderschutz::erforderlich($record) === [] ? null : 'Nötig: '.Kinderschutz::text($record)),
            ] : [
                Bausteine::katalogspalte('status', 'Als', Anmeldung::KATALOG_STATUS)
                    ->description(fn (Anmeldung $record): ?string => implode(', ', $record->aufgabentexte()) ?: null),
            ]),
            TextColumn::make('stand')->label('Stand')->badge()
                ->state(fn (Anmeldung $record): string => Anmeldung::STAENDE[$record->stand()][0])
                ->color(fn (Anmeldung $record): string => Anmeldung::STAENDE[$record->stand()][1])
                ->tooltip(fn (Anmeldung $record): ?string => match ($record->stand()) {
                    'abgesagt' => trim(($record->absage_am?->format('d.m.Y') ?? '').' '.($record->absage_grund ?? '')) ?: null,
                    'storniert' => $record->stornierung_am ? 'am '.$record->stornierung_am->format('d.m.Y') : null,
                    default => null,
                }),
            TextColumn::make('fuehrungszeugnis')->label('Führungszeugnis')->badge()
                ->state(fn (Anmeldung $record): ?string => ($stand = $record->fuehrungszeugnisStand()) ? Fuehrungszeugnis::STAENDE[$stand][0] : null)
                ->color(fn (Anmeldung $record): string => Fuehrungszeugnis::STAENDE[$record->fuehrungszeugnisStand() ?? 'gueltig'][1])
                ->visible(fn (): bool => self::siehtFuehrungszeugnisse() && (! $freizeit instanceof Freizeit || $freizeit->fuehrungszeugnis_erforderlich)),
            TextColumn::make('gruppe')->label('Gruppe')->toggleable()
                ->state(fn (Anmeldung $record): ?string => $record->ressourcen->where('kategorie', Ressource::KATEGORIE_GRUPPE)->pluck('titel')->join(', ') ?: null)
                ->visible(fn (): bool => ! $freizeit instanceof Freizeit || $freizeit->gruppen || $freizeit->gruppenliste()->exists()),
            TextColumn::make('optionen')->label('Optionen')->badge()->color('gray')->toggleable(isToggledHiddenByDefault: true)
                ->state(fn (Anmeldung $record): array => $record->ressourcen->where('kategorie', Ressource::KATEGORIE_AUSWAHL)->pluck('titel')->all()),
            TextColumn::make('offen_betrag')->label('Offen')->alignEnd()->toggleable()
                ->formatStateUsing(fn ($state): string => Buchung::euro((float) $state))
                ->color(fn ($state): ?string => (float) $state > 0 ? 'danger' : ((float) $state < 0 ? 'warning' : 'success'))
                ->tooltip(fn ($state): ?string => (float) $state < 0 ? 'Guthaben' : null)
                ->visible(fn (): bool => self::siehtBuchhaltung()),
            TextColumn::make('angemeldet_am')->label('Angemeldet')->dateTime('d.m.Y H:i')->sortable(),
        ];
    }

    /** Abweichender Zeitraum eines Mitarbeiters, z. B. „ab 12.07. 18:00“ oder „bis 14.07.“ */
    private static function zeitraumText(Anmeldung $anmeldung): ?string
    {
        $format = fn ($zeit): string => $zeit->format($zeit->format('H:i') === '00:00' ? 'd.m.' : 'd.m. H:i');

        return implode(' ', array_filter([
            $anmeldung->spaetere_anreise ? 'ab '.$format($anmeldung->spaetere_anreise) : null,
            $anmeldung->fruehere_abreise ? 'bis '.$format($anmeldung->fruehere_abreise) : null,
        ])) ?: null;
    }

    private static function siehtBuchhaltung(): bool
    {
        return (bool) auth()->user()?->can('viewAny', Buchung::class);
    }

    private static function siehtFuehrungszeugnisse(): bool
    {
        return (bool) auth()->user()?->can('viewAny', Fuehrungszeugnis::class);
    }

    private static function altersHinweis(Freizeit $freizeit, Anmeldung $anmeldung): bool
    {
        return ! $anmeldung->istMitarbeiter() && $freizeit->passtAlter($anmeldung->person) === false;
    }

    public function table(Table $table): Table
    {
        $table = parent::table($table);

        if ($this->beiFreizeit()) {
            $table->toolbarActions([
                Bestaetigungsaktion::sammel(),
                Vorlagenaktionen::anmeldungen($this->getOwnerRecord()),
                // Munus 1: „Freizeitbrief versandt“ im Freizeitmenü
                BulkAction::make('freizeitbrief')->label('Freizeitbrief versandt')->icon(Heroicon::OutlinedEnvelopeOpen)
                    ->authorize(fn (): bool => (bool) auth()->user()?->can('update', $this->getOwnerRecord()))
                    ->modalHeading('Freizeitbrief als versandt vermerken')->modalSubmitActionLabel('Vermerken')
                    ->schema([self::datum('freizeitbrief_am', 'Versandt am')->default(today())->required()])
                    ->action(function (Collection $records, array $data): void {
                        foreach ($records as $anmeldung) {
                            $anmeldung->update(['freizeitbrief' => true, 'freizeitbrief_am' => $data['freizeitbrief_am']]);
                        }
                        Notification::make()->success()->title('Bei '.$records->count().' Anmeldungen vermerkt')->send();
                    })
                    ->deselectRecordsAfterCompletion(),
                // Munus 1: Berichte 500 und 501 (Schulungszertifikat)
                BulkAction::make('zertifikat')->label('Teilnahmezertifikat')->icon(Heroicon::OutlinedTrophy)
                    ->modalHeading('Teilnahmezertifikat für die ausgewählten Personen')->modalSubmitActionLabel('Erstellen')->modalWidth('2xl')
                    ->fillForm(fn (): array => Teilnahmezertifikat::vorbelegung($this->getOwnerRecord()))
                    ->schema([
                        TextInput::make('ueberschrift')->label('Überschrift')->required()->maxLength(60),
                        TextInput::make('untertitel')->label('Untertitel')->maxLength(200),
                        Textarea::make('text')->label('Text')->required()->rows(3)->maxLength(1000)
                            ->helperText('Platzhalter: '.implode(', ', array_keys(Teilnahmezertifikat::PLATZHALTER))),
                        Textarea::make('inhalte')->label('Inhalte (z. B. Themen der Schulung)')->rows(4)->maxLength(3000),
                        Grid::make(2)->schema([
                            TextInput::make('ort')->label('Ort')->maxLength(100),
                            self::datum('datum', 'Datum'),
                            TextInput::make('unterzeichner')->label('Unterschrift von')->maxLength(100),
                            TextInput::make('funktion')->label('Funktion')->maxLength(100),
                        ]),
                    ])
                    ->action(function (Collection $records, array $data): StreamedResponse {
                        $inhalt = Teilnahmezertifikat::pdf($records->load(['person', 'freizeit.verband']), $data);

                        return response()->streamDownload(fn () => print ($inhalt), Teilnahmezertifikat::dateiname($this->getOwnerRecord()), ['Content-Type' => 'application/pdf']);
                    }),
                BulkAction::make('qualifikation')->label('Qualifikation eintragen')->icon(Heroicon::OutlinedAcademicCap)
                    ->authorize(fn (): bool => (bool) auth()->user()?->can('create', Qualifikation::class))
                    ->modalHeading('Qualifikation bei den ausgewählten Personen eintragen')->modalSubmitActionLabel('Eintragen')
                    ->schema(QualifikationenRelationManager::felder(false))
                    ->fillForm(fn (): array => ['gueltig_von' => $this->getOwnerRecord()->ende?->toDateString(), 'verband_id' => $this->getOwnerRecord()->verband_id])
                    ->action(function (Collection $records, array $data): void {
                        foreach ($records as $anmeldung) {
                            Qualifikation::query()->create([...$data, 'person_id' => $anmeldung->person_id, 'freizeit_id' => $anmeldung->freizeit_id]);
                        }
                        Notification::make()->success()->title('Bei '.$records->count().' Personen eingetragen')->send();
                    })
                    ->deselectRecordsAfterCompletion(),
            ]);
            $table->filters([
                SelectFilter::make('geschlecht')->label('Geschlecht')
                    ->options(fn (): array => Katalogwert::auswahl(Person::KATALOG_GESCHLECHT))
                    ->query(fn (Builder $query, array $data): Builder => blank($data['value'] ?? null) ? $query
                        : $query->whereHas('person', fn (Builder $p) => $p->where('geschlecht', (int) $data['value']))),
                SelectFilter::make('gruppe')->label('Gruppe')
                    ->options(fn (): array => $this->getOwnerRecord()->gruppenliste()->pluck('titel', 'id')->all())
                    ->query(fn (Builder $query, array $data): Builder => blank($data['value'] ?? null) ? $query
                        : $query->whereHas('ressourcen', fn (Builder $r) => $r->whereKey($data['value']))),
                Filter::make('offen')->label('Noch nicht vollständig bezahlt')->toggle()
                    ->visible(fn (): bool => self::siehtBuchhaltung())
                    ->query(fn (Builder $query): Builder => $query->whereRaw(Teilnehmerkonto::offenSql().' > 0')),
            ]);
        }

        // Ein Klick auf die Zeile öffnet die Seite der Anmeldung (Munus 1: Anmeldemenü).
        $zurAnmeldung = fn (Anmeldung $record): string => AnmeldungResource::getUrl('bearbeiten', ['record' => $record]);
        $table->getColumn('gegenseite')?->url($zurAnmeldung);
        $table->recordUrl($zurAnmeldung);

        return $table->modifyQueryUsing(fn (Builder $query) => $query->with(['person', 'freizeit', 'ressourcen'])
            ->when($this->beiFreizeit(), fn (Builder $q) => $this->aufGruppeBeschraenken($q))
            ->when($this->beiFreizeit() && static::$nurMitarbeiter, fn (Builder $q) => $q->with('person.qualifikationen'))
            ->when(self::siehtBuchhaltung(), fn (Builder $q) => $q->when($q->getQuery()->columns === null, fn (Builder $s) => $s->select('anmeldungen.*'))
                ->selectRaw(Teilnehmerkonto::offenSql().' as offen_betrag'))
            ->reorder()->when($this->beiFreizeit(),
                fn (Builder $q) => $q->orderBy('warteliste')->orderBy('angemeldet_am')->orderBy('id'),
                fn (Builder $q) => $q->orderByDesc(Freizeit::query()->select('beginn')->whereColumn('freizeiten.id', 'anmeldungen.freizeit_id'))))
            ->emptyStateHeading($this->beiFreizeit() ? 'Noch niemand angemeldet' : 'Bei keiner Freizeit angemeldet');
    }

    /** @return array<string, Tab> */
    public function getTabs(): array
    {
        if (! $this->beiFreizeit()) {
            return [];
        }
        // Filament übergibt die Abfrage nur an einen Parameter namens $query.
        $filter = [
            'teilnehmer' => fn (Builder $query): Builder => $query->teilnehmer()->angemeldet(),
            'warteliste' => fn (Builder $query): Builder => $query->teilnehmer()->aufWarteliste(),
            'mitarbeiter' => fn (Builder $query): Builder => $query->mitarbeiter()->gueltig(),
        ];
        $anzahl = fn (string $reiter): int => $filter[$reiter]($this->getOwnerRecord()->anmeldungen()->getQuery())->count();
        $reiter = static::$nurMitarbeiter
            ? ['mitarbeiter' => Tab::make('Angemeldet')->modifyQueryUsing($filter['mitarbeiter'])->badge($anzahl('mitarbeiter'))]
            : [
                'teilnehmer' => Tab::make('Teilnehmer')->modifyQueryUsing($filter['teilnehmer'])->badge($anzahl('teilnehmer')),
                'warteliste' => Tab::make('Warteliste')->modifyQueryUsing($filter['warteliste'])
                    ->badge($anzahl('warteliste'))->badgeColor('warning'),
            ];

        return [
            ...$reiter,
            'abgesagt' => Tab::make('Abgesagt und storniert')
                ->modifyQueryUsing(fn (Builder $query): Builder => $query->where(fn (Builder $w) => $w->where('absage', true)->orWhere('stornierung', true))),
            'alle' => Tab::make('Alle'),
        ];
    }

    protected function neuAktion(string $resource): CreateAction
    {
        return parent::neuAktion($resource)
            ->label($this->beiFreizeit() ? 'Anmelden' : 'Neu')
            ->modalHeading($this->beiFreizeit() ? 'Person anmelden' : 'Bei einer Freizeit anmelden')
            ->after(function (Anmeldung $record): void {
                $this->belegungAktualisieren();
                Anmeldungsaktionen::fuehrungszeugnisHinweis($record);
            })
            ->mutateDataUsing(function (array $data): array {
                $daten = [...$data, $this->eigeneSpalte() => $this->getOwnerRecord()->getKey()];
                $freizeit = Freizeit::withTrashed()->find($daten['freizeit_id'] ?? null);
                $person = Person::withTrashed()->find($daten['person_id'] ?? null);
                if (! $freizeit || ! $person) {
                    return $data;
                }
                if ($person->freizeitsperre) {
                    Notification::make()->danger()->title('Freizeitsperre')
                        ->body('Für '.$person->name().' ist eine Freizeitsperre eingetragen.')->persistent()->send();
                }
                $istTeilnehmer = (int) ($data['status'] ?? Anmeldung::STATUS_TEILNEHMER) < Anmeldung::STATUS_MITARBEITER;
                if ($istTeilnehmer && $freizeit->passtAlter($person) === false) {
                    Notification::make()->warning()->title('Das Alter passt nicht zur Freizeit')
                        ->body($person->name().' ist zu Beginn '.$freizeit->alterBeiBeginn($person).' Jahre alt (Freizeit: '.$freizeit->alter().').')
                        ->send();
                }
                $warteliste = (bool) ($data['warteliste'] ?? false);
                $abgemeldet = ($data['absage'] ?? false) || ($data['stornierung'] ?? false);
                if ($istTeilnehmer && ! $warteliste && ! $abgemeldet && ! $freizeit->hatPlatzFuer($person->geschlecht)) {
                    $data['warteliste'] = true;
                    Notification::make()->warning()->title('Kein Platz mehr frei')
                        ->body($person->name().' steht auf der Warteliste.')->persistent()->send();
                }

                return $data;
            });
    }

    protected function zeilenaktionen(): array
    {
        return [
            Sprung::zurPerson(),
            Action::make('oeffnen')->label('Öffnen')->iconButton()->icon(Heroicon::OutlinedArrowTopRightOnSquare)
                ->url(fn (Anmeldung $record): string => AnmeldungResource::getUrl('bearbeiten', ['record' => $record])),
            ActionGroup::make([
                Bestaetigungsaktion::einzeln(),
                Anmeldungsaktionen::teilnehmerkonto(),
                Anmeldungsaktionen::gruppe(),
                Anmeldungsaktionen::optionen(),
                ...Anmeldungsaktionen::statusaktionen(),
                Anmeldungsaktionen::befreien(),
                Anmeldungsaktionen::befreiungAufheben(),
                DeleteAction::make()->label('Entfernen')->icon(Heroicon::OutlinedTrash)
                    ->modalHeading('Anmeldung entfernen')
                    ->modalDescription('Die Anmeldung wird gelöscht. Wer nicht mitfährt, wird besser abgesagt oder storniert; dann bleibt es nachvollziehbar.')
                    ->before(fn (DeleteAction $action, Anmeldung $record) => Loeschsperre::pruefen($action, $record))
                    ->after(fn () => $this->belegungAktualisieren()),
            ])->tooltip('Weitere Aktionen'),
        ];
    }

    /** Belegung oben auf der Freizeitseite neu berechnen. */
    private function belegungAktualisieren(): void
    {
        $this->dispatch('belegung-aktualisieren');
    }
}

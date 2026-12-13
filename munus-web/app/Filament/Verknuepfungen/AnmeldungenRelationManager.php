<?php

namespace App\Filament\Verknuepfungen;

use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Aktionen\Vorlagenaktionen;
use App\Filament\Buchhaltung\Loeschsperre;
use App\Filament\Resources\Personen\Beziehungen\QualifikationenRelationManager;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Versand\Bestaetigungsaktion;
use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Fuehrungszeugnis;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Qualifikation;
use App\Models\Ressource;
use App\Versand\Teilnahmezertifikat;
use Closure;
use Filament\Actions\Action;
use Filament\Actions\ActionGroup;
use Filament\Actions\BulkAction;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\DateTimePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Infolists\Components\RepeatableEntry;
use Filament\Infolists\Components\RepeatableEntry\TableColumn;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Schemas\Components\Fieldset;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Tabs\Tab;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Support\Enums\Alignment;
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
 * Teilnehmer und Mitarbeiter einer Freizeit (Munus 1: PersFZ). Bei der Freizeit heißt der
 * Reiter „Teilnehmer“ und ist nach Teilnehmern, Warteliste, Mitarbeitern und Absagen
 * unterteilt, bei der Person heißt er „Freizeiten“.
 *
 * Neue Teilnehmer kommen auf die Warteliste, wenn kein Platz mehr frei ist. Passt das Alter
 * nicht, gibt es nur einen Hinweis.
 */
class AnmeldungenRelationManager extends VerknuepfungenRelationManager
{
    protected static string $relationship = 'anmeldungen';

    protected static string $verknuepfung = Anmeldung::class;

    protected static ?string $sortierung = null;

    public static function getTitle(Model $ownerRecord, string $pageClass): string
    {
        return $ownerRecord instanceof Freizeit ? 'Teilnehmer' : 'Freizeiten';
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
                ->default(fn (): int => $this->activeTab === 'mitarbeiter' ? Anmeldung::STATUS_MITARBEITER : Anmeldung::STATUS_TEILNEHMER),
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
            Fieldset::make('Absage und Stornierung')->columns(3)->columnSpanFull()->schema([
                Toggle::make('absage')->label('Absage durch den Veranstalter')->live()->inline(false),
                self::datum('absage_am', 'am')->visible(fn (Get $get): bool => (bool) $get('absage')),
                TextInput::make('absage_grund')->label('Grund')->maxLength(255)->visible(fn (Get $get): bool => (bool) $get('absage')),
                Toggle::make('stornierung')->label('Storniert')->live()->inline(false),
                self::datum('stornierung_am', 'am')->visible(fn (Get $get): bool => (bool) $get('stornierung')),
                self::datum('stornierung_bestaetigt_am', 'Bestätigt am')->visible(fn (Get $get): bool => (bool) $get('stornierung')),
            ]),
            Fieldset::make('Schriftverkehr')->columns(3)->columnSpanFull()->schema([
                ...self::mitDatum('teilnahmebestaetigung', 'Teilnahmebestätigung', 'teilnahmebestaetigung_am', 'am'),
                Toggle::make('teilnahmebestaetigung_per_post')->label('per Post')->inline(false)
                    ->visible(fn (Get $get): bool => (bool) $get('teilnahmebestaetigung')),
                ...self::mitDatum('freizeitbrief', 'Freizeitbrief verschickt', 'freizeitbrief_am', 'am'),
                Toggle::make('elternbestaetigung')->label('Elternbestätigung liegt vor')->inline(false),
                self::datum('elternbestaetigung_angefordert_am', 'Elternbestätigung angefordert am'),
                DateTimePicker::make('empfang_bestaetigt_am')->label('Empfang per Link bestätigt am')->native(false)
                    ->displayFormat('d.m.Y H:i')->seconds(false)->disabled()->dehydrated(false)
                    ->visible(fn (?Anmeldung $record): bool => $record?->empfang_bestaetigt_am !== null),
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

        return [
            ...($freizeit instanceof Freizeit ? [
                TextColumn::make('alter')->label('Alter')
                    ->state(fn (Anmeldung $record): ?int => $freizeit->alterBeiBeginn($record->person))
                    ->color(fn (Anmeldung $record): ?string => self::altersHinweis($freizeit, $record) ? 'warning' : null)
                    ->tooltip(fn (Anmeldung $record): ?string => self::altersHinweis($freizeit, $record) ? 'Alter passt nicht zur Freizeit' : null),
                Bausteine::katalogspalte('person.geschlecht', 'Geschlecht', Person::KATALOG_GESCHLECHT),
            ] : []),
            Bausteine::katalogspalte('status', 'Als', Anmeldung::KATALOG_STATUS)
                ->description(fn (Anmeldung $record): ?string => implode(', ', $record->aufgabentexte()) ?: null),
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
                SelectFilter::make('gruppe')->label('Gruppe')
                    ->options(fn (): array => $this->getOwnerRecord()->gruppenliste()->pluck('titel', 'id')->all())
                    ->query(fn (Builder $query, array $data): Builder => blank($data['value'] ?? null) ? $query
                        : $query->whereHas('ressourcen', fn (Builder $r) => $r->whereKey($data['value']))),
                Filter::make('offen')->label('Noch nicht vollständig bezahlt')->toggle()
                    ->visible(fn (): bool => self::siehtBuchhaltung())
                    ->query(fn (Builder $query): Builder => $query->whereRaw(Teilnehmerkonto::offenSql().' > 0')),
            ]);
        }

        return $table->modifyQueryUsing(fn (Builder $query) => $query->with(['person', 'freizeit', 'ressourcen'])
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

        return [
            'teilnehmer' => Tab::make('Teilnehmer')->modifyQueryUsing($filter['teilnehmer'])->badge($anzahl('teilnehmer')),
            'warteliste' => Tab::make('Warteliste')->modifyQueryUsing($filter['warteliste'])
                ->badge($anzahl('warteliste'))->badgeColor('warning'),
            'mitarbeiter' => Tab::make('Mitarbeiter')->modifyQueryUsing($filter['mitarbeiter'])->badge($anzahl('mitarbeiter')),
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
                $stand = $record->fuehrungszeugnisStand();
                if (self::siehtFuehrungszeugnisse() && in_array($stand, ['fehlt', 'abgelaufen', 'laeuft_ab', 'gesperrt'], true)) {
                    Notification::make()->warning()->persistent()->title('Führungszeugnis: '.Fuehrungszeugnis::STAENDE[$stand][0])
                        ->body(match ($stand) {
                            'fehlt' => $record->person->name().' muss für diese Freizeit noch ein Führungszeugnis vorlegen.',
                            'abgelaufen' => 'Das Führungszeugnis von '.$record->person->name().' ist zu Beginn der Freizeit älter als fünf Jahre.',
                            'laeuft_ab' => 'Das Führungszeugnis von '.$record->person->name().' ist älter als vier Jahre und läuft bald ab.',
                            'gesperrt' => 'Im Führungszeugnis von '.$record->person->name().' ist eine Verurteilung nach § 72a Abs. 1 SGB VIII eingetragen.',
                        })->send();
                }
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
            ViewAction::make()->iconButton()->hidden(fn (Model $record): bool => ! $this->isReadOnly() && (bool) auth()->user()?->can('update', $record)),
            EditAction::make()->iconButton()->after(fn () => $this->belegungAktualisieren()),
            ActionGroup::make([
                Bestaetigungsaktion::einzeln(),
                self::teilnehmerkontoAktion(),
                Action::make('auswahl')->label('Gruppe und Optionen')->icon(Heroicon::OutlinedSquares2x2)
                    ->visible(fn (Anmeldung $record): bool => $record->freizeit->ressourcen()->where('aktuell', true)->exists() || $record->zuordnungen()->exists())
                    ->authorize(fn (Anmeldung $record): bool => (bool) auth()->user()?->can('update', $record))
                    ->modalHeading(fn (Anmeldung $record): string => 'Gruppe und Optionen: '.$record->person->name())
                    ->modalSubmitActionLabel('Speichern')
                    ->fillForm(fn (Anmeldung $record): array => self::auswahlStand($record))
                    ->schema(fn (Anmeldung $record): array => self::auswahlfelder($record))
                    ->action(function (Anmeldung $record, array $data): void {
                        self::auswahlSpeichern($record, $data);
                        Notification::make()->success()->title('Gespeichert')->send();
                    }),
                Action::make('befreien')->label('Vom Führungszeugnis befreien')->icon(Heroicon::OutlinedShieldExclamation)
                    ->visible(fn (Anmeldung $record): bool => in_array($record->fuehrungszeugnisStand(), ['fehlt', 'abgelaufen', 'laeuft_ab'], true))
                    ->authorize(fn (): bool => (bool) auth()->user()?->darf('fuehrungszeugnisse.schreiben'))
                    ->requiresConfirmation()->modalHeading('Vom Führungszeugnis befreien')
                    ->modalDescription(fn (Anmeldung $record): string => $record->person->name().' muss für diese Freizeit kein Führungszeugnis vorlegen.')
                    ->action(function (Anmeldung $record): void {
                        $record->update(['fuehrungszeugnis_befreit' => true]);
                        Notification::make()->success()->title('Befreit')->send();
                    }),
                Action::make('befreiungAufheben')->label('Befreiung vom Führungszeugnis aufheben')->icon(Heroicon::OutlinedShieldCheck)
                    ->visible(fn (Anmeldung $record): bool => $record->fuehrungszeugnis_befreit)
                    ->authorize(fn (): bool => (bool) auth()->user()?->darf('fuehrungszeugnisse.schreiben'))
                    ->requiresConfirmation()->modalHeading('Befreiung aufheben')
                    ->action(function (Anmeldung $record): void {
                        $record->update(['fuehrungszeugnis_befreit' => false]);
                        Notification::make()->success()->title('Befreiung aufgehoben')->send();
                    }),
                Action::make('nachruecken')->label('Von der Warteliste nachrücken')->icon(Heroicon::OutlinedArrowUpCircle)
                    ->visible(fn (Anmeldung $record): bool => $record->stand() === 'warteliste')
                    ->authorize(fn (Anmeldung $record): bool => (bool) auth()->user()?->can('update', $record))
                    ->requiresConfirmation()->modalHeading('Von der Warteliste nachrücken')
                    ->modalDescription(fn (Anmeldung $record): string => $record->freizeit->hatPlatzFuer($record->person->geschlecht)
                        ? $record->person->name().' bekommt einen festen Platz.'
                        : 'Es ist kein Platz mehr frei. '.$record->person->name().' trotzdem nachrücken lassen?')
                    ->action(function (Anmeldung $record): void {
                        $record->update(['warteliste' => false]);
                        Notification::make()->success()->title('Nachgerückt')->send();
                        $this->belegungAktualisieren();
                    }),
                Action::make('absagen')->label('Absagen')->icon(Heroicon::OutlinedXCircle)->color('danger')
                    ->visible(fn (Anmeldung $record): bool => in_array($record->stand(), ['angemeldet', 'warteliste'], true))
                    ->authorize(fn (Anmeldung $record): bool => (bool) auth()->user()?->can('update', $record))
                    ->modalHeading('Absage durch den Veranstalter')->modalSubmitActionLabel('Absagen')
                    ->schema([
                        self::datum('absage_am', 'Abgesagt am')->default(today())->required(),
                        TextInput::make('absage_grund')->label('Grund')->maxLength(255),
                    ])
                    ->action(function (Anmeldung $record, array $data): void {
                        $belegte = $record->belegtPlatz();
                        $record->update(['absage' => true, ...$data]);
                        $this->platzFreiHinweis($record, $belegte);
                        $this->belegungAktualisieren();
                    }),
                Action::make('stornieren')->label('Stornieren')->icon(Heroicon::OutlinedArrowUturnLeft)->color('danger')
                    ->visible(fn (Anmeldung $record): bool => in_array($record->stand(), ['angemeldet', 'warteliste'], true))
                    ->authorize(fn (Anmeldung $record): bool => (bool) auth()->user()?->can('update', $record))
                    ->modalHeading('Stornierung durch die Person')->modalSubmitActionLabel('Stornieren')
                    ->schema([self::datum('stornierung_am', 'Storniert am')->default(today())->required()])
                    ->action(function (Anmeldung $record, array $data): void {
                        $belegte = $record->belegtPlatz();
                        $record->update(['stornierung' => true, ...$data]);
                        $this->platzFreiHinweis($record, $belegte);
                        $this->belegungAktualisieren();
                    }),
                Action::make('wiederaufnehmen')->label('Wieder aufnehmen')->icon(Heroicon::OutlinedArrowPath)
                    ->visible(fn (Anmeldung $record): bool => $record->absage || $record->stornierung)
                    ->authorize(fn (Anmeldung $record): bool => (bool) auth()->user()?->can('update', $record))
                    ->requiresConfirmation()->modalHeading('Wieder aufnehmen')
                    ->modalDescription('Absage und Stornierung werden aufgehoben. Ist kein Platz frei, kommt die Person auf die Warteliste.')
                    ->action(function (Anmeldung $record): void {
                        $warteliste = ! $record->istMitarbeiter() && ! $record->freizeit->hatPlatzFuer($record->person->geschlecht);
                        $record->update(['absage' => false, 'stornierung' => false, 'warteliste' => $warteliste || $record->warteliste]);
                        Notification::make()->success()->title($record->warteliste ? 'Wieder aufgenommen, auf der Warteliste' : 'Wieder aufgenommen')->send();
                        $this->belegungAktualisieren();
                    }),
                DeleteAction::make()->label('Entfernen')->icon(Heroicon::OutlinedTrash)
                    ->modalHeading('Anmeldung entfernen')
                    ->modalDescription('Die Anmeldung wird gelöscht. Wer nicht mitfährt, wird besser abgesagt oder storniert; dann bleibt es nachvollziehbar.')
                    ->before(fn (DeleteAction $action, Anmeldung $record) => Loeschsperre::pruefen($action, $record))
                    ->after(fn () => $this->belegungAktualisieren()),
            ])->tooltip('Weitere Aktionen'),
        ];
    }

    // ------------------------------------------------------------ Gruppe und Optionen

    /** Ressourcen, die einer Anmeldung gerade zugeordnet sind. @return list<int> */
    private static function zugeordnet(Anmeldung $anmeldung): array
    {
        return $anmeldung->zuordnungen()->where('inaktuell', false)->pluck('ressource_id')->map(fn ($id): int => (int) $id)->all();
    }

    /** Teilnehmerkonto: Stand und alle Buchungen der Anmeldung (wie der Reiter Buchhaltung in Munus 1). */
    private static function teilnehmerkontoAktion(): Action
    {
        $euro = fn (?float $betrag): ?string => $betrag === null ? null : Buchung::euro($betrag);

        return Action::make('teilnehmerkonto')->label('Teilnehmerkonto')->icon(Heroicon::OutlinedBanknotes)
            ->visible(fn (): bool => self::siehtBuchhaltung())
            ->modalHeading(fn (Anmeldung $record): string => 'Teilnehmerkonto: '.$record->person->name().', '.$record->freizeit->titel)
            ->modalSubmitAction(false)->modalCancelActionLabel('Schließen')
            ->schema(fn (Anmeldung $record): array => [
                Section::make('Stand')->columns(4)->schema(function () use ($record, $euro): array {
                    $stand = Teilnehmerkonto::stand($record);

                    return [
                        TextEntry::make('gebuehren')->label('Gebühren')->state($euro($stand['gebuehren'])),
                        TextEntry::make('rabatte')->label('Rabatte')->state($euro($stand['rabatte'])),
                        TextEntry::make('stornogebuehren')->label('Stornogebühren')->state($euro($stand['stornogebuehren']))
                            ->visible($stand['stornogebuehren'] !== 0.0 || $stand['storno_bezahlt'] !== 0.0),
                        TextEntry::make('bezahlt')->label('Bezahlt')->state($euro($stand['bezahlt'] + $stand['storno_bezahlt'])),
                        TextEntry::make('offen')->label($stand['offen'] < 0 ? 'Guthaben' : 'Offen')->weight('bold')
                            ->state($euro(abs($stand['offen'])))->color($stand['offen'] > 0 ? 'danger' : ($stand['offen'] < 0 ? 'warning' : 'success')),
                        TextEntry::make('anzahlung')->label('Anzahlung offen')->state($euro($stand['anzahlung_offen']))
                            ->visible($stand['anzahlung_offen'] !== null),
                    ];
                }),
                RepeatableEntry::make('buchungsliste')->hiddenLabel()->placeholder('Keine Buchungen')
                    ->state(fn (): array => Buchung::query()->where('anmeldung_id', $record->id)->with('buchungsart')
                        ->orderBy('datum')->orderBy('id')->get()
                        ->map(fn (Buchung $b): array => ['datum' => $b->datum->format('d.m.Y'), 'art' => $b->buchungsart ? $b->buchungsart->id.' '.$b->buchungsart->titel : null,
                            'text' => $b->text, 'betrag' => Buchung::euro($b->betrag), 'stand' => $b->istStorniert() ? 'storniert' : ($b->storno_von_id ? 'Storno' : null)])
                        ->all())
                    ->table([
                        TableColumn::make('Datum'), TableColumn::make('Buchungsart'), TableColumn::make('Text'),
                        TableColumn::make('Betrag')->alignment(Alignment::End), TableColumn::make('Hinweis'),
                    ])
                    ->schema([
                        TextEntry::make('datum'), TextEntry::make('art'), TextEntry::make('text'),
                        TextEntry::make('betrag')->alignEnd(), TextEntry::make('stand')->badge()->color('gray'),
                    ]),
            ]);
    }

    /** Formularstand: 'gruppe' => id, 'option_<id>' => id oder [ids]. @return array<string, mixed> */
    private static function auswahlStand(Anmeldung $anmeldung): array
    {
        $ids = self::zugeordnet($anmeldung);
        $ressourcen = Ressource::query()->whereKey($ids)->get();
        $stand = ['gruppe' => $ressourcen->firstWhere('kategorie', Ressource::KATEGORIE_GRUPPE)?->id];
        foreach ($anmeldung->freizeit->optionen as $option) {
            $gewaehlt = $ressourcen->where('freizeitoption_id', $option->id)->pluck('id')->values()->all();
            $stand['option_'.$option->id] = $option->anzahl_pro_person > 1 ? $gewaehlt : ($gewaehlt[0] ?? null);
        }

        return $stand;
    }

    /**
     * Auswahl für eine Anmeldung: aktuelle Ressourcen, die zur Person passen, und die schon
     * zugeordneten. Beschriftung mit Belegung und Aufpreis.
     *
     * @param  iterable<Ressource>  $ressourcen
     * @return array<int, string>
     */
    private static function auswahloptionen(Anmeldung $anmeldung, iterable $ressourcen): array
    {
        $ids = self::zugeordnet($anmeldung);
        $optionen = [];
        foreach ($ressourcen as $r) {
            if (in_array($r->id, $ids, true) || ($r->aktuell && $r->passtZu($anmeldung))) {
                $optionen[$r->id] = $r->titel.' ('.$r->belegungstext().')'
                    .((float) $r->aufpreis > 0 ? ' + '.number_format((float) $r->aufpreis, 2, ',', '.').' €' : '');
            }
        }

        return $optionen;
    }

    /** @return array<int, mixed> */
    private static function auswahlfelder(Anmeldung $anmeldung): array
    {
        $ids = self::zugeordnet($anmeldung);
        $platzregel = fn () => function (string $attribute, mixed $wert, Closure $fail) use ($anmeldung, $ids): void {
            foreach ((array) $wert as $id) {
                $r = Ressource::query()->find($id);
                if ($r && ! in_array($r->id, $ids, true) && ! $r->hatPlatzFuer($anmeldung->person?->geschlecht)) {
                    $fail('„'.$r->titel.'“ ist schon voll.');
                }
            }
        };
        $felder = [];
        $gruppen = $anmeldung->freizeit->gruppenliste()->get();
        if ($gruppen->isNotEmpty()) {
            $felder[] = Select::make('gruppe')->label('Gruppe')->options(self::auswahloptionen($anmeldung, $gruppen))->rule($platzregel);
        }
        foreach ($anmeldung->freizeit->optionen()->with('ressourcen')->get() as $option) {
            $gewaehlt = array_intersect($ids, $option->ressourcen->pluck('id')->all());
            if (! $option->aktuell && $gewaehlt === []) {
                continue;
            }
            $auswahl = self::auswahloptionen($anmeldung, $option->ressourcen);
            $felder[] = $option->anzahl_pro_person > 1
                ? CheckboxList::make('option_'.$option->id)->label($option->titel)->helperText($option->beschreibung)
                    ->options($auswahl)->maxItems($option->anzahl_pro_person)->rule($platzregel)
                    ->validationMessages(['max' => 'Höchstens '.$option->anzahl_pro_person.' auswählen.'])
                : Select::make('option_'.$option->id)->label($option->titel)->helperText($option->beschreibung)
                    ->options($auswahl)->rule($platzregel);
        }

        return $felder;
    }

    /** @param  array<string, mixed>  $data */
    private static function auswahlSpeichern(Anmeldung $anmeldung, array $data): void
    {
        $gewuenscht = collect($data)->flatten()->filter()->map(fn ($id): int => (int) $id)->unique()->values();
        // Nur Ressourcen dieser Freizeit
        $gewuenscht = Ressource::query()->where('freizeit_id', $anmeldung->freizeit_id)->whereKey($gewuenscht)->pluck('id')->map(fn ($id): int => (int) $id);

        $anmeldung->zuordnungen()->whereNotIn('ressource_id', $gewuenscht)->get()->each->delete();
        foreach ($gewuenscht as $id) {
            $zuordnung = AnmeldungRessource::query()->firstOrNew(['anmeldung_id' => $anmeldung->id, 'ressource_id' => $id]);
            $zuordnung->fill(['inaktuell' => false, 'inaktuell_seit' => null]);
            if (! $zuordnung->exists || $zuordnung->isDirty()) {
                $zuordnung->save();
            }
        }
    }

    /** Belegung oben auf der Freizeitseite neu berechnen. */
    private function belegungAktualisieren(): void
    {
        $this->dispatch('belegung-aktualisieren');
    }

    /** Nach Absage oder Stornierung: auf die Warteliste hinweisen, wenn ein Platz frei wurde. */
    private function platzFreiHinweis(Anmeldung $anmeldung, bool $belegteVorher): void
    {
        $warteliste = $anmeldung->freizeit->anmeldungen()->teilnehmer()->aufWarteliste()->count();
        Notification::make()->success()->title('Gespeichert')
            ->body($belegteVorher && $warteliste > 0 ? "Ein Platz ist frei geworden. Personen auf der Warteliste: {$warteliste}." : null)
            ->persistent($belegteVorher && $warteliste > 0)->send();
    }
}

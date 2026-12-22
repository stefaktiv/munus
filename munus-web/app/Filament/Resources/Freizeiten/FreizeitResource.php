<?php

namespace App\Filament\Resources\Freizeiten;

use App\Filament\Buchhaltung\BuchungenRelationManager;
use App\Filament\Buchhaltung\KalkulationRelationManager;
use App\Filament\Resources\Freizeiten\Beziehungen\DokumenteRelationManager;
use App\Filament\Resources\Freizeiten\Beziehungen\GruppenRelationManager;
use App\Filament\Resources\Freizeiten\Beziehungen\MailversaendeRelationManager;
use App\Filament\Resources\Freizeiten\Beziehungen\OptionenRelationManager;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitAnlegen;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitAnsehen;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitenListe;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Filament\Verknuepfungen\MitarbeiterRelationManager;
use App\Filament\Versand\Sofortversand;
use App\Models\Buchungskategorie;
use App\Models\Freizeit;
use App\Models\Konto;
use App\Models\Verband;
use App\Online\Hochladen;
use App\Versand\Freizeitmail;
use BackedEnum;
use Closure;
use Filament\Actions\BulkAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\DateTimePicker;
use Filament\Forms\Components\MarkdownEditor;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Collection;
use Illuminate\Validation\ValidationException;
use UnitEnum;

/**
 * Freizeiten, Events und Schulungen (Munus 1: Freizeiten). Lesen dürfen alle, ändern mit
 * „daten.aendern“, löschen mit „daten.loeschen“ (StammdatenPolicy).
 */
class FreizeitResource extends Resource
{
    protected static ?string $model = Freizeit::class;

    protected static ?string $modelLabel = 'Freizeit';

    protected static ?string $pluralModelLabel = 'Freizeiten';

    protected static ?string $slug = 'freizeiten';

    protected static string|UnitEnum|null $navigationGroup = 'Freizeiten';

    protected static ?int $navigationSort = 1;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedSun;

    protected static ?string $recordTitleAttribute = 'titel';

    public static function getRecordTitle(?Model $record): string
    {
        return $record instanceof Freizeit ? $record->bezeichnung() : static::getModelLabel();
    }

    /** @return list<string> */
    public static function getGloballySearchableAttributes(): array
    {
        return ['titel', 'titel_zusatz', 'ort'];
    }

    public static function form(Schema $schema): Schema
    {
        $betrag = fn (string $feld, string $beschriftung): TextInput => TextInput::make($feld)->label($beschriftung)
            ->numeric()->minValue(0)->maxValue(99999)->step(0.01)->suffix('€');
        $jaNein = fn (string $feld, string $beschriftung): Toggle => Toggle::make($feld)->label($beschriftung)->inline(false);

        return $schema->components([
            Section::make('Freizeit')->columns(3)->columnSpanFull()->schema([
                TextInput::make('titel')->label('Titel')->required()->maxLength(255)->columnSpan(2),
                Bausteine::katalogfeld('art', 'Art', Freizeit::KATALOG_ART)->default(1000)->required(),
                TextInput::make('titel_zusatz')->label('Zusatz zum Titel')->maxLength(255)->columnSpan(2)
                    // Munus 1: Das gedruckte Jahresprogramm braucht einen Untertitel.
                    ->required(fn (Get $get): bool => (int) $get('veroeffentlichung') >= Freizeit::VEROEFFENTLICHUNG_JAHRESPROGRAMM)
                    ->validationMessages(['required' => 'Für das gedruckte Jahresprogramm wird ein Zusatz zum Titel gebraucht.']),
                Select::make('titel_geschlecht')->label('Artikel des Titels')->native(false)
                    ->options(['der' => 'der', 'die' => 'die', 'das' => 'das'])->placeholder('Nicht angegeben')
                    ->helperText('Für Sätze wie „Anmeldung zur Sommerfreizeit“ in Formular und Bestätigung.'),
                Bausteine::katalogfeld('status', 'Status', Freizeit::KATALOG_STATUS)->required()->default(1),
                Select::make('verband_id')->label('Veranstalter')
                    ->relationship('verband', 'name', fn (Builder $query) => $query->withoutTrashed()->orderBy('name'))
                    ->searchable()->preload(),
                Select::make('weitereVeranstalter')->label('Weitere Veranstalter')->multiple()
                    ->relationship('weitereVeranstalter', 'name', fn (Builder $query) => $query->orderBy('name'))
                    ->preload()->columnSpan(2),
            ]),
            Section::make('Zeitraum und Ort')->columns(3)->columnSpanFull()->schema([
                DateTimePicker::make('beginn')->label('Beginn')->seconds(false)->required(),
                DateTimePicker::make('ende')->label('Ende')->seconds(false)->required()
                    ->afterOrEqual('beginn')->helperText('Bei Tagesveranstaltungen am selben Tag wie der Beginn.'),
                DatePicker::make('anmeldeschluss')->label('Anmeldeschluss'),
                TextInput::make('ort')->label('Ort')->maxLength(50),
                Bausteine::katalogfeld('land', 'Land', Freizeit::KATALOG_LAND),
                TextInput::make('abfahrtsort')->label('Abfahrtsort')->maxLength(100),
                TextInput::make('anreise')->label('Anreise')->maxLength(100)->placeholder('z. B. Bus, eigene Anreise')->columnSpan(2),
            ]),
            Section::make('Teilnehmer')->columns(4)->columnSpanFull()->schema([
                TextInput::make('altersgruppe')->label('Altersgruppe')->maxLength(50)->placeholder('z. B. Jungschar')->columnSpan(2),
                TextInput::make('alter_min')->label('Alter von')->integer()->minValue(0)->maxValue(99),
                TextInput::make('alter_max')->label('Alter bis')->integer()->maxValue(99)
                    ->minValue(fn (Get $get): int => (int) $get('alter_min'))->validationMessages(['min' => 'Muss mindestens so groß sein wie „Alter von“.']),
                TextInput::make('teilnehmer_min')->label('Mindestens')->integer()->minValue(0),
                TextInput::make('teilnehmer_max')->label('Höchstens')->integer()
                    ->required(fn (Get $get): bool => ! $get('geschlecht_egal'))
                    ->minValue(fn (Get $get): int => (int) $get('teilnehmer_min'))->validationMessages(['min' => 'Muss mindestens so groß sein wie „Mindestens“.']),
                Toggle::make('geschlecht_egal')->label('Plätze unabhängig vom Geschlecht')->default(true)->live()->inline(false)->columnSpan(2),
                TextInput::make('teilnehmer_max_maennlich')->label('Höchstens männlich')->integer()->minValue(0)->required()
                    ->visible(fn (Get $get): bool => ! $get('geschlecht_egal')),
                TextInput::make('teilnehmer_max_weiblich')->label('Höchstens weiblich')->integer()->minValue(0)->required()
                    ->visible(fn (Get $get): bool => ! $get('geschlecht_egal'))
                    ->rule(Bausteine::platzsumme('teilnehmer_max', 'teilnehmer_max_maennlich')),
            ]),
            Section::make('Preise')->columns(3)->columnSpanFull()->schema([
                $betrag('preis', 'Preis')->default(0)->required()
                    ->disabled(fn (?Freizeit $record): bool => self::hatAnmeldungen($record, false))
                    ->helperText(fn (?Freizeit $record): ?string => self::hatAnmeldungen($record, false) ? 'Bei bestehenden Anmeldungen über „Aktionen“ → „Preis ändern“.' : null),
                $betrag('anzahlung', 'Anzahlung')->default(0)->required()
                    ->rule(fn (Get $get): Closure => function (string $attribute, mixed $wert, Closure $fehler) use ($get): void {
                        if ((float) $wert > (float) $get('preis')) {
                            $fehler('Die Anzahlung darf nicht höher sein als der Preis.');
                        }
                    }),
                $betrag('mitarbeiterpreis', 'Mitarbeiterpreis')->default(0)->required()
                    ->disabled(fn (?Freizeit $record): bool => self::hatAnmeldungen($record, true))
                    ->helperText(fn (?Freizeit $record): ?string => self::hatAnmeldungen($record, true) ? 'Bei bestehenden Anmeldungen über „Aktionen“ → „Preis ändern“.' : null),
                $jaNein('fruehbucherrabatt', 'Frühbucherrabatt')->live(),
                DatePicker::make('fruehbucherrabatt_bis')->label('Frühbucher bis')
                    ->visible(fn (Get $get): bool => (bool) $get('fruehbucherrabatt')),
                $betrag('fruehbucherpreis', 'Frühbucherpreis')->visible(fn (Get $get): bool => (bool) $get('fruehbucherrabatt')),
                $jaNein('gruppenrabatt', 'Gruppenrabatt')->live(),
                $betrag('gruppenpreis', 'Gruppenpreis')->visible(fn (Get $get): bool => (bool) $get('gruppenrabatt'))->columnSpan(2),
                TextInput::make('preis_hinweis')->label('Hinweis zum Preis')->maxLength(255)->columnSpan(2),
                // Munus 1: separates Konto der Freizeit; sonst gilt das Standardkonto des Verbands.
                Select::make('konto_id')->label('Konto für Zahlungen')->native(false)
                    ->options(fn (?Freizeit $record): array => Konto::zahlungskontenAuswahl()
                        + ($record?->konto ? [$record->konto->id => $record->konto->auswahlname()] : []))
                    ->placeholder('Standardkonto des Verbands')
                    ->helperText(fn (): string => ($standard = Konto::standardkonto()) !== null
                        ? 'Leer = Standardkonto: '.$standard->auswahlname()
                        : 'Leer = Standardkonto des Verbands (noch nicht festgelegt, siehe Einstellungen).'),
            ]),
            // Munus 1: Buchungskategorien für Einnahmen und Ausgaben (Eckdaten der Finanzen)
            Section::make('Buchungskonten')->columns(2)->columnSpanFull()
                ->description('Kategorien des Kontenrahmens, in die die Freizeit eingehängt ist. Ohne sie gehen die Buchungen nicht richtig in die Einnahmen-Überschuss-Rechnung ein.')
                ->schema([
                    Select::make('buchungskategorie_einnahmen_id')->label('Kategorie der Einnahmen')->native(false)
                        ->options(fn (?Freizeit $record): array => Buchungskategorie::fuerFreizeiten($record?->buchungskategorie_einnahmen_id))
                        ->default(fn (): ?int => Freizeit::vorgabeKategorien()['buchungskategorie_einnahmen_id'])
                        ->placeholder('Noch keine Kategorie')
                        ->helperText(fn (?Freizeit $record): string => ($nummer = $record?->kontonummer(true)) !== null
                            ? 'Buchungskonto der Freizeit: '.$nummer
                            : 'Die Freizeit wird darin mit ihrer ID als Unterkonto geführt, z. B. „80 00-17“.'),
                    Select::make('buchungskategorie_ausgaben_id')->label('Kategorie der Ausgaben')->native(false)
                        ->options(fn (?Freizeit $record): array => Buchungskategorie::fuerFreizeiten($record?->buchungskategorie_ausgaben_id))
                        ->default(fn (): ?int => Freizeit::vorgabeKategorien()['buchungskategorie_ausgaben_id'])
                        ->placeholder('Noch keine Kategorie')
                        ->helperText(fn (?Freizeit $record): string => ($nummer = $record?->kontonummer(false)) !== null
                            ? 'Buchungskonto der Freizeit: '.$nummer
                            : 'Die Freizeit wird darin mit ihrer ID als Unterkonto geführt, z. B. „80 00-17“.'),
                ]),
            Section::make('Beschreibung')->columns(2)->columnSpanFull()->schema([
                TextInput::make('leitung')->label('Leitung')->maxLength(100),
                TextInput::make('leistungen')->label('Leistungen')->maxLength(255)->placeholder('z. B. Unterkunft, Vollverpflegung, Programm'),
                TextInput::make('leistungen_extern')->label('Nicht im Preis enthalten')->maxLength(255)->columnSpanFull(),
                Textarea::make('beschreibung')->label('Beschreibung')->rows(5)->maxLength(10000)->columnSpanFull(),
            ]),
            static::onlineabschnitt(),
            Section::make('Weitere Angaben')->columns(3)->columnSpanFull()->schema([
                Bausteine::katalogfeld('bestaetigungsart', 'Anmeldebestätigung', Freizeit::KATALOG_BESTAETIGUNGSART)->default(203),
                Bausteine::katalogfeld('logo', 'Logo', Freizeit::KATALOG_LOGO),
                Bausteine::katalogfeld('veroeffentlichung', 'Veröffentlichung', Freizeit::KATALOG_VEROEFFENTLICHUNG)->default(20)->live(),
                $jaNein('gruppen', 'Einteilung in Gruppen'),
                $jaNein('schwimmbadbesuch', 'Schwimmbadbesuch')->default(true),
                Select::make('fuehrungszeugnis_erforderlich')->label('Führungszeugnis für Mitarbeiter erforderlich')
                    ->options(['1' => 'Ja', '0' => 'Nein'])->placeholder('Noch offen')
                    ->formatStateUsing(fn (?bool $state): ?string => $state === null ? null : ($state ? '1' : '0'))
                    ->dehydrateStateUsing(fn (?string $state): ?bool => $state === null || $state === '' ? null : $state === '1')
                    ->disabled(fn (): bool => ! static::darfUeberFuehrungszeugnisEntscheiden())
                    ->helperText(fn (): ?string => static::darfUeberFuehrungszeugnisEntscheiden() ? null
                        : 'Darüber entscheiden Benutzer mit dem Recht „Führungszeugnisse schreiben“.'),
            ]),
        ]);
    }

    /** Einstellungen für das Anmeldeformular der Onlinekomponente (Munus 1: Reiter „Online“) */
    public static function onlineabschnitt(): Section
    {
        $jaNein = fn (string $feld, string $beschriftung): Toggle => Toggle::make($feld)->label($beschriftung)->inline(false);
        $hinweis = fn (int $nummer, string $ort): TextInput => TextInput::make('online_hinweis_'.$nummer)->label('Hinweis '.$ort)->maxLength(255);

        return Section::make('Onlineanmeldung')->columns(3)->columnSpanFull()->collapsible()->collapsed()
            ->description(fn (?Freizeit $record): string => match (true) {
                $record?->online === true => 'Online seit '.$record->online_am?->format('d.m.Y H:i').'. Änderungen werden erst mit „Online aktualisieren“ übertragen.',
                default => 'Einstellungen für das Anmeldeformular. Die Freizeit kommt mit „Online stellen“ in die Onlinekomponente.',
            })
            ->schema([
                $jaNein('online_einzelanmeldung', 'Anmeldung durch Teilnehmer')->default(true),
                $jaNein('online_gruppenanmeldung', 'Anmeldung durch Gruppenleiter')
                    ->helperText('Gruppenleiter melden Teilnehmer ihrer Gruppe mit dem Zugangscode der Gruppe an.'),
                $jaNein('online_gruppe', 'Gruppe im Formular wählbar'),
                $jaNein('online_begleitpersonen', 'Auch als Begleitperson'),
                $jaNein('online_geschwisterrabatt', 'Geschwisterrabatt abfragen'),
                $jaNein('online_fahrgemeinschaften', 'Fahrgemeinschaften abfragen'),
                $jaNein('online_pflichtfelder_reduziert', 'Weniger Pflichtfelder'),
                $jaNein('online_mail_teilnehmer', 'Bestätigung an den Teilnehmer')->default(true),
                $jaNein('online_mail_verband', 'Benachrichtigung an den Verband')->default(true),
                TextInput::make('online_mitarbeitercode')->label('Mitarbeitercode')->maxLength(16)
                    ->rule(fn (): Closure => function (string $attribute, mixed $wert, Closure $fehler): void {
                        if (filled($wert) && Hochladen::mitarbeitercode((string) $wert) === '') {
                            $fehler('Der Mitarbeitercode muss 4 bis 16 Zeichen lang sein und darf nur Buchstaben A–Z und Ziffern enthalten.');
                        }
                    })
                    ->helperText('Leer = keine Mitarbeiteranmeldung über Formular und App.'),
                TextInput::make('online_adresse_extern')->label('Eigene Anmeldeseite')->url()->maxLength(255)->columnSpan(2)
                    ->helperText('Nur ausfüllen, wenn die Anmeldung nicht über das Formular der Onlinekomponente läuft.'),
                TextInput::make('online_optionsfeld_1')->label('Zusatzfeld 1')->maxLength(100)->placeholder('z. B. Ich nehme meinen Fotoapparat mit'),
                TextInput::make('online_optionsfeld_2')->label('Zusatzfeld 2')->maxLength(100),
                TextInput::make('online_optionsfeld_3')->label('Zusatzfeld 3')->maxLength(100)
                    ->helperText('Ankreuzfelder im Formular; leer = nicht angezeigt.'),
                $hinweis(1, 'im Formular (oben)'),
                $hinweis(2, 'im Formular (unten)'),
                $hinweis(3, 'bei den Optionen (oben)'),
                $hinweis(4, 'bei den Optionen (unten)'),
                $hinweis(5, 'auf der Prüfseite (oben)'),
                $hinweis(6, 'auf der Prüfseite (unten)'),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('beginn', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with('verband')->withCount([
                'anmeldungen as belegt' => fn (Builder $q) => $q->teilnehmer()->angemeldet(),
                'anmeldungen as auf_warteliste' => fn (Builder $q) => $q->teilnehmer()->aufWarteliste(),
            ]))
            ->columns([
                TextColumn::make('titel')->label('Titel')->searchable(['titel', 'titel_zusatz'])->sortable()->wrap()
                    ->description(fn (Freizeit $record): ?string => $record->titel_zusatz),
                TextColumn::make('beginn')->label('Zeitraum')->sortable()
                    ->formatStateUsing(fn (Freizeit $record): ?string => $record->zeitraum()),
                TextColumn::make('ort')->label('Ort')->searchable()->sortable(),
                Bausteine::katalogspalte('art', 'Art', Freizeit::KATALOG_ART)->toggleable(),
                TextColumn::make('alter')->label('Alter')->state(fn (Freizeit $record): ?string => $record->alter()),
                TextColumn::make('belegt')->label('Belegt')->toggleable()
                    ->formatStateUsing(fn (Freizeit $record): string => $record->belegt.($record->teilnehmer_max ? ' / '.$record->teilnehmer_max : ''))
                    ->color(fn (Freizeit $record): ?string => $record->teilnehmer_max && $record->belegt >= $record->teilnehmer_max ? 'warning' : null)
                    ->description(fn (Freizeit $record): ?string => $record->auf_warteliste ? $record->auf_warteliste.' auf der Warteliste' : null),
                IconColumn::make('online')->label('Online')->boolean()->trueIcon(Heroicon::OutlinedGlobeAlt)
                    ->falseIcon(null)->toggleable()->tooltip(fn (Freizeit $record): ?string => $record->online ? 'Online seit '.$record->online_am?->format('d.m.Y') : null),
                Bausteine::katalogspalte('status', 'Status', Freizeit::KATALOG_STATUS)->badge()
                    ->color(fn (?int $state): string => match ($state) {
                        Freizeit::STATUS_ABGESAGT => 'danger', 3, 4, 6 => 'warning', default => 'success',
                    }),
                TextColumn::make('verband.name')->label('Veranstalter')->toggleable(isToggledHiddenByDefault: true),
                TextColumn::make('preis')->label('Preis')->money('EUR', locale: 'de')->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                SelectFilter::make('jahr')->label('Jahr')
                    ->options(fn (): array => static::jahre())
                    ->query(fn (Builder $query, array $data): Builder => blank($data['value'] ?? null) ? $query
                        : $query->whereYear('beginn', (int) $data['value'])),
                Bausteine::katalogfilter('art', 'Art', Freizeit::KATALOG_ART),
                Bausteine::katalogfilter('status', 'Status', Freizeit::KATALOG_STATUS),
                SelectFilter::make('verband_id')->label('Veranstalter')
                    ->options(fn (): array => Verband::query()->orderBy('name')->pluck('name', 'id')->all()),
                SelectFilter::make('fuehrungszeugnis')->label('Führungszeugnis erforderlich')
                    ->options(['ja' => 'Ja', 'nein' => 'Nein', 'offen' => 'Noch offen'])
                    ->query(fn (Builder $query, array $data): Builder => match ($data['value'] ?? null) {
                        'ja' => $query->where('fuehrungszeugnis_erforderlich', true),
                        'nein' => $query->where('fuehrungszeugnis_erforderlich', false),
                        'offen' => $query->whereNull('fuehrungszeugnis_erforderlich'),
                        default => $query,
                    }),
                Bausteine::geloeschtfilter(),
            ])
            ->recordActions(Bausteine::zeilenaktionen())
            ->toolbarActions([self::sammelmailAktion(), ...Bausteine::sammelaktionen()]);
    }

    public static function darfUeberFuehrungszeugnisEntscheiden(): bool
    {
        return (bool) auth()->user()?->darf('fuehrungszeugnisse.schreiben');
    }

    /** Jahre, in denen es Freizeiten gibt, neueste zuerst. @return array<int, string> */
    public static function jahre(): array
    {
        return Freizeit::query()->withTrashed()->whereNotNull('beginn')
            ->selectRaw('DISTINCT YEAR(beginn) AS jahr')->orderByDesc('jahr')
            ->pluck('jahr')->mapWithKeys(fn ($jahr): array => [(int) $jahr => (string) $jahr])->all();
    }

    public static function getRecordRouteBindingEloquentQuery(): Builder
    {
        return Bausteine::mitGeloeschten(parent::getRecordRouteBindingEloquentQuery());
    }

    public static function getRelations(): array
    {
        return [AnmeldungenRelationManager::class, MitarbeiterRelationManager::class, GruppenRelationManager::class, OptionenRelationManager::class, DokumenteRelationManager::class, BuchungenRelationManager::class, KalkulationRelationManager::class, MailversaendeRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => FreizeitenListe::route('/'),
            'create' => FreizeitAnlegen::route('/anlegen'),
            'view' => FreizeitAnsehen::route('/{record}'),
            'edit' => FreizeitBearbeiten::route('/{record}/bearbeiten'),
        ];
    }

    /** Preise mit bestehenden Anmeldungen nur über die Aktion „Preis ändern“, damit die Teilnehmerkonten stimmen. */
    private static function hatAnmeldungen(?Freizeit $freizeit, bool $mitarbeiter): bool
    {
        return $freizeit?->exists === true && $freizeit->anmeldungen()->gueltig()
            ->when($mitarbeiter, fn ($q) => $q->mitarbeiter(), fn ($q) => $q->teilnehmer())->exists();
    }

    /**
     * Munus 1: Versand der Listen an die Freizeiten eines Zeitraums. Die Freizeitleiter jeder
     * ausgewählten Freizeit erhalten deren Listen, alles in einem Versand.
     */
    public static function sammelmailAktion(): BulkAction
    {
        return BulkAction::make('mailFreizeitleitungen')->label('Mail an die Freizeitleitungen')->icon(Heroicon::OutlinedEnvelope)->color('gray')
            ->modalHeading('Listen per Mail an die Freizeitleitungen der ausgewählten Freizeiten')->modalSubmitActionLabel('Senden')->modalWidth('3xl')
            ->deselectRecordsAfterCompletion()
            ->fillForm(fn (): array => ['listen' => Freizeitmail::infopaket(auth()->user()),
                'betreff' => 'Aktuelle Listen für {Freizeit}', 'text' => Freizeitmail::sammeltext()])
            ->schema([
                Select::make('listen')->label('Listen (als PDF)')->multiple()->required()->native(false)
                    ->options(fn (): array => Freizeitmail::listenOptionen(auth()->user()))
                    ->helperText('Jeder Freizeitleiter erhält die Listen seiner Freizeit. Leere Listen werden nicht angehängt; '
                        .'Freizeiten ohne Freizeitleiter entfallen.')
                    ->validationMessages(['required' => 'Bitte mindestens eine Liste auswählen.']),
                TextInput::make('betreff')->label('Betreff')->required()->maxLength(200),
                MarkdownEditor::make('text')->label('Text')->required()
                    ->toolbarButtons([['bold', 'italic', 'link'], ['bulletList', 'orderedList'], ['undo', 'redo']])
                    ->helperText('{Anrede} und {Freizeit} werden je Empfänger ersetzt. Die Signatur aus Ihrem Profil wird angehängt.'),
            ])
            ->action(function (array $data, Collection $records, BulkAction $action) {
                try {
                    [$versand, $uebersprungen] = Freizeitmail::sammelversand($records, array_values((array) $data['listen']),
                        (string) $data['betreff'], (string) $data['text'], auth()->user());
                } catch (ValidationException $fehler) {
                    Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();
                    $action->halt();

                    return null;
                }
                if ($uebersprungen !== []) {
                    Notification::make()->warning()->title('Ohne Freizeitleiter oder nur leere Listen: '.implode(', ', $uebersprungen))->persistent()->send();
                }

                return Sofortversand::abschliessen($versand);
            });
    }
}

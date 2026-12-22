<?php

namespace App\Filament\Resources\Anmeldungen;

use App\Briefe\Schreiben;
use App\Briefe\Versand;
use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Anmeldungen\Anmeldungsaktionen;
use App\Filament\Buchhaltung\Anmeldungsbuchhaltung;
use App\Filament\Resources\Anmeldungen\Seiten\AnmeldungBearbeiten;
use App\Filament\Resources\Anmeldungen\Seiten\AnmeldungenListe;
use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Stammdaten\Sprung;
use App\Filament\Versand\Bestaetigungsaktion;
use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Freizeitoption;
use App\Models\Fuehrungszeugnis;
use App\Models\Katalogwert;
use App\Models\MailversandEmpfaenger;
use App\Models\Person;
use App\Models\Protokolleintrag;
use App\Models\Ressource;
use Carbon\CarbonInterface;
use Closure;
use Filament\Actions\Action;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\DateTimePicker;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\Group;
use Filament\Schemas\Components\Livewire;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Carbon;
use Illuminate\Support\HtmlString;
use UnitEnum;

/**
 * Seite einer Anmeldung (Munus 1: Anmeldemenü „Freizeitanmeldung“). Alles zu einer Anmeldung
 * auf einer Seite: Überblick mit Person und Freizeit, Angaben und Schriftverkehr, Gruppe und
 * Optionen, die gerade passenden Bestätigungen, Teilnehmerkonto und Verlauf. Statuswechsel
 * (Stornieren, Absagen, Warteliste usw.) stehen oben als Aktionen, weil sie Buchungen auslösen.
 */
class AnmeldungResource extends Resource
{
    protected static ?string $model = Anmeldung::class;

    protected static ?string $modelLabel = 'Anmeldung';

    protected static ?string $pluralModelLabel = 'Anmeldungen';

    protected static ?string $slug = 'anmeldungen';

    protected static string|UnitEnum|null $navigationGroup = 'Freizeiten';

    protected static ?int $navigationSort = 2;

    public static function getRecordTitle(?Model $record): string
    {
        return $record instanceof Anmeldung ? $record->person->name().', '.$record->freizeit->titel : static::getModelLabel();
    }

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->with(['person', 'freizeit']);
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(3)->components([
            Group::make([
                self::ueberblick(),
                self::angaben(),
                self::schriftverkehr(),
            ])->columnSpan(['default' => 3, 'xl' => 2]),
            Group::make([
                self::gruppe(),
                self::optionen(),
                self::bestaetigungen(),
                self::fuehrungszeugnis(),
            ])->columnSpan(['default' => 3, 'xl' => 1]),
            Section::make('Teilnehmerkonto')->columnSpanFull()->compact()
                ->visible(fn (): bool => Anmeldungsaktionen::siehtBuchhaltung())
                ->schema(fn (Anmeldung $record): array => [
                    Livewire::make(Anmeldungsbuchhaltung::class, ['anmeldungId' => $record->id])->key('anmeldungsbuchhaltung-'.$record->id),
                ]),
            self::verlauf(),
        ]);
    }

    // ------------------------------------------------------------ Bereiche

    private static function ueberblick(): Section
    {
        $alter = fn (Anmeldung $record): ?int => $record->freizeit->alterBeiBeginn($record->person);

        return Section::make('Überblick')->compact()->columns(['default' => 2, 'md' => 4])->schema([
            TextEntry::make('person_name')->label('Person')->weight('medium')->columnSpan(2)
                ->state(fn (Anmeldung $record): string => $record->person->name())
                ->url(fn (Anmeldung $record): string => PersonResource::getUrl(auth()->user()?->can('update', $record->person) ? 'edit' : 'view', ['record' => $record->person]))
                ->color('primary')
                ->helperText(fn (Anmeldung $record): ?string => $record->person->geburtsdatum
                    ? '* '.$record->person->geburtsdatum->format('d.m.Y').(($a = $alter($record)) !== null ? ', zu Beginn '.$a.' Jahre' : '') : null),
            TextEntry::make('freizeit_name')->label('Freizeit')->weight('medium')->columnSpan(2)
                ->state(fn (Anmeldung $record): string => $record->freizeit->titel)
                ->url(fn (Anmeldung $record): string => FreizeitResource::getUrl(auth()->user()?->can('update', $record->freizeit) ? 'edit' : 'view', ['record' => $record->freizeit]))
                ->color('primary')
                ->helperText(fn (Anmeldung $record): string => self::freizeitzeile($record->freizeit)),
            TextEntry::make('status_text')->label('Als')
                ->state(fn (Anmeldung $record): string => (string) Katalogwert::klartext(Anmeldung::KATALOG_STATUS, $record->status))
                ->helperText(fn (Anmeldung $record): ?string => implode(', ', $record->aufgabentexte()) ?: null),
            TextEntry::make('stand_text')->label('Stand')->badge()
                ->state(fn (Anmeldung $record): string => Anmeldung::STAENDE[$record->stand()][0])
                ->color(fn (Anmeldung $record): string => Anmeldung::STAENDE[$record->stand()][1])
                ->helperText(fn (Anmeldung $record): ?string => match ($record->stand()) {
                    'abgesagt' => trim('am '.$record->absage_am?->format('d.m.Y').($record->absage_grund ? ': '.$record->absage_grund : '')),
                    'storniert' => 'am '.$record->stornierung_am?->format('d.m.Y'),
                    default => null,
                }),
            TextEntry::make('alter_hinweis')->label('Alter')->color('warning')
                ->state(fn (Anmeldung $record): string => $alter($record).' Jahre, Freizeit: '.($record->freizeit->alter() ?? ''))
                ->visible(fn (Anmeldung $record): bool => ! $record->istMitarbeiter() && $record->freizeit->passtAlter($record->person) === false),
            TextEntry::make('offen_text')->label('Offen')
                ->visible(fn (): bool => Anmeldungsaktionen::siehtBuchhaltung())
                ->state(function (Anmeldung $record): string {
                    $offen = Teilnehmerkonto::offen($record);

                    return $offen < 0 ? 'Guthaben '.Buchung::euro(-$offen) : Buchung::euro($offen);
                })
                ->color(fn (Anmeldung $record): string => ($o = Teilnehmerkonto::offen($record)) > 0 ? 'danger' : ($o < 0 ? 'warning' : 'success')),
            TextEntry::make('nummer')->label('Anmeldung Nr.')->state(fn (Anmeldung $record): int => $record->id)
                ->helperText('steht im Verwendungszweck')->color('gray'),
        ]);
    }

    private static function freizeitzeile(Freizeit $freizeit): string
    {
        $teile = [];
        if ($freizeit->beginn) {
            $teile[] = $freizeit->beginn->format('d.m.Y').($freizeit->ende ? ' bis '.$freizeit->ende->format('d.m.Y') : '');
        }
        if ((float) $freizeit->preis > 0) {
            $teile[] = Buchung::euro((float) $freizeit->preis);
        }
        if (filled($freizeit->alter())) {
            $teile[] = $freizeit->alter();
        }

        return implode(' · ', $teile);
    }

    private static function angaben(): Section
    {
        $mitarbeiter = fn (Anmeldung $record): bool => $record->istMitarbeiter();
        // Munus 1: Spätere Anreise und frühere Abreise liegen innerhalb der Freizeit.
        $zeitraum = fn (Anmeldung $record): Closure => function (string $attribute, mixed $wert, Closure $fehler) use ($record): void {
            $freizeit = $record->freizeit;
            if (blank($wert)) {
                return;
            }
            $zeitpunkt = Carbon::parse($wert);
            if ($freizeit->beginn && $zeitpunkt->lt($freizeit->beginn)) {
                $fehler('Liegt vor dem Beginn der Freizeit ('.$freizeit->beginn->format('d.m.Y H:i').' Uhr).');
            } elseif ($freizeit->ende && $zeitpunkt->gt($freizeit->ende)) {
                $fehler('Liegt nach dem Ende der Freizeit ('.$freizeit->ende->format('d.m.Y H:i').' Uhr).');
            }
        };

        return Section::make('Anmeldung')->compact()->columns(['default' => 1, 'md' => 3])->schema([
            DateTimePicker::make('angemeldet_am')->label('Angemeldet am')->seconds(false)->required(),
            DateTimePicker::make('spaetere_anreise')->label('Spätere Anreise')->seconds(false)
                ->rule($zeitraum)->helperText('Eine Anreise zum Beginn wird nicht gespeichert.'),
            DateTimePicker::make('fruehere_abreise')->label('Frühere Abreise')->seconds(false)
                ->rule($zeitraum)->afterOrEqual('spaetere_anreise'),
            CheckboxList::make('aufgaben')->label('Aufgaben')->columns(4)->columnSpanFull()
                ->options(fn (Anmeldung $record): array => Katalogwert::query()->withoutGlobalScopes()->where('katalog', Anmeldung::KATALOG_AUFGABE)
                    ->where(fn (Builder $q) => $q->where('inaktuell', false)->orWhereIn('wert', $record->aufgaben ?? []))
                    ->orderBy('wert')->pluck('klartext', 'wert')->all())
                ->visible($mitarbeiter),
            TextInput::make('absage_grund')->label('Grund der Absage')->maxLength(255)->columnSpan(2)
                ->visible(fn (Anmeldung $record): bool => $record->absage),
            DatePicker::make('stornierung_bestaetigt_am')->label('Stornierung bestätigt am')
                ->visible(fn (Anmeldung $record): bool => $record->stornierung),
            Toggle::make('gruppenanmeldung')->label('Gruppenanmeldung')->live()->inline(false),
            TextInput::make('gruppenanmeldung_durch')->label('Angemeldet durch')->maxLength(255)
                ->visible(fn (Get $get): bool => (bool) $get('gruppenanmeldung')),
            Bausteine::katalogfeld('aufmerksam', 'Aufmerksam geworden durch', Anmeldung::KATALOG_AUFMERKSAM),
            TextInput::make('quelle')->label('Quelle')->maxLength(255),
            TextInput::make('hinweistext')->label('Hinweis')->maxLength(255)->columnSpan(['md' => 2]),
            Toggle::make('anwesend')->label('Anwesend')->inline(false),
        ]);
    }

    private static function schriftverkehr(): Section
    {
        $minderjaehrig = fn (Anmeldung $record): bool => (($a = $record->freizeit->alterBeiBeginn($record->person)) !== null && $a < 18)
            || $record->elternbestaetigung || $record->elternbestaetigung_angefordert_am !== null;

        return Section::make('Schriftverkehr')->compact()->columns(['default' => 2, 'md' => 4])->schema([
            Toggle::make('teilnahmebestaetigung')->label('Bestätigung verschickt')->live()->inline(false),
            DatePicker::make('teilnahmebestaetigung_am')->label('am')
                ->visible(fn (Get $get): bool => (bool) $get('teilnahmebestaetigung')),
            Toggle::make('teilnahmebestaetigung_per_post')->label('per Post')->inline(false)
                ->visible(fn (Get $get): bool => (bool) $get('teilnahmebestaetigung')),
            TextEntry::make('empfang_text')->label('Empfang per Link bestätigt')
                ->state(fn (Anmeldung $record): string => $record->empfang_bestaetigt_am?->format('d.m.Y H:i') ?? 'noch nicht')
                ->color(fn (Anmeldung $record): string => $record->empfang_bestaetigt_am ? 'success' : 'gray')
                ->visible(fn (Anmeldung $record): bool => $record->empfang_bestaetigt_am !== null || filled($record->bestaetigungscode)),
            Toggle::make('elternbestaetigung')->label('Elternbestätigung liegt vor')->inline(false)->visible($minderjaehrig),
            DatePicker::make('elternbestaetigung_angefordert_am')->label('angefordert am')->visible($minderjaehrig),
            Toggle::make('freizeitbrief')->label('Freizeitbrief verschickt')->live()->inline(false),
            DatePicker::make('freizeitbrief_am')->label('am')->visible(fn (Get $get): bool => (bool) $get('freizeitbrief')),
            TextEntry::make('mahnung_text')->label('Gemahnt')
                ->state(fn (Anmeldung $record): string => ($record->mahnstufe >= 2 ? 'Mahnung' : 'Zahlungserinnerung')
                    .($record->angemahnt_am ? ' am '.$record->angemahnt_am->format('d.m.Y') : ''))
                ->visible(fn (Anmeldung $record): bool => $record->mahnstufe > 0),
        ]);
    }

    /** Gruppe (Munus 1: Reiter „Gruppe“) mit Gruppenleiter und Belegung */
    private static function gruppe(): Section
    {
        return Section::make('Gruppe')->compact()
            ->visible(fn (Anmeldung $record): bool => Anmeldungsaktionen::hatGruppen($record))
            ->afterHeader([Anmeldungsaktionen::gruppe()->label('Ändern')->link()->icon(Heroicon::OutlinedPencilSquare)])
            ->schema([
                TextEntry::make('gruppe_text')->hiddenLabel()
                    ->state(function (Anmeldung $record): HtmlString {
                        $g = Anmeldungsaktionen::gruppeVon($record);
                        if ($g === null) {
                            return new HtmlString('<span class="text-gray-500">Keine Gruppe</span>');
                        }
                        $leitung = $g->person_id === $record->person_id ? 'leitet die Gruppe'
                            : ($g->person ? 'Leitung: '.e($g->person->name()) : 'noch ohne Gruppenleiter');

                        return new HtmlString('<div class="font-medium">'.e($g->titel).'</div><div class="text-sm text-gray-500">'.$leitung
                            .' · '.Ressource::mitglieder($g).($g->freitext() !== '' ? ' · '.e($g->freitext()) : '').'</div>');
                    }),
                Actions::make([Anmeldungsaktionen::gruppenleiter()->link()])->key('gruppenaktionen'),
            ]);
    }

    /** Optionen (Munus 1: Reiter „Optionen“): je Option die gewählte Auswahlmöglichkeit */
    private static function optionen(): Section
    {
        return Section::make('Optionen')->compact()
            ->visible(fn (Anmeldung $record): bool => Anmeldungsaktionen::hatOptionen($record))
            ->schema(function (Anmeldung $record): array {
                $record->load('zuordnungen');

                return $record->freizeit->optionen()->with('ressourcen')->get()
                    ->filter(fn (Freizeitoption $o): bool => $o->aktuell || $o->auswahlVon($record) !== null)
                    ->map(fn (Freizeitoption $o): Grid => Grid::make(['default' => 4])->schema([
                        TextEntry::make('option_'.$o->id)->label($o->titel)->columnSpan(3)
                            ->state(function () use ($o, $record): HtmlString {
                                $r = $o->auswahlVon($record);

                                return new HtmlString($r === null ? '<span class="text-gray-500">Keine Auswahl</span>'
                                    : e($r->titel).((float) $r->aufpreis != 0 ? ' <span class="text-gray-500">'.e(Buchung::euro((float) $r->aufpreis)).'</span>' : ''));
                            }),
                        Actions::make([Anmeldungsaktionen::option($o)])->key('optionsaktion_'.$o->id)->alignEnd(),
                    ]))->values()->all();
            });
    }

    /**
     * Die gerade passenden Schreiben, je als PDF oder per Mail; vermerkt an der Anmeldung. Alle
     * Schreiben und weitere Einstellungen (z. B. Kopie an den Gruppenleiter) gibt es oben unter
     * „Bestätigung / Schreiben“.
     */
    private static function bestaetigungen(): Section
    {
        return Section::make('Bestätigungen')->compact()
            ->visible(fn (): bool => Bestaetigungsaktion::darf())
            ->description('Passend zum Stand der Anmeldung; alle Schreiben oben unter „Bestätigung / Schreiben“.')
            ->schema(fn (Anmeldung $record): array => array_map(
                fn (string $schluessel): Grid => Grid::make(['default' => 3])->schema([
                    TextEntry::make('schreiben_'.$schluessel)->hiddenLabel()->columnSpan(2)->state(Schreiben::bezeichnung($schluessel)),
                    Actions::make([
                        Action::make('pdf_'.$schluessel)->label('PDF')->tooltip('Als PDF zum Drucken')->iconButton()
                            ->icon(Heroicon::OutlinedDocumentArrowDown)->color('gray')
                            ->action(fn (Anmeldung $record): mixed => Bestaetigungsaktion::ausfuehren(collect([$record]),
                                ['schreiben' => $schluessel, 'ausgabe' => 'pdf', 'vermerken' => true, 'kopie' => false])),
                        Action::make('mail_'.$schluessel)->label('Mail')->tooltip('Per Mail mit PDF senden')->iconButton()
                            ->icon(Heroicon::OutlinedEnvelope)
                            ->disabled(fn (Anmeldung $record): bool => Versand::nachMailadresse(collect([$record]))['mit']->isEmpty())
                            ->requiresConfirmation()->modalHeading(Schreiben::bezeichnung($schluessel).' per Mail senden')
                            ->modalDescription(fn (Anmeldung $record): string => 'An '.$record->person->name().'. Das Schreiben wird an der Anmeldung vermerkt.')
                            ->modalSubmitActionLabel('Senden')
                            ->action(fn (Anmeldung $record): mixed => Bestaetigungsaktion::ausfuehren(collect([$record]),
                                ['schreiben' => $schluessel, 'ausgabe' => 'mail', 'vermerken' => true, 'kopie' => false])),
                    ])->alignEnd(),
                ]),
                Schreiben::passend($record),
            ));
    }

    private static function fuehrungszeugnis(): Section
    {
        return Section::make('Führungszeugnis')->compact()
            ->visible(fn (Anmeldung $record): bool => Anmeldungsaktionen::siehtFuehrungszeugnisse() && $record->fuehrungszeugnisStand() !== null)
            ->schema([
                TextEntry::make('fuehrungszeugnis_text')->hiddenLabel()->badge()
                    ->state(fn (Anmeldung $record): string => Fuehrungszeugnis::STAENDE[$record->fuehrungszeugnisStand() ?? 'gueltig'][0])
                    ->color(fn (Anmeldung $record): string => Fuehrungszeugnis::STAENDE[$record->fuehrungszeugnisStand() ?? 'gueltig'][1]),
                Actions::make([Anmeldungsaktionen::befreien()->link(), Anmeldungsaktionen::befreiungAufheben()->link()]),
            ]);
    }

    /** Verlauf: Mails an die Person zu dieser Freizeit und das Änderungsprotokoll der Anmeldung. */
    private static function verlauf(): Section
    {
        return Section::make('Verlauf')->compact()->columnSpanFull()->collapsible()->collapsed()
            ->schema([
                TextEntry::make('verlauf_text')->hiddenLabel()->html()
                    ->state(function (Anmeldung $record): string {
                        $eintraege = collect();
                        $mails = MailversandEmpfaenger::query()->where('empfaenger_typ', 'person')->where('empfaenger_id', $record->person_id)
                            ->whereHas('mailversand', fn (Builder $q) => $q->where('freizeit_id', $record->freizeit_id))
                            ->with('mailversand')->latest('id')->limit(30)->get();
                        foreach ($mails as $m) {
                            $eintraege->push([$m->gesendet_am ?? $m->mailversand->angelegt_am, 'Mail: '.$m->mailversand->betreff
                                .' ('.($m->gesendet_am ? 'gesendet' : ($m->fehler ? 'Fehler' : 'offen')).')']);
                        }
                        if (auth()->user()?->can('viewAny', Protokolleintrag::class)) {
                            $protokoll = Protokolleintrag::query()->where('tabelle', 'anmeldungen')->where('datensatz_id', $record->id)
                                ->with('benutzer')->latest('id')->limit(30)->get();
                            foreach ($protokoll as $p) {
                                $felder = implode(', ', array_keys($p->aenderungen ?? []));
                                $eintraege->push([$p->zeitpunkt, ucfirst($p->aktion).($felder !== '' ? ': '.$felder : '')
                                    .($p->benutzer ? ' ('.$p->benutzer->name().')' : '')]);
                            }
                        }
                        if ($eintraege->isEmpty()) {
                            return '<span class="text-gray-500">Noch nichts</span>';
                        }

                        return $eintraege->sortByDesc(fn (array $e): string => $e[0] instanceof CarbonInterface ? $e[0]->toDateTimeString() : '')
                            ->map(fn (array $e): string => '<div><span class="text-gray-500">'.e($e[0]?->format('d.m.Y H:i') ?? '').'</span> '.e($e[1]).'</div>')
                            ->implode('');
                    }),
            ]);
    }

    /**
     * Alle Anmeldungen (Munus 1: Reiter „Anmeldungen“ im Hauptmenü mit der Standardsuche und
     * die Anmeldungssuche im Finanzmenü): Suche nach Nummer und Name, Filter nach Freizeit,
     * Jahr, Status und Stand, mit offenem Betrag. Ein Klick öffnet die Seite der Anmeldung.
     */
    public static function table(Table $table): Table
    {
        $buchhaltung = Anmeldungsaktionen::siehtBuchhaltung();

        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->select('anmeldungen.*')
                ->when($buchhaltung, fn (Builder $q) => $q->selectRaw(Teilnehmerkonto::offenSql().' as offen_betrag')))
            ->defaultSort(fn (Builder $query) => $query
                ->orderByDesc(Freizeit::query()->select('beginn')->whereColumn('freizeiten.id', 'anmeldungen.freizeit_id'))
                ->orderBy(Person::query()->select('nachname')->whereColumn('personen.id', 'anmeldungen.person_id'))
                ->orderBy(Person::query()->select('vorname')->whereColumn('personen.id', 'anmeldungen.person_id')))
            ->searchPlaceholder('Nummer oder Name')
            ->columns([
                TextColumn::make('id')->label('Nr.')->alignEnd()->sortable()
                    ->searchable(query: fn (Builder $query, string $search): Builder => ctype_digit(trim($search))
                        ? $query->orWhere('anmeldungen.id', (int) $search) : $query),
                TextColumn::make('person.nachname')->label('Name')->weight('medium')
                    ->formatStateUsing(fn (Anmeldung $record): string => $record->person?->name() ?? '–')
                    ->description(fn (Anmeldung $record): ?string => $record->person?->geburtsdatum?->format('d.m.Y'))
                    ->searchable(query: fn (Builder $query, string $search): Builder => $query->orWhereHas('person',
                        fn (Builder $p) => collect(preg_split('/[\s,]+/', trim($search)) ?: [])->filter()
                            ->each(fn (string $wort) => $p->where(fn (Builder $w) => $w->where('nachname', 'like', $wort.'%')
                                ->orWhere('vorname', 'like', $wort.'%')->orWhere('rufname', 'like', $wort.'%'))))),
                TextColumn::make('freizeit.titel')->label('Freizeit')
                    ->description(fn (Anmeldung $record): ?string => $record->freizeit ? self::freizeitzeile($record->freizeit) : null),
                TextColumn::make('status')->label('Als')
                    ->formatStateUsing(fn ($state): string => (string) Katalogwert::klartext(Anmeldung::KATALOG_STATUS, (int) $state)),
                TextColumn::make('stand')->label('Stand')->badge()
                    ->state(fn (Anmeldung $record): string => Anmeldung::STAENDE[$record->stand()][0])
                    ->color(fn (Anmeldung $record): string => Anmeldung::STAENDE[$record->stand()][1]),
                TextColumn::make('angemeldet_am')->label('Angemeldet am')->date('d.m.Y')->sortable()->toggleable(),
                TextColumn::make('offen_betrag')->label('Offen')->alignEnd()->visible($buchhaltung)
                    ->formatStateUsing(fn ($state): string => (float) $state == 0 ? '–' : Buchung::euro((float) $state))
                    ->color(fn ($state): ?string => (float) $state > 0 ? 'danger' : ((float) $state < 0 ? 'warning' : null)),
            ])
            ->filters([
                SelectFilter::make('freizeit_id')->label('Freizeit')->searchable()->preload()
                    ->relationship('freizeit', 'titel', fn (Builder $q) => $q->orderByDesc('beginn'))
                    ->getOptionLabelFromRecordUsing(fn (Freizeit $record): string => $record->titel.($record->beginn ? ' ('.$record->beginn->format('d.m.Y').')' : '')),
                SelectFilter::make('jahr')->label('Jahr der Freizeit')
                    ->options(fn (): array => Freizeit::query()->whereNotNull('beginn')->orderByDesc('beginn')->pluck('beginn')
                        ->map(fn ($b): int => (int) Carbon::parse($b)->year)->unique()->mapWithKeys(fn (int $j): array => [$j => (string) $j])->all())
                    ->query(fn (Builder $query, array $data): Builder => blank($data['value'] ?? null) ? $query
                        : $query->whereHas('freizeit', fn (Builder $f) => $f->whereYear('beginn', (int) $data['value']))),
                SelectFilter::make('kreis')->label('Als')
                    ->options(['teilnehmer' => 'Teilnehmer und Begleitpersonen', 'mitarbeiter' => 'Mitarbeiter'])
                    ->query(fn (Builder $query, array $data): Builder => match ($data['value'] ?? null) {
                        'teilnehmer' => $query->teilnehmer(), 'mitarbeiter' => $query->mitarbeiter(), default => $query
                    }),
                SelectFilter::make('stand')->label('Stand')
                    ->options(array_map(fn (array $s): string => ucfirst($s[0]), Anmeldung::STAENDE))
                    ->query(fn (Builder $query, array $data): Builder => filled($data['value'] ?? null) ? $query->mitStand($data['value']) : $query),
                Filter::make('offen')->label('Noch nicht vollständig bezahlt')->toggle()->visible($buchhaltung)
                    ->query(fn (Builder $query): Builder => $query->whereRaw(Teilnehmerkonto::offenSql().' > 0')),
                Filter::make('guthaben')->label('Rückzahlung offen (Guthaben)')->toggle()->visible($buchhaltung)
                    ->query(fn (Builder $query): Builder => $query->whereRaw(Teilnehmerkonto::offenSql().' < 0')),
            ])
            ->filtersFormColumns(2)
            ->recordActions([Sprung::zurPerson()])
            ->recordUrl(fn (Anmeldung $record): string => self::getUrl('bearbeiten', ['record' => $record]))
            ->emptyStateHeading('Keine Anmeldungen gefunden')
            ->paginated([25, 50, 100])->defaultPaginationPageOption(25);
    }

    public static function getPages(): array
    {
        return [
            'index' => AnmeldungenListe::route('/'),
            'bearbeiten' => AnmeldungBearbeiten::route('/{record}'),
        ];
    }
}

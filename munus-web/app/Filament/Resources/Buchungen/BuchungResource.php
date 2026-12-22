<?php

namespace App\Filament\Resources\Buchungen;

use App\Filament\Aktionen\Vorlagenaktionen;
use App\Filament\Formular\Auswahlfeld;
use App\Filament\Formular\Auswahlliste;
use App\Filament\Resources\Buchungen\Seiten\BuchungenVerwalten;
use App\Filament\Stammdaten\Sprung;
use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungskonto;
use App\Models\Buchungsschlagwort;
use App\Models\Freizeit;
use App\Models\Gemeinde;
use App\Models\Jugendring;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\Ressource;
use App\Models\Verband;
use BackedEnum;
use Closure;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Hidden;
use Filament\Forms\Components\Radio;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\Group;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Schemas\Schema;
use Filament\Support\Enums\Alignment;
use Filament\Support\Enums\Width;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\Summarizers\Sum;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Filters\TrashedFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
use UnitEnum;

/**
 * Buchungen (Munus 1: Buchungen). Formular, Spalten und Aktionen nutzen auch die Reiter
 * „Buchungen“ bei Freizeit und Person.
 */
class BuchungResource extends Resource
{
    protected static ?string $model = Buchung::class;

    protected static ?string $modelLabel = 'Buchung';

    protected static ?string $pluralModelLabel = 'Buchungen';

    protected static ?string $slug = 'buchungen';

    protected static string|UnitEnum|null $navigationGroup = 'Buchhaltung';

    protected static ?int $navigationSort = 10;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBanknotes;

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->withTrashed()
            ->with(['buchungsart', 'buchungskonto.kategorie', 'freizeit', 'person', 'buchungsschlagwort', 'storno']);
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->components(self::felder());
    }

    /**
     * Felder des Formulars, kompakt wie die Buchungsmaske von Munus 1: links die Angaben, die
     * Verknüpfungen in eigenen Farben, rechts die Auswahlliste des zuletzt angeklickten Feldes.
     *
     * Bei einer Freizeit steht die Freizeit fest, bei einer Person die Person. Ist die Buchung
     * gesperrt, lässt sich nur der Zusatztext ändern. Welche Buchungsarten wählbar sind, richtet
     * sich nach dem Zweck (Buchungsart::passtZu: Buchungskonto, Freizeit, Anmeldung, Planwert der
     * Kalkulation mit $planung), beim Verbuchen eines Umsatzes ($umsatz) ohne Planwerte und
     * Forderungen, und nach dem Vorzeichen des Betrags (Buchungsart::passtZuBetrag).
     *
     * @return list<Grid>
     */
    public static function felder(?Freizeit $freizeit = null, ?Person $person = null, bool $planung = false, bool $umsatz = false,
        ?Anmeldung $anmeldungFest = null): array
    {
        // An der Anmeldung (Teilnehmerkonto) stehen Freizeit und Anmeldung fest.
        $freizeit = $anmeldungFest?->freizeit ?? $freizeit;
        $gesperrt = fn (?Buchung $record): bool => (bool) $record?->istGesperrt();
        $art = fn (Get $get): ?Buchungsart => filled($get('buchungsart_id')) ? Buchungsart::query()->find($get('buchungsart_id')) : null;
        $freizeitId = fn (Get $get): ?int => $freizeit?->id ?? (filled($get('freizeit_id')) ? (int) $get('freizeit_id') : null);
        $zuordnung = fn (Get $get): string => match (true) {
            $planung => 'freizeit',
            $anmeldungFest !== null => 'anmeldung',
            default => $get('zuordnung') ?: ($freizeit !== null ? 'freizeit' : 'konto'),
        };
        $zweck = fn (string $zuordnung): string => match (true) {
            $planung => 'planung',
            $zuordnung === 'freizeit' => 'freizeit',
            $zuordnung === 'anmeldung' => 'anmeldung',
            $person !== null => 'person',
            default => 'konto',
        };
        $betrag = fn (Get $get): ?float => is_numeric($get('betrag')) ? (float) $get('betrag') : null;
        $anmeldung = fn (Get $get): ?Anmeldung => $anmeldungFest ?? ($zuordnung($get) === 'anmeldung' && filled($get('anmeldung_id'))
            ? Anmeldung::query()->find($get('anmeldung_id')) : null);
        $erlaubt = fn (Get $get, ?Buchung $record = null): array => Buchungsart::erlaubt($zweck($zuordnung($get)), $umsatz,
            $record?->buchungsart_id, $betrag($get), $anmeldung($get), (bool) $get('weitere_arten'));
        // Passt die gewählte Art nach einer Änderung nicht mehr, wird sie geleert.
        $artPruefen = function (Get $get, Set $set, ?Buchung $record) use ($erlaubt): void {
            if (filled($get('buchungsart_id')) && ! in_array((int) $get('buchungsart_id'), $erlaubt($get, $record), true)) {
                $set('buchungsart_id', null);
            }
        };
        $zuordnungen = $planung ? [] : array_filter([
            'konto' => $freizeit === null ? 'Buchungskonto' : null,
            'freizeit' => 'Freizeit',
            'anmeldung' => 'Anmeldung',
        ]);

        $links = [
            DatePicker::make('datum')->label('Buchungsdatum')->required()->default(fn (): string => today()->toDateString())
                ->disabled($gesperrt),
            TextInput::make('betrag')->label('Buchungsbetrag')->required()->numeric()->suffix('€')->live(onBlur: true)
                ->rule('not_in:0')->validationMessages(['not_in' => 'Der Betrag darf nicht 0 sein.'])
                ->placeholder('Ausgaben negativ, z. B. -25.50')
                ->afterStateUpdated($artPruefen)
                ->disabled($gesperrt),
            Radio::make('zuordnung')->label('Gebucht auf')->inline()->live()->dehydrated(false)->columnSpanFull()
                ->options($zuordnungen)->default($freizeit !== null ? 'freizeit' : 'konto')
                ->afterStateHydrated(function (Radio $component, ?Buchung $record): void {
                    if ($record !== null) {
                        $component->state(match (true) {
                            $record->anmeldung_id !== null => 'anmeldung',
                            $record->freizeit_id !== null => 'freizeit',
                            default => 'konto',
                        });
                    }
                })
                ->afterStateUpdated(function (Get $get, Set $set, ?string $state, ?Buchung $record) use ($artPruefen, $freizeitId): void {
                    if ($state === 'konto') {
                        $set('freizeit_id', null);
                    } else {
                        $set('buchungskonto_id', null);
                    }
                    $set('anmeldung_id', null);
                    $artPruefen($get, $set, $record);
                    // Die Liste zeigt gleich, was als Nächstes zu wählen ist.
                    $set(Auswahlfeld::LISTE, match (true) {
                        $state === 'konto' => filled($get('buchungsart_id')) ? 'buchungskonto_id' : 'buchungsart_id',
                        $freizeitId($get) === null => 'freizeit_id',
                        $state === 'anmeldung' => 'anmeldung_id',
                        default => 'buchungsart_id',
                    });
                })
                // Bei einer Freizeit wird nur auf die Freizeit gebucht (Munus 1); Buchungen einer Anmeldung bleiben bearbeitbar.
                ->hidden($planung || $freizeit !== null)->disabled($gesperrt),
            Auswahlfeld::make('buchungsart_id')->label('Buchungsart')->farbe('rot')->required()->live()->columnSpanFull()
                ->optionen(fn (Get $get, ?Buchung $record, string $suche): array => self::suchen(
                    Buchungsart::auswahl($zweck($zuordnung($get)), $umsatz, $record?->buchungsart_id, $betrag($get), $anmeldung($get), (bool) $get('weitere_arten')), $suche))
                ->text(fn ($wert): ?string => ($a = Buchungsart::query()->find($wert)) ? $a->id.' '.$a->titel : null)
                ->in(fn (Get $get, ?Buchung $record): array => $erlaubt($get, $record))
                ->validationMessages(['in' => 'Diese Buchungsart passt nicht zum Betrag oder zur Zuordnung.'])
                ->helperText(fn (Get $get): ?string => $anmeldung($get) === null && $zuordnung($get) === 'anmeldung' ? 'Zuerst die Anmeldung wählen.' : null)
                ->disabled($gesperrt),
            Toggle::make('weitere_arten')->label('Weitere Buchungsarten')
                ->helperText('Seltene Arten der Anmeldung, z. B. Teilnehmergebühren oder Gruppenrabatt.')
                ->live()->dehydrated(false)->columnSpanFull()
                ->afterStateUpdated($artPruefen)
                ->visible(fn (Get $get): bool => $zuordnung($get) === 'anmeldung')->disabled($gesperrt),
            TextInput::make('text')->label('Buchungstext')->maxLength(250)->columnSpanFull()
                ->helperText(fn (Get $get): ?string => $art($get)?->titel_uebernehmen ? 'Bleibt es leer, wird die Buchungsart übernommen.' : null)
                ->disabled($gesperrt),
            // Belegnummer und „Beleg fehlt“ in einer Zeile wie in Munus 1
            Grid::make(['default' => 1, 'sm' => 12])->columnSpanFull()->extraAttributes(['class' => 'munus-belegzeile'])->schema([
                TextInput::make('belegnummer')->label('Belegnummer')->maxLength(50)->columnSpan(['sm' => 9])->disabled($gesperrt),
                Toggle::make('beleg_fehlt')->label('Beleg fehlt')->inline()->inlineLabel(false)->columnSpan(['sm' => 3])
                    ->extraFieldWrapperAttributes(['class' => 'munus-beleg-fehlt'])->disabled($gesperrt),
            ]),
            TextInput::make('zusatztext')->label('Zusatz (interne Notiz)')->maxLength(255)->columnSpanFull(),
            Auswahlfeld::make('buchungsschlagwort_id')->label('Schlagwort')->farbe('grau')->columnSpanFull()
                ->optionen(fn (?Buchung $record, string $suche): array => self::suchen(Buchungsschlagwort::query()->orderBy('titel')->get()
                    ->filter(fn (Buchungsschlagwort $s): bool => $s->aktuell || $s->id === $record?->buchungsschlagwort_id)
                    ->pluck('titel', 'id')->all(), $suche))
                ->text(fn ($wert): ?string => Buchungsschlagwort::query()->find($wert)?->titel)
                ->disabled($gesperrt),
            Auswahlfeld::make('buchungskonto_id')->label('Buchungskonto')->farbe('blau')->live()->columnSpanFull()
                ->optionen(fn (?Buchung $record, string $suche): array => self::suchen(Buchungskonto::query()->with('kategorie')->get()
                    ->filter(fn (Buchungskonto $k): bool => $k->aktuell || $k->id === $record?->buchungskonto_id)
                    ->sortBy(fn (Buchungskonto $k): string => $k->kontonummer())
                    ->mapWithKeys(fn (Buchungskonto $k): array => [$k->id => $k->bezeichnung()])->all(), $suche))
                ->text(fn ($wert): ?string => Buchungskonto::query()->with('kategorie')->find($wert)?->bezeichnung())
                ->visible(fn (Get $get): bool => $zuordnung($get) === 'konto')
                ->required(fn (Get $get): bool => $zuordnung($get) === 'konto')
                ->dehydratedWhenHidden()->disabled($gesperrt),
            Auswahlfeld::make('freizeit_id')->label('Verknüpfte Freizeit')->farbe('gruen')->live()->columnSpanFull()
                ->optionen(fn (string $suche): array => Freizeit::query()->withoutTrashed()
                    ->when($suche !== '', fn (Builder $q) => $q->where('titel', 'like', '%'.$suche.'%'))
                    ->orderByDesc('beginn')->limit(Auswahlfeld::HOECHSTENS)->get()
                    ->mapWithKeys(fn (Freizeit $f): array => [$f->id => $f->bezeichnung()])->all())
                ->text(fn ($wert): ?string => Freizeit::withTrashed()->find($wert)?->bezeichnung())
                ->afterStateUpdated(function (Get $get, Set $set) use ($zuordnung): void {
                    $set('anmeldung_id', null);
                    $set('ressource_id', null);
                    $set(Auswahlfeld::LISTE, $zuordnung($get) === 'anmeldung' ? 'anmeldung_id' : 'buchungsart_id');
                })
                ->visible(fn (Get $get): bool => $freizeit === null && $zuordnung($get) !== 'konto')
                ->required(fn (Get $get): bool => $freizeit === null && $zuordnung($get) !== 'konto')
                ->dehydratedWhenHidden($freizeit === null)->disabled($gesperrt),
            Auswahlfeld::make('anmeldung_id')->label('Verknüpfte Anmeldung')->farbe('tuerkis')->live()->columnSpanFull()
                ->optionen(fn (Get $get, string $suche): array => ($id = $freizeitId($get)) === null ? [] : self::suchen(Anmeldung::query()
                    ->where('freizeit_id', $id)->when($person, fn (Builder $q) => $q->where('person_id', $person->id))->with('person')->get()
                    ->sortBy(fn (Anmeldung $a): string => $a->person->name())
                    ->mapWithKeys(fn (Anmeldung $a): array => [$a->id => self::anmeldungstext($a)])->all(), $suche))
                ->text(fn ($wert): ?string => ($a = Anmeldung::query()->with('person')->find($wert)) ? self::anmeldungstext($a) : null)
                ->afterStateUpdated(function (Get $get, Set $set, ?Buchung $record) use ($artPruefen): void {
                    $artPruefen($get, $set, $record);
                    $set(Auswahlfeld::LISTE, 'buchungsart_id');
                })
                ->helperText(fn (Get $get): ?string => $freizeitId($get) === null ? 'Zuerst die Freizeit wählen.' : null)
                ->visible(fn (Get $get): bool => $anmeldungFest === null && $zuordnung($get) === 'anmeldung')
                ->required(fn (Get $get): bool => $anmeldungFest === null && $zuordnung($get) === 'anmeldung')
                ->disabled($gesperrt),
            Auswahlfeld::make('ressource_id')->label('Gruppe oder Auswahlmöglichkeit')->farbe('gruen')->columnSpanFull()
                ->optionen(fn (Get $get, string $suche): array => ($id = $freizeitId($get)) === null ? [] : self::suchen(Freizeit::query()->find($id)
                    ?->ressourcen()->orderBy('titel')->pluck('titel', 'id')->all() ?? [], $suche))
                ->text(fn ($wert): ?string => Ressource::query()->find($wert)?->titel)
                // Gruppe oder Option gehört zu einer Anmeldung, nicht zu allgemeinen Freizeitkosten.
                ->visible(fn (Get $get): bool => $zuordnung($get) === 'anmeldung' && $freizeitId($get) !== null)
                ->disabled($gesperrt),
            Auswahlfeld::make('person_id')->label('Verknüpfte Person')->farbe('gelb')->columnSpanFull()
                ->optionen(fn (string $suche): array => Person::query()->withoutTrashed()->nichtAnonymisiert()
                    ->when($suche !== '', fn (Builder $q) => $q->where(fn (Builder $q) => $q->where('nachname', 'like', '%'.$suche.'%')
                        ->orWhere('vorname', 'like', '%'.$suche.'%')))
                    ->orderBy('nachname')->orderBy('vorname')->limit(Auswahlfeld::HOECHSTENS)->get()
                    ->mapWithKeys(fn (Person $p): array => [$p->id => $p->auswahltext()])->all())
                ->text(fn ($wert): ?string => Person::withTrashed()->find($wert)?->auswahltext())
                ->visible(fn (Get $get): bool => $person === null && ($a = $art($get)) !== null && ! $a->bei_anmeldung && ($a->mit_person || $a->person_pflicht))
                ->required(fn (Get $get): bool => (bool) $art($get)?->person_pflicht)
                ->disabled($gesperrt),
            self::stammdatenfeld('organisation_id', 'Verknüpfte Organisation', 'beige', Organisation::class)->disabled($gesperrt),
            self::stammdatenfeld('gemeinde_id', 'Verknüpfte Gemeinde', 'violett', Gemeinde::class)->disabled($gesperrt),
            self::stammdatenfeld('verband_id', 'Verknüpfter Verband', 'orange', Verband::class)->disabled($gesperrt),
        ];

        return [
            Grid::make(['default' => 1, 'lg' => 5])->columnSpanFull()->schema([
                Section::make()->inlineLabel()->columnSpan(['default' => 1, 'lg' => 3])
                    ->description(fn (?Buchung $record): ?string => ($grund = $record?->sperrgrund())
                        ? "Nur der Zusatz lässt sich ändern, weil {$grund}. Korrekturen gehen über „Stornieren“." : null)
                    ->schema($links),
                Group::make([
                    Auswahlliste::make()->default('buchungsart_id'),
                    Hidden::make(Auswahlliste::FILTER)->dehydrated(false),
                ])->extraAttributes(['class' => 'munus-auswahlspalte'])->columnSpan(['default' => 1, 'lg' => 2]),
            ]),
        ];
    }

    /** Name, Rolle und Stand, z. B. „Beispiel, Anna (Mitarbeiter, angemeldet)“: Davon hängen die Buchungsarten ab. */
    private static function anmeldungstext(Anmeldung $anmeldung): string
    {
        $rolle = match (true) {
            $anmeldung->status >= Anmeldung::STATUS_MITARBEITER => 'Mitarbeiter',
            $anmeldung->status >= Anmeldung::STATUS_BEGLEITPERSON => 'Begleitperson',
            default => 'Teilnehmer',
        };

        return $anmeldung->person->name().' ('.$rolle.', '.$anmeldung->stand().')';
    }

    /**
     * Einträge, die den Suchtext enthalten (ohne Unterschied von Groß- und Kleinschreibung),
     * höchstens Auswahlfeld::HOECHSTENS.
     *
     * @param  array<int|string, string>  $eintraege
     * @return array<int|string, string>
     */
    private static function suchen(array $eintraege, string $suche): array
    {
        if ($suche !== '') {
            $eintraege = array_filter($eintraege, fn (string $text): bool => mb_stripos($text, $suche) !== false);
        }

        return array_slice($eintraege, 0, Auswahlfeld::HOECHSTENS, true);
    }

    /** @param  class-string<Model>  $modell */
    private static function stammdatenfeld(string $feld, string $bezeichnung, string $farbe, string $modell): Auswahlfeld
    {
        $spalten = match ($modell) {
            Jugendring::class => ['ort'],
            Gemeinde::class => ['name', 'ort'],
            default => ['name'],
        };
        $text = fn (Model $m): string => method_exists($m, 'bezeichnung') ? $m->bezeichnung() : (string) $m->getAttribute('name');

        return Auswahlfeld::make($feld)->label($bezeichnung)->farbe($farbe)->columnSpanFull()
            ->optionen(fn (string $suche): array => $modell::query()->withoutTrashed()
                ->when($suche !== '', fn (Builder $q) => $q->where(function (Builder $q) use ($spalten, $suche): void {
                    foreach ($spalten as $spalte) {
                        $q->orWhere($spalte, 'like', '%'.$suche.'%');
                    }
                }))
                ->orderBy($spalten[0])->limit(Auswahlfeld::HOECHSTENS)->get()
                ->mapWithKeys(fn (Model $m): array => [$m->getKey() => $text($m)])->all())
            ->text(fn ($wert): ?string => ($m = $modell::withTrashed()->find($wert)) ? $text($m) : null);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns(self::spalten())
            ->defaultSort('datum', 'desc')
            ->filters(self::filter())
            ->headerActions([])
            ->recordActions(self::zeilenaktionen())
            ->toolbarActions([Vorlagenaktionen::belegaufkleberSammel()])
            ->emptyStateHeading('Noch keine Buchungen');
    }

    /** @return list<TextColumn> */
    public static function spalten(bool $mitFreizeit = true, bool $mitPerson = true): array
    {
        return array_values(array_filter([
            TextColumn::make('datum')->label('Datum')->date('d.m.Y')->sortable(),
            TextColumn::make('buchungsart_id')->label('Art')->sortable()
                ->formatStateUsing(fn (Buchung $record): string => $record->buchungsart_id.' '.$record->buchungsart->titel)
                ->limit(30)->tooltip(fn (Buchung $record): string => $record->buchungsart->titel),
            $mitFreizeit ? TextColumn::make('zuordnung')->label('Konto oder Freizeit')
                ->state(fn (Buchung $record): string => $record->buchungskonto?->bezeichnung() ?? $record->freizeit?->titel ?? '')
                ->limit(35) : null,
            $mitPerson ? TextColumn::make('person.nachname')->label('Person')
                ->formatStateUsing(fn (Buchung $record): string => $record->person?->name() ?? '')->toggleable() : null,
            TextColumn::make('text')->label('Buchungstext')->searchable()->limit(40)->wrap(),
            TextColumn::make('betrag')->label('Betrag')->sortable()->alignment(Alignment::End)
                ->formatStateUsing(fn (string $state): string => Buchung::euro($state))
                ->color(fn (string $state): ?string => (float) $state < 0 ? 'danger' : null)
                ->summarize(Sum::make()->label('Saldo EÜR')->formatStateUsing(fn ($state): string => Buchung::euro($state))
                    ->query(fn ($query) => $query->whereNull('buchungen.geloescht_am')
                        ->whereIn('buchungen.buchungsart_id', Buchungsart::query()->where('euer', true)->select('id')))),
            TextColumn::make('belegnummer')->label('Beleg')->searchable()
                ->state(fn (Buchung $record): ?string => $record->belegnummer ?: ($record->beleg_fehlt ? 'fehlt' : null))
                ->description(fn (Buchung $record): ?string => $record->beleg_fehlt && $record->belegnummer ? 'Beleg fehlt' : null)
                ->color(fn (Buchung $record): ?string => $record->beleg_fehlt ? 'danger' : null)
                ->toggleable(),
            TextColumn::make('buchungsschlagwort.titel')->label('Schlagwort')->toggleable(isToggledHiddenByDefault: true),
            TextColumn::make('stand')->label('Stand')->badge()
                ->state(fn (Buchung $record): array => array_values(array_filter([
                    $record->trashed() ? 'Gelöscht' : null,
                    $record->storno_von_id !== null ? 'Storno' : null,
                    $record->storno !== null ? 'Storniert' : null,
                    ! $record->trashed() && $record->istGesperrt() ? 'Gesperrt' : null,
                ])))
                ->color(fn (string $state): string => match ($state) {
                    'Gelöscht' => 'danger', 'Storno', 'Storniert' => 'warning', default => 'gray',
                }),
            TextColumn::make('zusatztext')->label('Zusatztext')->limit(40)->toggleable(isToggledHiddenByDefault: true),
        ]));
    }

    /** @return list<SelectFilter|TernaryFilter|TrashedFilter|Filter> */
    public static function filter(bool $mitFreizeit = true): array
    {
        $jahre = fn (): array => collect(range((int) today()->year + 1, (int) (Buchung::withTrashed()->min('datum')
            ? substr((string) Buchung::withTrashed()->min('datum'), 0, 4) : today()->year)))
            ->mapWithKeys(fn (int $jahr): array => [$jahr => (string) $jahr])->all();

        return array_values(array_filter([
            SelectFilter::make('jahr')->label('Jahr')->options($jahre)
                ->query(fn (Builder $query, array $data) => filled($data['value'] ?? null) ? $query->whereYear('datum', (int) $data['value']) : $query),
            SelectFilter::make('buchungsart_id')->label('Buchungsart')->multiple()
                ->options(fn (): array => Buchungsart::query()->orderBy('id')->get()
                    ->mapWithKeys(fn (Buchungsart $a): array => [$a->id => $a->id.' '.$a->titel])->all()),
            SelectFilter::make('buchungskonto_id')->label('Buchungskonto')->searchable()
                ->options(fn (): array => Buchungskonto::query()->with('kategorie')->get()
                    ->sortBy(fn (Buchungskonto $k): string => $k->kontonummer())
                    ->mapWithKeys(fn (Buchungskonto $k): array => [$k->id => $k->bezeichnung()])->all()),
            $mitFreizeit ? SelectFilter::make('freizeit_id')->label('Freizeit')->searchable()
                ->relationship('freizeit', 'titel', fn (Builder $query) => $query->orderByDesc('beginn')) : null,
            SelectFilter::make('buchungsschlagwort_id')->label('Schlagwort')->relationship('buchungsschlagwort', 'titel'),
            TernaryFilter::make('euer')->label('Geht in die EÜR ein')
                ->queries(
                    true: fn (Builder $query) => $query->whereHas('buchungsart', fn (Builder $a) => $a->where('euer', true)),
                    false: fn (Builder $query) => $query->whereHas('buchungsart', fn (Builder $a) => $a->where('euer', false)),
                ),
            TernaryFilter::make('beleg_fehlt')->label('Beleg fehlt'),
            TrashedFilter::make()->label('Gelöschte Buchungen')
                ->placeholder('Ohne gelöschte')->trueLabel('Mit gelöschten')->falseLabel('Nur gelöschte')
                ->default(null),
        ]));
    }

    /**
     * Aktionen je Buchung. $formular liefert die Felder, wo keine Seite oder kein Reiter sie
     * vorgibt (z. B. im Teilnehmerkonto).
     *
     * @param  (Closure(): array<mixed>)|null  $formular
     * @return list<Action>
     */
    public static function zeilenaktionen(?Closure $formular = null): array
    {
        return [
            Sprung::zurPerson(fn (Buchung $record): ?Person => $record->person ?? $record->anmeldung?->person),
            Vorlagenaktionen::belegaufkleber(),
            EditAction::make()->iconButton()->modalWidth(Width::SixExtraLarge)
                ->when($formular !== null, fn (EditAction $aktion): EditAction => $aktion->schema($formular))
                ->using(fn (Buchung $record, array $data, EditAction $action): Buchung => self::sicher($action, fn (): Buchung => tap($record)->update($data))),
            Action::make('stornieren')->label('Stornieren')->icon(Heroicon::OutlinedArrowUturnLeft)->color('warning')->iconButton()
                ->tooltip('Stornieren')
                ->visible(fn (Buchung $record): bool => (bool) auth()->user()?->can('stornieren', $record))
                ->modalHeading('Buchung stornieren')
                ->modalDescription(fn (Buchung $record): string => 'Es entsteht eine Gegenbuchung über '.Buchung::euro(-1 * (float) $record->betrag)
                    .' mit derselben Zuordnung. Die Buchung selbst bleibt unverändert.')
                ->schema([
                    DatePicker::make('datum')->label('Datum der Stornobuchung')->required()->default(fn (): string => today()->toDateString()),
                    TextInput::make('hinweis')->label('Grund (Zusatztext)')->maxLength(255),
                ])
                ->modalSubmitActionLabel('Stornieren')
                ->action(function (Buchung $record, array $data, Action $action): void {
                    self::sicher($action, fn (): Buchung => $record->stornieren($data['hinweis'] ?? null, Carbon::parse($data['datum'])));
                    Notification::make()->success()->title('Buchung storniert')->send();
                }),
            DeleteAction::make()->iconButton()
                ->modalDescription('Die Buchung erhält einen Löschvermerk. Sie bleibt im Protokoll und über den Filter „Gelöschte Buchungen“ sichtbar.')
                ->using(fn (Buchung $record, DeleteAction $action): bool => self::sicher($action, fn (): bool => (bool) $record->delete())),
        ];
    }

    /** Anlegen mit Meldung statt Fehlerseite, wenn das Modell die Buchung abweist. */
    public static function anlegenAktion(?Closure $anlegen = null): CreateAction
    {
        return CreateAction::make()->label('Buchung erfassen')->createAnother(false)->modalWidth(Width::SixExtraLarge)
            ->using(fn (array $data, CreateAction $action, mixed $livewire): Model => self::sicher($action,
                fn (): Model => $anlegen !== null ? $anlegen($data, $livewire) : Buchung::query()->create($data)));
    }

    /**
     * Führt eine Änderung aus; weist das Modell sie ab (z. B. Jahressperre), erscheint die
     * Begründung als Meldung und das Fenster bleibt offen.
     *
     * @template T
     *
     * @param  Closure(): T  $aenderung
     * @return T
     */
    public static function sicher(Action $action, Closure $aenderung): mixed
    {
        try {
            return $aenderung();
        } catch (ValidationException $fehler) {
            Notification::make()->danger()->title('Nicht gespeichert')->body(implode(' ', $fehler->validator->errors()->all()))->persistent()->send();
            $action->halt();
        }
    }

    public static function getPages(): array
    {
        return ['index' => BuchungenVerwalten::route('/')];
    }
}

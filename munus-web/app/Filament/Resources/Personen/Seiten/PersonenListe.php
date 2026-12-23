<?php

namespace App\Filament\Resources\Personen\Seiten;

use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Stammdaten\Bausteine;
use App\Filament\Stammdaten\OhnePfad;
use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Freizeit;
use App\Models\Person;
use Filament\Actions\Action;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Pages\ListRecords;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\EmbeddedTable;
use Filament\Schemas\Components\Flex;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\RenderHook;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Enums\Width;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Enums\FiltersLayout;
use Filament\Tables\Filters\BaseFilter;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Table;
use Filament\View\PanelsRenderHook;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;
use Livewire\Attributes\Session;

/**
 * Personen beginnen mit einer Suchmaske: Die Trefferliste erscheint erst, wenn ein Suchfeld oder
 * ein Filter (Ort, Gemeinde, Verband, Zielgruppe) ausgefüllt ist. So sieht man nur die gesuchten Personen.
 */
class PersonenListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = PersonResource::class;

    /** Felder der Suchmaske; die Auswahlfilter darunter zählen ebenfalls als Suchkriterium. */
    public const FILTER_MIT_WERT = ['gemeinde', 'verband'];

    /** Felder der Zielgruppe, die als Suchkriterium zählen (Stichtag und „als“ haben Vorgaben). */
    public const ZIELGRUPPE_FELDER = ['alter_von', 'alter_bis', 'bundesland', 'regierungsbezirk', 'kreis', 'teilnahme'];

    /** Eingabetaste in einem Suchfeld startet die Suche */
    private const MIT_ENTER_SUCHEN = ['x-on:keydown.enter.prevent' => '$wire.personenSuchen()'];

    /** Felder der Suchmaske über der Liste */
    public const SUCHFELDER = ['vorname', 'nachname', 'geburtsdatum', 'geschlecht'];

    /** Weitere Filter hinter dem Filtersymbol (die Zielgruppe folgt darunter) */
    private const WEITERE_FILTER = ['ort', 'gemeinde', 'verband', 'trashed'];

    /** Eingabe in der Suchmaske */
    public array $suchfelder = [];

    /** Zuletzt gesuchte Werte; gelten für die Trefferliste, bis erneut gesucht wird */
    #[Session(key: 'personen.suche')]
    public array $gesucht = [];

    public function mount(): void
    {
        parent::mount();
        $this->getSchema('suchmaske')->fill(array_intersect_key($this->gesucht, array_flip(self::SUCHFELDER)));
    }

    protected function getHeaderActions(): array
    {
        return [];
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            EmbeddedSchema::make('suchmaske'),
            $this->getTabsContentComponent(),
            RenderHook::make(PanelsRenderHook::RESOURCE_PAGES_LIST_RECORDS_TABLE_BEFORE),
            EmbeddedTable::make(),
            RenderHook::make(PanelsRenderHook::RESOURCE_PAGES_LIST_RECORDS_TABLE_AFTER),
        ]);
    }

    /**
     * Oben nur die Eckdaten der Person wie in Munus 1, daneben Suchen, Person erstellen und
     * Suchfelder leeren. Alles Weitere grenzt die Trefferliste über das Filtersymbol ein.
     */
    public function suchmaske(Schema $schema): Schema
    {
        return $schema->statePath('suchfelder')->components([
            Section::make()->compact()->schema([
                Flex::make([
                    Grid::make(['default' => 1, 'sm' => 2, 'lg' => 4])->schema([
                        TextInput::make('vorname')->label('Vorname')->extraInputAttributes(self::MIT_ENTER_SUCHEN),
                        TextInput::make('nachname')->label('Nachname')->extraInputAttributes(self::MIT_ENTER_SUCHEN),
                        TextInput::make('geburtsdatum')->label('Geburtsdatum')->placeholder('TT.MM.JJJJ')
                            ->hintIcon(Heroicon::OutlinedInformationCircle, 'Auch nur Tag und Monat (TT.MM.) oder nur das Jahr (JJJJ)')
                            ->extraInputAttributes(self::MIT_ENTER_SUCHEN),
                        Bausteine::katalogfeld('geschlecht', 'Geschlecht', Person::KATALOG_GESCHLECHT)->placeholder('Alle'),
                    ]),
                    Actions::make([
                        Action::make('suchen')->label('Suchen')->icon(Heroicon::OutlinedMagnifyingGlass)->action('personenSuchen'),
                        Action::make('personErstellen')->label('Person erstellen')->icon(Heroicon::OutlinedUserPlus)->color('gray')
                            ->visible(fn (): bool => PersonResource::canCreate())
                            ->action(fn (PersonenListe $livewire) => $livewire->redirect(PersonResource::getUrl('create', self::vorbelegung(
                                $livewire->suchfelder, $livewire->tableFilters['ort']['ort'] ?? null)))),
                        Action::make('suchfelderLeeren')->label('Suchfelder leeren')->icon(Heroicon::OutlinedXMark)->color('gray')
                            ->iconButton()->tooltip('Suchfelder leeren')->action('suchfelderLeeren'),
                    ])->key('suchknoepfe')->grow(false)->verticallyAlignEnd(),
                ])->from('lg'),
            ]),
        ]);
    }

    public function personenSuchen(): void
    {
        $this->gesucht = array_filter($this->getSchema('suchmaske')->getState(), fn (mixed $w): bool => filled($w));
        $this->resetPage();
        $this->flushCachedTableRecords();
    }

    public function suchfelderLeeren(): void
    {
        $this->getSchema('suchmaske')->fill();
        $this->personenSuchen();
    }

    public function table(Table $table): Table
    {
        $filter = array_filter($table->getFilters(), fn (BaseFilter $f): bool => $f->getName() !== 'geschlecht');

        return parent::table($table)
            ->filters([...array_values($filter), self::ortfilter(), self::zielgruppenfilter()])
            ->filtersLayout(FiltersLayout::Modal)
            ->filtersFormWidth(Width::FourExtraLarge)
            ->filtersFormColumns(['default' => 1, 'sm' => 2, 'lg' => 3])
            ->filtersFormSchema(fn (array $filters): array => [
                Grid::make(['default' => 1, 'sm' => 2, 'lg' => 3])->columnSpanFull()
                    ->schema(array_values(array_filter(array_map(fn (string $n) => $filters[$n] ?? null, self::WEITERE_FILTER)))),
                ...array_values(array_filter([$filters['zielgruppe'] ?? null])),
            ])
            ->deferFilters()
            ->persistFiltersInSession()
            ->persistSearchInSession()
            // anonymisierte Personen sind leere Hüllen für die Statistik und tauchen in der Suche nicht auf
            ->modifyQueryUsing(fn (Builder $query): Builder => ! $this->suchkriterienGesetzt() ? $query->whereRaw('1 = 0')
                : self::suchen($query->where('anonymisiert', false), $this->gesucht)->when(filled($this->gesucht['geschlecht'] ?? null),
                    fn (Builder $q) => $q->where('geschlecht', $this->gesucht['geschlecht'])))
            ->emptyStateHeading(fn (): string => $this->suchkriterienGesetzt() ? 'Keine Person gefunden' : 'Bitte Suchkriterien eingeben')
            ->emptyStateDescription(fn (): ?string => $this->suchkriterienGesetzt() ? null
                : 'Die Trefferliste erscheint, sobald ein Suchfeld ausgefüllt und „Suchen“ geklickt ist.')
            ->emptyStateIcon('heroicon-o-magnifying-glass');
    }

    /** Ist ein Suchfeld, ein Filter oder die Suche über der Liste ausgefüllt? */
    public function suchkriterienGesetzt(): bool
    {
        if (filled($this->tableSearch ?? null) || $this->gesucht !== []) {
            return true;
        }
        $filter = $this->tableFilters ?? [];
        if (filled($filter['ort']['ort'] ?? null)) {
            return true;
        }
        foreach (self::ZIELGRUPPE_FELDER as $feld) {
            if (filled($filter['zielgruppe'][$feld] ?? null)) {
                return true;
            }
        }
        foreach (self::FILTER_MIT_WERT as $name) {
            if (filled($filter[$name]['value'] ?? null)) {
                return true;
            }
        }

        return false;
    }

    /**
     * Suchfelder als Vorbelegung für „Person erstellen“: ohne Sternchen; das Geburtsdatum nur
     * vollständig, Ort oder PLZ als Vorschlag für die erste Adresse.
     *
     * @param  array<string, mixed>  $felder
     * @return array<string, string>
     */
    public static function vorbelegung(array $felder, ?string $ort = null): array
    {
        $text = fn (mixed $wert): string => trim((string) preg_replace('/\s+/', ' ', str_replace('*', '', (string) $wert)));
        $daten = [
            'vorname' => $text($felder['vorname'] ?? ''),
            'nachname' => $text($felder['nachname'] ?? ''),
            'geschlecht' => (string) ($felder['geschlecht'] ?? ''),
            'ort' => $text($ort ?? ''),
        ];
        $datum = trim((string) ($felder['geburtsdatum'] ?? ''));
        if (preg_match('/^\d{1,2}\.\d{1,2}\.\d{4}$/', $datum)) {
            try {
                $daten['geburtsdatum'] = Carbon::createFromFormat('!d.m.Y', $datum)->toDateString();
            } catch (\Throwable) {
            }
        }

        return array_filter($daten, fn (string $w): bool => $w !== '');
    }

    public static function ortfilter(): Filter
    {
        return Filter::make('ort')
            ->schema([TextInput::make('ort')->label('Ort oder PLZ')])
            ->query(fn (Builder $query, array $data): Builder => self::suchen($query, ['ort' => $data['ort'] ?? null]))
            ->indicateUsing(fn (array $data): array => filled($data['ort'] ?? null) ? ['Ort: '.$data['ort']] : []);
    }

    /** @param  array<string, mixed>  $data */
    public static function suchen(Builder $query, array $data): Builder
    {
        $muster = fn (string $wert): string => str_replace(['%', '_', '*'], ['\%', '\_', '%'], trim($wert)).'%';

        if (filled($data['vorname'] ?? null)) {
            $m = $muster($data['vorname']);
            $query->where(fn (Builder $q) => $q->where('vorname', 'like', $m)->orWhere('rufname', 'like', $m));
        }
        if (filled($data['nachname'] ?? null)) {
            $m = $muster($data['nachname']);
            $query->where(fn (Builder $q) => $q->where('nachname', 'like', $m)->orWhere('geburtsname', 'like', $m));
        }
        if (filled($data['geburtsdatum'] ?? null)) {
            $wert = trim($data['geburtsdatum']);
            if (preg_match('/^\d{4}$/', $wert)) {
                $query->whereYear('geburtsdatum', (int) $wert);
            } elseif (preg_match('/^(\d{1,2})\.(\d{1,2})\.?$/', $wert, $t)) {
                $query->whereMonth('geburtsdatum', (int) $t[2])->whereDay('geburtsdatum', (int) $t[1]);
            } else {
                try {
                    $query->whereDate('geburtsdatum', Carbon::createFromFormat('!d.m.Y', $wert)->toDateString());
                } catch (\Throwable) {
                    $query->whereRaw('1 = 0');
                }
            }
        }
        if (filled($data['ort'] ?? null)) {
            $m = $muster($data['ort']);
            $query->whereHas('adressen', fn (Builder $q) => $q->where(Adresse::zuordnungstabelle().'.inaktuell', false)
                ->where(fn (Builder $o) => $o->where('ort', 'like', $m)->orWhere('plz', 'like', $m)));
        }

        return $query;
    }

    /**
     * Zielgruppe wie in Munus 1 (Personensuche und Werbung): Alter an einem Stichtag, Region der
     * aktuellen Anschrift und frühere Teilnahme als Teilnehmer oder Mitarbeiter (in einem Zeitraum
     * oder an einer bestimmten Freizeit) oder gerade keine. Die Treffer gehen an Serienmail und
     * Etikettendruck.
     */
    public static function zielgruppenfilter(): Filter
    {
        $region = fn (string $spalte): array => Adresse::query()->whereNotNull($spalte)->where($spalte, '!=', '')
            ->distinct()->orderBy($spalte)->pluck($spalte, $spalte)->all();

        return Filter::make('zielgruppe')
            ->schema([
                Section::make('Zielgruppe')->description('Alter, Region und frühere Teilnahme, z. B. für Werbung per Serienmail oder Etiketten')
                    ->compact()->columns(['default' => 1, 'sm' => 2, 'lg' => 3])
                    ->schema([
                        TextInput::make('alter_von')->label('Alter von')->integer()->minValue(0)->maxValue(120),
                        TextInput::make('alter_bis')->label('Alter bis')->integer()->minValue(0)->maxValue(120),
                        DatePicker::make('stichtag')->label('Alter am')->native(false)->displayFormat('d.m.Y')
                            ->placeholder('heute'),
                        Select::make('bundesland')->label('Bundesland')->placeholder('Alle')->options(fn (): array => $region('bundesland')),
                        Select::make('regierungsbezirk')->label('Bezirk')->placeholder('Alle')->options(fn (): array => $region('regierungsbezirk')),
                        Select::make('kreis')->label('Kreis')->placeholder('Alle')->searchable()->options(fn (): array => $region('kreis')),
                        Select::make('teilnahme')->label('Frühere Teilnahme')->placeholder('Egal')
                            ->options(['ja' => 'War dabei', 'nein' => 'War nicht dabei']),
                        Select::make('teilnahme_als')->label('als')->selectablePlaceholder(false)->default('alle')
                            ->options(['alle' => 'Teilnehmer oder Mitarbeiter', 'teilnehmer' => 'Teilnehmer', 'mitarbeiter' => 'Mitarbeiter']),
                        Select::make('teilnahme_freizeit')->label('an der Freizeit')->placeholder('Alle')->searchable()
                            ->options(fn (): array => Freizeit::query()->orderByDesc('beginn')->get()
                                ->mapWithKeys(fn (Freizeit $f): array => [$f->id => $f->titel.($f->beginn ? ' ('.$f->beginn->format('d.m.Y').')' : '')])->all()),
                        DatePicker::make('teilnahme_von')->label('Beginn ab')->native(false)->displayFormat('d.m.Y'),
                        DatePicker::make('teilnahme_bis')->label('Beginn bis')->native(false)->displayFormat('d.m.Y'),
                    ]),
            ])
            ->columnSpanFull()
            ->query(fn (Builder $query, array $data): Builder => self::zielgruppe($query, $data))
            ->indicateUsing(function (array $data): array {
                $hinweise = [];
                if (filled($data['alter_von'] ?? null) || filled($data['alter_bis'] ?? null)) {
                    $hinweise[] = 'Alter: '.($data['alter_von'] ?? '…').'–'.($data['alter_bis'] ?? '…');
                }
                foreach (['bundesland' => 'Bundesland', 'regierungsbezirk' => 'Bezirk', 'kreis' => 'Kreis'] as $feld => $name) {
                    if (filled($data[$feld] ?? null)) {
                        $hinweise[] = $name.': '.$data[$feld];
                    }
                }
                if (filled($data['teilnahme'] ?? null)) {
                    $hinweise[] = $data['teilnahme'] === 'ja' ? 'War dabei' : 'War nicht dabei';
                }

                return $hinweise;
            });
    }

    /** @param  array<string, mixed>  $data */
    public static function zielgruppe(Builder $query, array $data): Builder
    {
        $stichtag = filled($data['stichtag'] ?? null) ? Carbon::parse($data['stichtag'])->startOfDay() : Carbon::today();
        if (filled($data['alter_von'] ?? null)) {
            // mindestens „von“ Jahre alt: geboren spätestens am Stichtag vor „von“ Jahren
            $query->whereDate('geburtsdatum', '<=', $stichtag->copy()->subYears((int) $data['alter_von'])->toDateString());
        }
        if (filled($data['alter_bis'] ?? null)) {
            // höchstens „bis“ Jahre alt: geboren nach dem Stichtag vor „bis + 1“ Jahren
            $query->whereDate('geburtsdatum', '>', $stichtag->copy()->subYears((int) $data['alter_bis'] + 1)->toDateString());
        }
        foreach (['bundesland', 'regierungsbezirk', 'kreis'] as $spalte) {
            if (filled($data[$spalte] ?? null)) {
                $query->whereHas('adressen', fn (Builder $q) => $q->where(Adresse::zuordnungstabelle().'.inaktuell', false)
                    ->where($spalte, $data[$spalte]));
            }
        }
        if (in_array($data['teilnahme'] ?? null, ['ja', 'nein'], true)) {
            $bedingung = function (Builder $q) use ($data): void {
                $q->angemeldet();
                match ($data['teilnahme_als'] ?? 'alle') {
                    'teilnehmer' => $q->where('status', Anmeldung::STATUS_TEILNEHMER),
                    'mitarbeiter' => $q->where('status', Anmeldung::STATUS_MITARBEITER),
                    default => $q->whereIn('status', [Anmeldung::STATUS_TEILNEHMER, Anmeldung::STATUS_MITARBEITER]),
                };
                if (filled($data['teilnahme_freizeit'] ?? null)) {
                    $q->where('freizeit_id', (int) $data['teilnahme_freizeit']);
                }
                if (filled($data['teilnahme_von'] ?? null) || filled($data['teilnahme_bis'] ?? null)) {
                    $q->whereHas('freizeit', function (Builder $f) use ($data): void {
                        if (filled($data['teilnahme_von'] ?? null)) {
                            $f->whereDate('beginn', '>=', Carbon::parse($data['teilnahme_von'])->toDateString());
                        }
                        if (filled($data['teilnahme_bis'] ?? null)) {
                            $f->whereDate('beginn', '<=', Carbon::parse($data['teilnahme_bis'])->toDateString());
                        }
                    });
                }
            };
            $data['teilnahme'] === 'ja' ? $query->whereHas('anmeldungen', $bedingung) : $query->whereDoesntHave('anmeldungen', $bedingung);
        }

        return $query;
    }
}

<?php

namespace App\Filament\Resources\Personen\Seiten;

use App\Filament\Resources\Personen\PersonResource;
use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Freizeit;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Pages\ListRecords;
use Filament\Schemas\Components\Section;
use Filament\Tables\Enums\FiltersLayout;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;

/**
 * Personen beginnen mit einer Suchmaske: Die Trefferliste erscheint erst, wenn ein Suchfeld oder
 * ein Filter (Geschlecht, Gemeinde, Verband, Zielgruppe) ausgefüllt ist. So sieht man nur die gesuchten Personen.
 */
class PersonenListe extends ListRecords
{
    protected static string $resource = PersonResource::class;

    /** Felder der Suchmaske; die Auswahlfilter darunter zählen ebenfalls als Suchkriterium. */
    public const FILTER_MIT_WERT = ['geschlecht', 'gemeinde', 'verband'];

    /** Felder der Zielgruppe, die als Suchkriterium zählen (Stichtag und „als“ haben Vorgaben). */
    public const ZIELGRUPPE_FELDER = ['alter_von', 'alter_bis', 'bundesland', 'regierungsbezirk', 'kreis', 'teilnahme'];

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }

    public function table(Table $table): Table
    {
        return parent::table($table)
            ->filters([self::suchfilter(), ...$table->getFilters(), self::zielgruppenfilter()])
            ->filtersLayout(FiltersLayout::AboveContent)
            ->filtersFormColumns(['default' => 1, 'sm' => 2, 'lg' => 5])
            ->filtersFormSchema(null)
            ->deferFilters()
            ->filtersApplyAction(fn (Action $action): Action => $action->label('Suchen'))
            ->filtersResetAction(fn (Action $action): Action => $action->label('Suchfelder leeren'))
            ->persistFiltersInSession()
            ->persistSearchInSession()
            ->modifyQueryUsing(fn (Builder $query): Builder => $this->suchkriterienGesetzt() ? $query : $query->whereRaw('1 = 0'))
            ->emptyStateHeading(fn (): string => $this->suchkriterienGesetzt() ? 'Keine Person gefunden' : 'Bitte Suchkriterien eingeben')
            ->emptyStateDescription(fn (): ?string => $this->suchkriterienGesetzt() ? null
                : 'Die Trefferliste erscheint, sobald ein Suchfeld ausgefüllt und „Suchen“ geklickt ist.')
            ->emptyStateIcon('heroicon-o-magnifying-glass');
    }

    /** Ist mindestens ein Suchfeld, ein Auswahlfilter oder die Suche über der Liste ausgefüllt? */
    public function suchkriterienGesetzt(): bool
    {
        if (filled($this->tableSearch ?? null)) {
            return true;
        }
        $filter = $this->tableFilters ?? [];
        foreach ($filter['suche'] ?? [] as $wert) {
            if (filled($wert)) {
                return true;
            }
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

    public static function suchfilter(): Filter
    {
        return Filter::make('suche')
            ->schema([
                TextInput::make('id')->label('ID')->integer(),
                TextInput::make('vorname')->label('Vorname'),
                TextInput::make('nachname')->label('Nachname'),
                TextInput::make('geburtsdatum')->label('Geburtsdatum')->placeholder('TT.MM.JJJJ, TT.MM. oder JJJJ'),
                TextInput::make('ort')->label('Ort oder PLZ'),
            ])
            ->columns(['default' => 1, 'sm' => 2, 'lg' => 5])
            ->columnSpanFull()
            ->query(fn (Builder $query, array $data): Builder => self::suchen($query, $data))
            ->indicateUsing(function (array $data): array {
                $namen = ['id' => 'ID', 'vorname' => 'Vorname', 'nachname' => 'Nachname', 'geburtsdatum' => 'Geburtsdatum', 'ort' => 'Ort'];

                return collect($namen)->filter(fn (string $n, string $feld): bool => filled($data[$feld] ?? null))
                    ->map(fn (string $n, string $feld): string => $n.': '.$data[$feld])->values()->all();
            });
    }

    /** @param  array<string, mixed>  $data */
    public static function suchen(Builder $query, array $data): Builder
    {
        $muster = fn (string $wert): string => str_replace(['%', '_', '*'], ['\%', '\_', '%'], trim($wert)).'%';

        if (filled($data['id'] ?? null)) {
            $query->whereKey((int) $data['id']);
        }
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
                    ->collapsible()->collapsed()
                    ->columns(['default' => 1, 'sm' => 2, 'lg' => 6])
                    ->schema([
                        TextInput::make('alter_von')->label('Alter von')->integer()->minValue(0)->maxValue(120),
                        TextInput::make('alter_bis')->label('Alter bis')->integer()->minValue(0)->maxValue(120),
                        DatePicker::make('stichtag')->label('Alter am')->native(false)->displayFormat('d.m.Y')
                            ->placeholder('heute'),
                        Select::make('bundesland')->label('Bundesland')->options(fn (): array => $region('bundesland')),
                        Select::make('regierungsbezirk')->label('Bezirk')->options(fn (): array => $region('regierungsbezirk')),
                        Select::make('kreis')->label('Kreis')->searchable()->options(fn (): array => $region('kreis')),
                        Select::make('teilnahme')->label('Frühere Teilnahme')
                            ->options(['ja' => 'War dabei', 'nein' => 'War nicht dabei']),
                        Select::make('teilnahme_als')->label('als')->selectablePlaceholder(false)->default('alle')
                            ->options(['alle' => 'Teilnehmer oder Mitarbeiter', 'teilnehmer' => 'Teilnehmer', 'mitarbeiter' => 'Mitarbeiter']),
                        Select::make('teilnahme_freizeit')->label('an der Freizeit')->searchable()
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

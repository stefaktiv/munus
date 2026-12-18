<?php

namespace App\Filament\Resources\Personen\Seiten;

use App\Filament\Resources\Personen\PersonResource;
use App\Models\Adresse;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Pages\ListRecords;
use Filament\Tables\Enums\FiltersLayout;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;

/**
 * Personen beginnen mit einer Suchmaske: Die Trefferliste erscheint erst, wenn ein Suchfeld oder
 * ein Filter (Geschlecht, Gemeinde, Verband) ausgefüllt ist. So sieht man nur die gesuchten Personen.
 */
class PersonenListe extends ListRecords
{
    protected static string $resource = PersonResource::class;

    /** Felder der Suchmaske; die Auswahlfilter darunter zählen ebenfalls als Suchkriterium. */
    public const FILTER_MIT_WERT = ['geschlecht', 'gemeinde', 'verband'];

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }

    public function table(Table $table): Table
    {
        return parent::table($table)
            ->filters([self::suchfilter(), ...$table->getFilters()])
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
}

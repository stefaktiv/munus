<?php

namespace App\Filament\Resources\Fuehrungszeugnisse\Widgets;

use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Stammdaten\Sprung;
use App\Filament\Versand\Fuehrungszeugnisaktion;
use App\Models\Anmeldung;
use App\Models\Fuehrungszeugnis;
use App\Versand\Fuehrungszeugnisanforderung;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Filament\Widgets\TableWidget;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;

/**
 * Mitarbeiter kommender Freizeiten, deren Führungszeugnis fehlt, abläuft oder eine Verurteilung
 * enthält, sofern die Freizeit ein Führungszeugnis verlangt und sie nicht befreit sind.
 */
class FehlendeFuehrungszeugnisse extends TableWidget
{
    protected static bool $isLazy = false;

    protected int|string|array $columnSpan = 'full';

    protected static ?string $heading = 'Offene Führungszeugnisse für kommende Freizeiten';

    public static function canView(): bool
    {
        return (bool) auth()->user()?->can('viewAny', Fuehrungszeugnis::class);
    }

    /** @return list<int> */
    public static function offeneAnmeldungen(): array
    {
        return Anmeldung::query()->mitarbeiter()->gueltig()->where('fuehrungszeugnis_befreit', false)
            ->whereHas('freizeit', fn (Builder $q) => $q->where('fuehrungszeugnis_erforderlich', true)
                ->where(fn (Builder $w) => $w->whereNull('ende')->orWhere('ende', '>=', today())))
            ->with(['freizeit', 'person.fuehrungszeugnisse'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->fuehrungszeugnisStand() !== 'gueltig')
            ->pluck('id')->all();
    }

    public function table(Table $table): Table
    {
        return $table
            ->query(fn (): Builder => Anmeldung::query()->whereKey(self::offeneAnmeldungen())->with(['person', 'freizeit']))
            ->columns([
                TextColumn::make('person_id')->label('Mitarbeiter')->formatStateUsing(fn (Anmeldung $record): string => $record->person?->auswahltext() ?? '?'),
                TextColumn::make('freizeit_id')->label('Freizeit')->formatStateUsing(fn (Anmeldung $record): string => $record->freizeit?->protokollhinweis() ?? '?')
                    ->url(fn (Anmeldung $record): ?string => $record->freizeit ? FreizeitResource::getUrl('edit', ['record' => $record->freizeit]) : null),
                TextColumn::make('stand')->label('Führungszeugnis')->badge()
                    ->state(fn (Anmeldung $record): string => Fuehrungszeugnis::STAENDE[$record->fuehrungszeugnisStand() ?? 'fehlt'][0])
                    ->color(fn (Anmeldung $record): string => Fuehrungszeugnis::STAENDE[$record->fuehrungszeugnisStand() ?? 'fehlt'][1]),
                TextColumn::make('angefordert')->label('Zuletzt angefordert')->placeholder('–')
                    ->state(fn (Anmeldung $record): ?string => Fuehrungszeugnisanforderung::zuletztText($record->person_id)),
            ])
            ->recordActions([
                Sprung::zurPerson(),
                Fuehrungszeugnisaktion::einzeln(fn (Anmeldung $record) => $record->person)->iconButton()->tooltip('Per Mail anfordern'),
                Fuehrungszeugnisaktion::pdf(fn (Anmeldung $record) => $record->person)->iconButton()->tooltip('Anschreiben als PDF'),
            ])
            ->toolbarActions([Fuehrungszeugnisaktion::sammel(fn (Collection $records): Collection => $records->map(fn (Anmeldung $a) => $a->person))])
            ->emptyStateHeading('Alle Führungszeugnisse liegen vor')
            ->emptyStateDescription(null)
            ->paginated([10, 25, 50]);
    }
}

<?php

namespace App\Filament\Widgets;

use App\Filament\Resources\Personen\PersonResource;
use App\Models\Person;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Filament\Widgets\TableWidget;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;

/**
 * Geburtstage der nächsten Tage auf der Übersicht, wie der Geburtstagskalender in Munus 1:
 * nur Personen mit „Geburtstag im Kalender“, ohne anonymisierte und gelöschte.
 */
class Geburtstage extends TableWidget
{
    public const TAGE = 14;

    /** Wenige, schnelle Abfragen: gleich mit der Seite laden. */
    protected static bool $isLazy = false;

    protected static ?int $sort = 2;

    protected int|string|array $columnSpan = 'full';

    /**
     * Monat und Tag der kommenden Tage, beginnend mit heute (z. B. „12-09“). Am 28.02. eines
     * Jahres ohne 29.02. zählen die am 29.02. Geborenen mit.
     *
     * @return list<string>
     */
    public static function tage(?Carbon $ab = null): array
    {
        $tage = [];
        foreach (range(0, self::TAGE - 1) as $i) {
            $tag = ($ab ?? today())->copy()->addDays($i);
            $tage[] = $tag->format('m-d');
            if ($tag->format('m-d') === '02-28' && ! $tag->isLeapYear()) {
                $tage[] = '02-29';
            }
        }

        return $tage;
    }

    public static function abfrage(?Carbon $ab = null): Builder
    {
        $tage = self::tage($ab);
        $platzhalter = implode(', ', array_fill(0, count($tage), '?'));

        return Person::query()->nichtAnonymisiert()->where('geburtstag_im_kalender', true)->whereNotNull('geburtsdatum')
            ->whereRaw("DATE_FORMAT(geburtsdatum, '%m-%d') IN ({$platzhalter})", $tage)
            ->orderByRaw("FIELD(DATE_FORMAT(geburtsdatum, '%m-%d'), {$platzhalter})", $tage)
            ->orderBy('nachname')->orderBy('vorname');
    }

    /** Nächster Geburtstag ab heute (am 29.02. Geborene in Jahren ohne 29.02. am 28.02.). */
    public static function naechsterGeburtstag(Person $person): Carbon
    {
        $heute = today();
        $tag = self::geburtstagImJahr($person, $heute->year);

        return $tag->lt($heute) ? self::geburtstagImJahr($person, $heute->year + 1) : $tag;
    }

    private static function geburtstagImJahr(Person $person, int $jahr): Carbon
    {
        $datum = $person->geburtsdatum;
        $schaltjahr = Carbon::create($jahr)->isLeapYear();

        return Carbon::create($jahr, $datum->month, $datum->format('m-d') === '02-29' && ! $schaltjahr ? 28 : $datum->day);
    }

    public function table(Table $table): Table
    {
        return $table
            ->heading('Geburtstage in den nächsten '.self::TAGE.' Tagen')
            ->query(fn (): Builder => self::abfrage())
            ->columns([
                TextColumn::make('name')->label('Name')
                    ->state(fn (Person $record): string => $record->name())
                    ->url(fn (Person $record): string => PersonResource::getUrl('view', ['record' => $record])),
                TextColumn::make('geburtstag')->label('Geburtstag')
                    ->state(function (Person $record): string {
                        $tag = self::naechsterGeburtstag($record);

                        return $tag->isToday() ? 'heute' : $tag->translatedFormat('D, d.m.');
                    }),
                TextColumn::make('alter')->label('wird')
                    ->state(fn (Person $record): string => (self::naechsterGeburtstag($record)->year - $record->geburtsdatum->year).' Jahre'),
            ])
            ->emptyStateHeading('Keine Geburtstage in den nächsten '.self::TAGE.' Tagen')
            ->emptyStateDescription(null)
            ->paginated(false);
    }
}

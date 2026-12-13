<?php

namespace App\Datenschutz;

use App\Models\Einstellung;
use App\Models\Person;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;

/**
 * Personen, die ausgesondert werden können (Munus 1: Prod_Aufruf_Datenschutz): seit dem 31.12.
 * vor der eingestellten Zahl von Jahren nicht geändert, ohne aktuelle Zuordnung zu einer Gemeinde,
 * einem Verband, Jugendring oder einer Organisation und ohne spätere Anmeldungen, Buchungen oder
 * Qualifikationen.
 */
final class Aussonderung
{
    public const EINSTELLUNG_JAHRE = 'datenschutz.aussonderung_jahre';

    public static function jahre(): int
    {
        return max(1, (int) (Einstellung::wert(self::EINSTELLUNG_JAHRE) ?? 10));
    }

    /** 31.12. vor der eingestellten Zahl von Jahren, z. B. 31.12.2016 im Jahr 2026 */
    public static function stichtag(): Carbon
    {
        return Carbon::create(today()->year - self::jahre(), 12, 31)->endOfDay();
    }

    /** @return Builder<Person> */
    public static function abfrage(): Builder
    {
        $stichtag = self::stichtag();

        return Person::query()
            ->where('anonymisiert', false)
            ->where('geaendert_am', '<=', $stichtag)
            ->whereDoesntHave('personGemeinde', fn ($q) => $q->where('inaktuell', false))
            ->whereDoesntHave('personVerband', fn ($q) => $q->where('inaktuell', false))
            ->whereDoesntHave('personJugendring', fn ($q) => $q->where('inaktuell', false))
            ->whereDoesntHave('personOrganisation', fn ($q) => $q->where('inaktuell', false))
            ->whereDoesntHave('anmeldungen', fn ($q) => $q->where(fn ($z) => $z->where('anmeldungen.angelegt_am', '>', $stichtag)
                ->orWhereHas('freizeit', fn ($f) => $f->withTrashed()->where(fn ($e) => $e->whereNull('ende')->orWhere('ende', '>', $stichtag)))))
            ->whereDoesntHave('buchungen', fn ($q) => $q->withTrashed()->where('datum', '>', $stichtag))
            ->whereDoesntHave('qualifikationen', fn ($q) => $q->where(fn ($z) => $z->where('qualifikationen.geaendert_am', '>', $stichtag)
                ->orWhere('gueltig_bis', '>', $stichtag)));
    }
}

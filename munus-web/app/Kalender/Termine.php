<?php

namespace App\Kalender;

use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Kalender\KalendereintragResource;
use App\Filament\Resources\Personen\PersonResource;
use App\Models\Freizeit;
use App\Models\KalenderAusnahme;
use App\Models\Kalendereintrag;
use App\Models\Katalogwert;
use App\Models\Person;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Termine im Zeitraum (Munus 1: Prod_Suche_Kalendereinträge): Einzeltermine, die Termine der
 * Serien, die Geburtstage der Personen mit „Geburtstag im Kalender“ und, nur zum Ansehen, die
 * Freizeiten. Fehlt eine Grenze des Zeitraums, gilt ein Jahr ab der anderen; fehlen beide, ein
 * Jahr ab heute.
 */
final class Termine
{
    /** Längster Zeitraum in Jahren */
    public const HOECHSTENS_JAHRE = 5;

    /**
     * @param  array{von?: ?string, bis?: ?string, suche?: ?string, typ?: int|string|null, person_id?: int|string|null, geburtstage?: bool, freizeiten?: bool}  $filter
     * @return array{0: CarbonImmutable, 1: CarbonImmutable}
     */
    public static function zeitraum(array $filter): array
    {
        $von = filled($filter['von'] ?? null) ? CarbonImmutable::parse($filter['von'])->startOfDay() : null;
        $bis = filled($filter['bis'] ?? null) ? CarbonImmutable::parse($filter['bis'])->startOfDay() : null;
        $von ??= $bis?->subYear() ?? CarbonImmutable::today();
        $bis ??= $von->addYear();
        if ($bis->lessThan($von)) {
            throw ValidationException::withMessages(['bis' => 'Das Ende des Zeitraums liegt vor dem Beginn.']);
        }
        if ($von->addYears(self::HOECHSTENS_JAHRE)->lessThan($bis)) {
            throw ValidationException::withMessages(['bis' => 'Der Zeitraum darf höchstens '.self::HOECHSTENS_JAHRE.' Jahre umfassen.']);
        }

        return [$von, $bis];
    }

    /**
     * Termine, nach Beginn sortiert.
     *
     * @param  array{von?: ?string, bis?: ?string, suche?: ?string, typ?: int|string|null, person_id?: int|string|null, geburtstage?: bool, freizeiten?: bool}  $filter
     * @return list<array{key: string, art: string, kalendereintrag_id: ?int, beginn: CarbonImmutable, ende: CarbonImmutable, zeit: string, titel: string, typ: ?string, ort: ?string, personen: string, serie: ?string, unscharf: bool, url: ?string}>
     */
    public static function liste(array $filter): array
    {
        [$von, $bis] = self::zeitraum($filter);
        $suche = trim((string) ($filter['suche'] ?? ''));
        $muster = $suche === '' ? null : '%'.str_replace(['%', '_', '*'], ['\%', '\_', '%'], $suche).'%';
        $typ = filled($filter['typ'] ?? null) ? (int) $filter['typ'] : null;
        $person = filled($filter['person_id'] ?? null) ? (int) $filter['person_id'] : null;

        $liste = [
            ...self::eintraege($von, $bis, $muster, $typ, $person),
            ...(($filter['geburtstage'] ?? true) && $typ === null ? self::geburtstage($von, $bis, $muster, $person) : []),
            ...(($filter['freizeiten'] ?? false) && $typ === null ? self::freizeiten($von, $bis, $muster, $person) : []),
        ];
        usort($liste, fn (array $a, array $b): int => [$a['beginn'], $a['zeit'] === '' || $a['zeit'] === 'ganztägig' ? '' : $a['zeit'], $a['titel']]
            <=> [$b['beginn'], $b['zeit'] === '' || $b['zeit'] === 'ganztägig' ? '' : $b['zeit'], $b['titel']]);

        return $liste;
    }

    /** @return list<array<string, mixed>> */
    private static function eintraege(CarbonImmutable $von, CarbonImmutable $bis, ?string $muster, ?int $typ, ?int $person): array
    {
        $eintraege = Kalendereintrag::query()->with(['personen', 'ausnahmen'])
            ->where('beginn_datum', '<=', $bis->toDateString())
            ->where(fn (Builder $q) => $q->where(fn (Builder $e) => $e->where('serie', false)->where('ende_datum', '>=', $von->toDateString()))
                ->orWhere(fn (Builder $s) => $s->where('serie', true)->where(fn (Builder $e) => $e->whereNull('serie_ende')->orWhere('serie_ende', '>=', $von->subYear()->toDateString()))))
            ->when($muster !== null, fn (Builder $q) => $q->where(fn (Builder $s) => $s->where('titel', 'like', $muster)
                ->orWhere('ort', 'like', $muster)->orWhere('beschreibung', 'like', $muster)))
            ->when($typ !== null, fn (Builder $q) => $q->where('typ', $typ))
            ->when($person !== null, fn (Builder $q) => $q->whereHas('personen', fn (Builder $p) => $p->whereKey($person)))
            ->get();

        $liste = [];
        foreach ($eintraege as $e) {
            /** @var Kalendereintrag $e */
            $personen = $e->personen->sortBy(['nachname', 'vorname'])->map(fn (Person $p): string => $p->name())->implode(', ');
            foreach ($e->termine($von, $bis) as $t) {
                $liste[] = [
                    'key' => 'e'.$e->id.'-'.$t['beginn']->format('Ymd'), 'art' => $e->serie ? 'serie' : 'termin', 'kalendereintrag_id' => $e->id,
                    'beginn' => $t['beginn'], 'ende' => $t['ende'], 'zeit' => $e->zeittext(), 'titel' => $e->titel,
                    'typ' => Katalogwert::klartext(Kalendereintrag::KATALOG_TYP, $e->typ), 'ort' => $e->ort, 'personen' => $personen,
                    'serie' => $e->serieText(), 'unscharf' => $e->unscharf, 'url' => KalendereintragResource::getUrl('view', ['record' => $e]),
                ];
            }
        }

        return $liste;
    }

    /** @return list<array<string, mixed>> */
    private static function geburtstage(CarbonImmutable $von, CarbonImmutable $bis, ?string $muster, ?int $person): array
    {
        $personen = Person::query()->where('geburtstag_im_kalender', true)->where('anonymisiert', false)->whereNotNull('geburtsdatum')
            ->when($muster !== null && stripos('Geburtstag', trim($muster, '%')) === false,
                fn (Builder $q) => $q->where(fn (Builder $s) => $s->where('vorname', 'like', $muster)->orWhere('nachname', 'like', $muster)))
            ->when($person !== null, fn (Builder $q) => $q->whereKey($person))
            ->get();

        $liste = [];
        foreach ($personen as $p) {
            /** @var Person $p */
            $geburt = CarbonImmutable::parse($p->geburtsdatum);
            for ($jahr = $von->year; $jahr <= $bis->year; $jahr++) {
                $tag = CarbonImmutable::create($jahr, $geburt->month, min($geburt->day, CarbonImmutable::create($jahr, $geburt->month)->daysInMonth));
                if ($tag->lessThan($von) || $tag->greaterThan($bis) || $tag->lessThanOrEqualTo($geburt)) {
                    continue;
                }
                $liste[] = [
                    'key' => 'g'.$p->id.'-'.$jahr, 'art' => 'geburtstag', 'kalendereintrag_id' => null, 'beginn' => $tag, 'ende' => $tag,
                    'zeit' => 'ganztägig', 'titel' => 'Geburtstag '.trim($p->vorname.' '.$p->nachname).' ('.($jahr - $geburt->year).')',
                    'typ' => 'Geburtstag', 'ort' => null, 'personen' => $p->name(), 'serie' => 'jährlich am '.$geburt->format('d.m.'),
                    'unscharf' => false, 'url' => PersonResource::getUrl('view', ['record' => $p]),
                ];
            }
        }

        return $liste;
    }

    /** @return list<array<string, mixed>> */
    private static function freizeiten(CarbonImmutable $von, CarbonImmutable $bis, ?string $muster, ?int $person): array
    {
        $freizeiten = Freizeit::query()->whereNotNull('beginn')
            ->where('beginn', '<=', $bis->toDateString())
            ->where(fn (Builder $q) => $q->where('ende', '>=', $von->toDateString())->orWhere(fn (Builder $o) => $o->whereNull('ende')->where('beginn', '>=', $von->toDateString())))
            ->when($muster !== null, fn (Builder $q) => $q->where(fn (Builder $s) => $s->where('titel', 'like', $muster)->orWhere('titel_zusatz', 'like', $muster)))
            ->when($person !== null, fn (Builder $q) => $q->whereIn('id', DB::table('anmeldungen')->where('person_id', $person)
                ->where('stornierung', false)->where('absage', false)->select('freizeit_id')))
            ->get();

        return $freizeiten->map(fn (Freizeit $f): array => [
            'key' => 'f'.$f->id, 'art' => 'freizeit', 'kalendereintrag_id' => null,
            'beginn' => CarbonImmutable::parse($f->beginn)->startOfDay(), 'ende' => CarbonImmutable::parse($f->ende ?? $f->beginn)->startOfDay(),
            'zeit' => '', 'titel' => $f->bezeichnung(), 'typ' => 'Freizeit', 'ort' => null, 'personen' => '', 'serie' => null,
            'unscharf' => false, 'url' => FreizeitResource::getUrl('view', ['record' => $f]),
        ])->values()->all();
    }

    /**
     * Löst einen Termin aus einer Serie heraus: Er wird ein Einzeltermin mit denselben Angaben und
     * Personen, in der Serie bleibt eine Ausnahme. Liefert den neuen Einzeltermin.
     */
    public static function herausloesen(Kalendereintrag $serie, CarbonImmutable $tag): Kalendereintrag
    {
        self::pruefeTermin($serie, $tag);

        return DB::transaction(function () use ($serie, $tag): Kalendereintrag {
            $einzeln = $serie->replicate(['uid', ...Kalendereintrag::SERIENFELDER]);
            $einzeln->forceFill(['serie' => false, 'beginn_datum' => $tag->toDateString(),
                'ende_datum' => $tag->addDays(Serie::dauer($serie))->toDateString()]);
            $einzeln->save();
            $einzeln->personen()->attach($serie->personen()->pluck('personen.id')->all());
            KalenderAusnahme::query()->create(['kalendereintrag_id' => $serie->id, 'datum' => $tag->toDateString(), 'ersatz_id' => $einzeln->id]);

            return $einzeln;
        });
    }

    /** Sagt einen einzelnen Termin einer Serie ab (Ausnahme ohne Ersatz). */
    public static function absagen(Kalendereintrag $serie, CarbonImmutable $tag): void
    {
        self::pruefeTermin($serie, $tag);
        KalenderAusnahme::query()->create(['kalendereintrag_id' => $serie->id, 'datum' => $tag->toDateString()]);
    }

    private static function pruefeTermin(Kalendereintrag $serie, CarbonImmutable $tag): void
    {
        $beginnt = array_filter($serie->termine($tag, $tag), fn (array $t): bool => $t['beginn']->isSameDay($tag));
        if (! $serie->serie || $beginnt === []) {
            throw ValidationException::withMessages(['termin' => 'Am '.$tag->format('d.m.Y').' gibt es keinen Termin dieser Serie.']);
        }
    }
}

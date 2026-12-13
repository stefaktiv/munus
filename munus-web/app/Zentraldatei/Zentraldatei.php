<?php

namespace App\Zentraldatei;

use App\Models\Fuehrungszeugnis;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Qualifikation;
use App\Versand\Fuehrungszeugnisanforderung;
use Illuminate\Database\Connection;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Zentraldatei (Munus 1: Datenbank „Zentraldateien“): Führungszeugnisse ohne eingetragene
 * Verurteilung und Qualifikationen aller Verbände, damit ein Verband sie übernehmen kann, wenn
 * eine Person schon bei einem anderen Verband mitarbeitet.
 *
 * Datenschutz: Personen stehen dort nur als Prüfsummen (HMAC-SHA-256 mit einem gemeinsamen
 * Schlüssel) aus Nachname, Vorname und Geburtsdatum. Wer eine Person nicht kennt, findet sie
 * nicht. Gemeldet werden nur Datum und Art, nie Hinweistexte oder wer Einsicht genommen hat.
 */
class Zentraldatei
{
    public const VERBINDUNG = 'zentraldatei';

    /** Trefferart => Beschreibung (wie Munus 1) */
    public const TREFFERARTEN = [
        1 => 'eindeutig (Nachname, Vorname und Geburtsdatum)',
        2 => 'möglich (Nachname und Geburtsdatum, z. B. Geschwister)',
        3 => 'möglich (Nachname und Vorname, häufige Namen)',
    ];

    public static function eingerichtet(): bool
    {
        return filled(config('database.connections.'.self::VERBINDUNG.'.database'))
            && filled(config('munus.zentraldatei.kennung'))
            && strlen((string) config('munus.zentraldatei.schluessel')) >= 32;
    }

    public static function kennung(): string
    {
        return (string) config('munus.zentraldatei.kennung');
    }

    private static function db(): Connection
    {
        return DB::connection(self::VERBINDUNG);
    }

    /**
     * Prüfsummen einer Person in drei Stufen; ohne Geburtsdatum nur die Namen.
     *
     * @return array{pruefsumme_voll: ?string, pruefsumme_ohne_vorname: ?string, pruefsumme_namen: string}
     */
    public static function pruefsummen(Person $person): array
    {
        $teil = fn (?string $text): string => mb_strtolower(trim((string) preg_replace('/\s+/u', ' ', (string) $text)));
        $summe = fn (string ...$teile): string => hash_hmac('sha256', implode('|', $teile), (string) config('munus.zentraldatei.schluessel'));
        $geburt = $person->geburtsdatum?->format('Y-m-d');

        return [
            'pruefsumme_voll' => $geburt ? $summe($teil($person->nachname), $teil($person->vorname), $geburt) : null,
            'pruefsumme_ohne_vorname' => $geburt ? $summe($teil($person->nachname), $geburt) : null,
            'pruefsumme_namen' => $summe($teil($person->nachname), $teil($person->vorname)),
        ];
    }

    /** Wird das Führungszeugnis gemeldet? Nur ohne Verurteilung und nur eigene Einträge. */
    public static function meldbar(Fuehrungszeugnis|Qualifikation $eintrag): bool
    {
        if (filled($eintrag->aus_zentraldatei) || $eintrag->person === null || $eintrag->person->trashed()) {
            return false;
        }

        return $eintrag instanceof Qualifikation || ! $eintrag->verurteilung;
    }

    /** Fehler der Zentraldatei dürfen die Arbeit im Verband nie aufhalten. */
    public static function sicher(callable $aufgabe): void
    {
        if (! self::eingerichtet()) {
            return;
        }
        try {
            $aufgabe();
        } catch (Throwable $fehler) {
            Log::warning('Zentraldatei: '.$fehler->getMessage());
        }
    }

    public static function melden(Fuehrungszeugnis|Qualifikation $eintrag): void
    {
        $tabelle = self::tabelle($eintrag);
        if (! self::meldbar($eintrag)) {
            self::db()->table($tabelle)->where('verband_kennung', self::kennung())->where('lokale_id', $eintrag->getKey())->delete();

            return;
        }
        self::verbandMelden();
        $werte = [...self::pruefsummen($eintrag->person), ...self::angaben($eintrag), 'geaendert_am' => now()];
        $schluessel = ['verband_kennung' => self::kennung(), 'lokale_id' => $eintrag->getKey()];
        if (self::db()->table($tabelle)->where($schluessel)->exists()) {
            self::db()->table($tabelle)->where($schluessel)->update($werte);
        } else {
            self::db()->table($tabelle)->insert([...$schluessel, ...$werte, 'angelegt_am' => now()]);
        }
    }

    public static function entfernen(Fuehrungszeugnis|Qualifikation $eintrag): void
    {
        self::db()->table(self::tabelle($eintrag))->where('verband_kennung', self::kennung())->where('lokale_id', $eintrag->getKey())->delete();
    }

    /** Nach einer Änderung von Name oder Geburtsdatum alle Einträge der Person neu melden. */
    public static function personMelden(Person $person): void
    {
        foreach ([...$person->fuehrungszeugnisse()->get(), ...$person->qualifikationen()->get()] as $eintrag) {
            $eintrag->setRelation('person', $person);
            self::melden($eintrag);
        }
    }

    /**
     * Vollständiger Abgleich: alle meldbaren Einträge melden und Einträge dieses Verbands
     * entfernen, die es hier nicht mehr gibt (gelöscht, Löschfrist, Verurteilung eingetragen).
     *
     * @return array{fuehrungszeugnisse: int, qualifikationen: int, entfernt: int}
     */
    public static function abgleichen(): array
    {
        $ergebnis = ['fuehrungszeugnisse' => 0, 'qualifikationen' => 0, 'entfernt' => 0];
        foreach ([Fuehrungszeugnis::class => 'fuehrungszeugnisse', Qualifikation::class => 'qualifikationen'] as $klasse => $art) {
            $gemeldet = [];
            $klasse::query()->with('person')->chunkById(200, function ($eintraege) use (&$gemeldet, &$ergebnis, $art): void {
                foreach ($eintraege as $eintrag) {
                    if (self::meldbar($eintrag)) {
                        self::melden($eintrag);
                        $gemeldet[] = $eintrag->getKey();
                        $ergebnis[$art]++;
                    }
                }
            });
            $ergebnis['entfernt'] += self::db()->table('zentral_'.$art)->where('verband_kennung', self::kennung())
                ->when($gemeldet !== [], fn ($q) => $q->whereNotIn('lokale_id', $gemeldet))->delete();
        }

        return $ergebnis;
    }

    /**
     * Treffer anderer Verbände zu einer Person: zuerst eindeutige, sonst die erste Stufe mit
     * Treffern (wie Munus 1). Führungszeugnisse nur, solange sie gültig sind (fünf Jahre).
     *
     * @param  'fuehrungszeugnisse'|'qualifikationen'  $art
     * @return list<array<string, mixed>>
     */
    public static function suchen(Person $person, string $art): array
    {
        if (! self::eingerichtet()) {
            return [];
        }
        $summen = self::pruefsummen($person);
        foreach ([1 => 'pruefsumme_voll', 2 => 'pruefsumme_ohne_vorname', 3 => 'pruefsumme_namen'] as $stufe => $spalte) {
            if ($summen[$spalte] === null) {
                continue;
            }
            $treffer = self::db()->table('zentral_'.$art.' as e')
                ->leftJoin('zentral_verbaende as v', 'v.kennung', '=', 'e.verband_kennung')
                ->where('e.'.$spalte, $summen[$spalte])
                ->where('e.verband_kennung', '!=', self::kennung())
                ->when($art === 'fuehrungszeugnisse', fn ($q) => $q
                    ->where('e.ausgestellt_am', '>', today()->subYears(Fuehrungszeugnis::GUELTIG_JAHRE)->toDateString())
                    ->orderByDesc('e.ausgestellt_am'))
                ->when($art === 'qualifikationen', fn ($q) => $q->orderBy('e.art'))
                ->get(['e.*', 'v.name as verband'])
                ->map(fn ($z): array => [...(array) $z, 'trefferart' => $stufe, 'verband' => $z->verband ?? $z->verband_kennung])
                ->all();
            if ($treffer !== []) {
                return $treffer;
            }
        }

        return [];
    }

    /** Eintrag der Zentraldatei (für die Übernahme) @return array<string, mixed>|null */
    public static function eintrag(string $art, int $id): ?array
    {
        $z = self::db()->table('zentral_'.$art.' as e')->leftJoin('zentral_verbaende as v', 'v.kennung', '=', 'e.verband_kennung')
            ->where('e.id', $id)->first(['e.*', 'v.name as verband']);

        return $z ? [...(array) $z, 'verband' => $z->verband ?? $z->verband_kennung] : null;
    }

    /** Führungszeugnis aus der Zentraldatei übernehmen */
    public static function fuehrungszeugnisUebernehmen(Person $person, int $id): Fuehrungszeugnis
    {
        $z = self::eintrag('fuehrungszeugnisse', $id) ?? throw new \InvalidArgumentException('Der Eintrag ist nicht mehr in der Zentraldatei.');

        return $person->fuehrungszeugnisse()->create([
            'ausgestellt_am' => $z['ausgestellt_am'],
            'eingesehen_am' => $z['eingesehen_am'],
            'eingesehen_durch' => (string) $z['verband'],
            'verurteilung' => false,
            'hinweistext' => 'Aus der Zentraldatei übernommen am '.today()->format('d.m.Y').'; Einsicht hat '.$z['verband'].' genommen.',
            'aus_zentraldatei' => mb_substr((string) $z['verband'], 0, 150),
        ]);
    }

    /** Qualifikation aus der Zentraldatei übernehmen; die Art wählt der Benutzer aus dem eigenen Katalog. */
    public static function qualifikationUebernehmen(Person $person, int $id, int $art, ?int $stufe): Qualifikation
    {
        $z = self::eintrag('qualifikationen', $id) ?? throw new \InvalidArgumentException('Der Eintrag ist nicht mehr in der Zentraldatei.');

        return $person->qualifikationen()->create([
            'art' => $art, 'stufe' => $stufe,
            'gueltig_von' => $z['gueltig_von'], 'gueltig_bis' => $z['gueltig_bis'],
            'hinweistext' => mb_substr('Aus der Zentraldatei übernommen ('.$z['verband'].', '.$z['art'].($z['stufe'] ? ', '.$z['stufe'] : '').')', 0, 255),
            'aus_zentraldatei' => mb_substr((string) $z['verband'], 0, 150),
        ]);
    }

    /** Passender Wert im eigenen Katalog zu einem Klartext der Zentraldatei */
    public static function katalogwert(int $katalog, ?string $klartext): ?int
    {
        if (blank($klartext)) {
            return null;
        }
        foreach (Katalogwert::auswahl($katalog) as $wert => $text) {
            if (mb_strtolower(trim($text)) === mb_strtolower(trim($klartext))) {
                return (int) $wert;
            }
        }

        return null;
    }

    /** Kennung des fiktiven zweiten Verbands für Test- und Musterumgebungen */
    public const MUSTERVERBAND = 'musterverband-sued';

    /**
     * Fiktiver zweiter Verband für Test- und Musterumgebungen: Er meldet Führungszeugnisse und
     * Qualifikationen zu einigen eigenen Personen ohne Führungszeugnis, damit sich „Aus der
     * Zentraldatei übernehmen“ ausprobieren lässt. Frühere Einträge des Musterverbands werden
     * vorher entfernt; die Prüfsummen entstehen wie bei einem echten Verband.
     *
     * @return array{fuehrungszeugnisse: int, qualifikationen: int}
     */
    public static function musterverband(int $anzahl = 6): array
    {
        $kennung = self::MUSTERVERBAND;
        foreach (['zentral_fuehrungszeugnisse', 'zentral_qualifikationen'] as $tabelle) {
            self::db()->table($tabelle)->where('verband_kennung', $kennung)->delete();
        }
        self::db()->table('zentral_verbaende')->updateOrInsert(['kennung' => $kennung],
            ['name' => 'Musterverband Süd e.V.', 'angelegt_am' => now(), 'geaendert_am' => now()]);

        $personen = Person::query()->whereNotNull('geburtsdatum')->whereDoesntHave('fuehrungszeugnisse')
            ->orderBy('id')->limit($anzahl)->get();
        $art = array_values(Katalogwert::auswahl(Qualifikation::KATALOG_ART))[0] ?? 'Jugendleiter-Card';
        $ergebnis = ['fuehrungszeugnisse' => 0, 'qualifikationen' => 0];
        foreach ($personen as $nr => $person) {
            $schluessel = ['verband_kennung' => $kennung, 'lokale_id' => 900000 + $person->getKey(), 'angelegt_am' => now(), 'geaendert_am' => now()];
            $ausgestellt = today()->subMonths(3 + 7 * $nr);
            self::db()->table('zentral_fuehrungszeugnisse')->insert([...$schluessel, ...self::pruefsummen($person),
                'ausgestellt_am' => $ausgestellt->toDateString(), 'eingesehen_am' => $ausgestellt->addWeeks(2)->toDateString()]);
            $ergebnis['fuehrungszeugnisse']++;
            if ($nr % 2 === 0) {
                self::db()->table('zentral_qualifikationen')->insert([...$schluessel, ...self::pruefsummen($person),
                    'art' => mb_substr($art, 0, 100), 'stufe' => null,
                    'gueltig_von' => today()->subYear()->toDateString(), 'gueltig_bis' => today()->addYears(2)->toDateString()]);
                $ergebnis['qualifikationen']++;
            }
        }

        return $ergebnis;
    }

    private static function verbandMelden(): void
    {
        $name = (string) (Fuehrungszeugnisanforderung::verband()?->name ?: config('app.name'));
        $vorhanden = self::db()->table('zentral_verbaende')->where('kennung', self::kennung())->first();
        if ($vorhanden === null) {
            self::db()->table('zentral_verbaende')->insert(['kennung' => self::kennung(), 'name' => $name, 'angelegt_am' => now(), 'geaendert_am' => now()]);
        } elseif ($vorhanden->name !== $name) {
            self::db()->table('zentral_verbaende')->where('kennung', self::kennung())->update(['name' => $name, 'geaendert_am' => now()]);
        }
    }

    private static function tabelle(Fuehrungszeugnis|Qualifikation $eintrag): string
    {
        return $eintrag instanceof Fuehrungszeugnis ? 'zentral_fuehrungszeugnisse' : 'zentral_qualifikationen';
    }

    /** @return array<string, mixed> */
    private static function angaben(Fuehrungszeugnis|Qualifikation $eintrag): array
    {
        $datum = fn (?Carbon $d): ?string => $d?->toDateString();

        return $eintrag instanceof Fuehrungszeugnis
            ? ['ausgestellt_am' => $datum($eintrag->ausgestellt_am), 'eingesehen_am' => $datum($eintrag->eingesehen_am)]
            : ['art' => mb_substr($eintrag->bezeichnung(), 0, 100),
                'stufe' => $eintrag->stufe ? mb_substr((string) Katalogwert::klartext(Qualifikation::KATALOG_STUFE, $eintrag->stufe), 0, 100) : null,
                'gueltig_von' => $datum($eintrag->gueltig_von), 'gueltig_bis' => $datum($eintrag->gueltig_bis)];
    }
}

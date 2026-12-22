<?php

namespace App\Datenschutz;

use App\Models\Adresse;
use App\Models\Emailadresse;
use App\Models\Kontaktdatum;
use App\Models\Konto;
use App\Models\Newsletterabo;
use App\Models\Person;
use App\Models\Protokolleintrag;
use App\Models\Rufnummer;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

/**
 * Mögliche Dubletten (Munus 1: Qualitätssicherung).
 *
 * - Personen: gleiches Geburtsdatum und gleicher Nachname oder Vorname; ohne anonymisierte,
 *   gelöschte, Paare, die beide als Zwilling markiert sind, und Paare, die als „kein Doppel“
 *   geprüft sind.
 * - Kontaktdaten: gleiche Adresse, Rufnummer, E-Mail-Adresse oder IBAN in mehreren Datensätzen;
 *   außerdem Kontaktdaten ohne Inhaber.
 */
final class Dubletten
{
    /** Art => [Klasse, Bezeichnung, Spalten für den Vergleich] */
    public const KONTAKTARTEN = [
        'adresse' => [Adresse::class, 'Adressen', ['strasse', 'hausnummer_von', 'hausnummer_bis', 'hausnummer_zusatz', 'plz', 'ort', 'zusatz']],
        'rufnummer' => [Rufnummer::class, 'Rufnummern', ['landesvorwahl', 'vorwahl', 'rufnummer', 'durchwahl']],
        'emailadresse' => [Emailadresse::class, 'E-Mail-Adressen', ['adresse']],
        'konto' => [Konto::class, 'Konten', ['iban']],
    ];

    /**
     * Personenpaare, die doppelt sein könnten.
     *
     * @return list<array{a: int, b: int}>
     */
    public static function personenpaare(): array
    {
        return DB::table('personen as a')
            ->join('personen as b', function ($j): void {
                $j->on('a.geburtsdatum', '=', 'b.geburtsdatum')->whereColumn('a.id', '<', 'b.id');
            })
            ->where(fn ($q) => $q->whereColumn('a.nachname', 'b.nachname')->orWhereColumn('a.vorname', 'b.vorname'))
            ->whereNotNull('a.geburtsdatum')
            ->where('a.anonymisiert', false)->where('b.anonymisiert', false)
            ->whereNull('a.geloescht_am')->whereNull('b.geloescht_am')
            ->where(fn ($q) => $q->where('a.zwilling', false)->orWhere('b.zwilling', false))
            ->whereNotExists(fn ($q) => $q->from('dubletten_geprueft as g')->whereColumn('g.person_id', 'a.id')->whereColumn('g.andere_person_id', 'b.id'))
            ->orderBy('a.nachname')->orderBy('a.vorname')->orderBy('a.id')
            ->get(['a.id as a', 'b.id as b'])
            ->map(fn ($z): array => ['a' => (int) $z->a, 'b' => (int) $z->b])->all();
    }

    /** Merkt ein Paar als „kein Doppel“ vor. */
    public static function keinDoppel(int $a, int $b): void
    {
        [$a, $b] = [min($a, $b), max($a, $b)];
        DB::table('dubletten_geprueft')->insertOrIgnore([
            'person_id' => $a, 'andere_person_id' => $b, 'angelegt_am' => now(), 'geaendert_am' => now(),
            'angelegt_von' => Auth::id(), 'geaendert_von' => Auth::id(),
        ]);
    }

    /** Gibt es schon eine Person mit gleichem Namen und Geburtsdatum? @return list<Person> */
    public static function gleichePersonen(?string $nachname, ?string $vorname, mixed $geburtsdatum, ?int $ausser = null): array
    {
        if (blank($nachname) || blank($geburtsdatum)) {
            return [];
        }

        return Person::query()->nichtAnonymisiert()
            ->where('nachname', trim($nachname))->where('vorname', trim((string) $vorname))
            ->whereDate('geburtsdatum', $geburtsdatum)
            ->when($ausser, fn ($q) => $q->whereKeyNot($ausser))
            ->orderBy('id')->get()->all();
    }

    /**
     * Gruppen gleicher Kontaktdaten einer Art.
     *
     * @return list<list<int>> IDs je Gruppe, die kleinste zuerst
     */
    public static function kontaktgruppen(string $art): array
    {
        [$klasse, , $spalten] = self::KONTAKTARTEN[$art];
        $tabelle = (new $klasse)->getTable();
        $gruppen = [];
        foreach (DB::table($tabelle)->orderBy('id')->get(['id', ...$spalten]) as $zeile) {
            $werte = array_map(fn (string $s): string => mb_strtolower(preg_replace('/\s+/', '', (string) $zeile->{$s})), $spalten);
            if (implode('', $werte) === '') {
                continue;
            }
            $gruppen[implode('|', $werte)][] = (int) $zeile->id;
        }

        return array_values(array_filter($gruppen, fn (array $ids): bool => count($ids) > 1));
    }

    /**
     * Führt gleiche Kontaktdaten zusammen: Die Zuordnungen gehen auf den ältesten Datensatz über,
     * die übrigen werden gelöscht.
     *
     * @param  list<int>  $ids
     */
    public static function kontakteZusammenfuehren(string $art, array $ids): int
    {
        [$klasse] = self::KONTAKTARTEN[$art];
        sort($ids);
        $bleibt = array_shift($ids);
        if ($bleibt === null || $ids === []) {
            return 0;
        }
        $zuordnung = $art.'_inhaber';

        return DB::transaction(function () use ($klasse, $zuordnung, $art, $bleibt, $ids): int {
            if ($art === Emailadresse::ART) {
                self::mailadressenVereinen($bleibt, $ids);
            }
            foreach ($ids as $id) {
                foreach (DB::table($zuordnung)->where($art.'_id', $id)->get() as $z) {
                    $doppelt = DB::table($zuordnung)->where($art.'_id', $bleibt)->where('inhaber_typ', $z->inhaber_typ)
                        ->where('inhaber_id', $z->inhaber_id)->exists();
                    if ($doppelt) {
                        DB::table($zuordnung)->where('id', $z->id)->delete();
                    } else {
                        DB::table($zuordnung)->where('id', $z->id)->update([$art.'_id' => $bleibt]);
                    }
                }
                /** @var Kontaktdatum|null $kontakt */
                $kontakt = $klasse::query()->find($id);
                $kontakt?->delete();
            }
            Protokolleintrag::query()->create([
                'zeitpunkt' => now(), 'benutzer_id' => Auth::id(), 'aktion' => Protokolleintrag::GEAENDERT,
                'tabelle' => (new $klasse)->getTable(), 'datensatz_id' => $bleibt, 'aenderungen' => ['zusammengefuehrt' => $ids],
                'hinweis' => 'Doppelte Datensätze zusammengeführt',
            ]);

            return count($ids);
        });
    }

    /**
     * Beim Zusammenführen von E-Mail-Adressen: Sperren gelten weiter, wenn eine der Adressen sie
     * hatte; Newsletterabos gehen auf die bleibende Adresse über (ein laufendes Abo geht vor).
     *
     * @param  list<int>  $ids
     */
    private static function mailadressenVereinen(int $bleibt, array $ids): void
    {
        $ziel = Emailadresse::query()->findOrFail($bleibt);
        $andere = Emailadresse::query()->whereIn('id', $ids)->get();
        foreach (['newslettersperre', 'sperre_mitarbeiteraktualisierung', 'sperre_geburtstagsmails'] as $sperre) {
            if (! $ziel->{$sperre} && $andere->contains(fn (Emailadresse $e): bool => (bool) $e->{$sperre})) {
                $ziel->{$sperre} = true;
            }
        }
        $ziel->save();
        foreach (Newsletterabo::query()->whereIn('emailadresse_id', $ids)->get() as $abo) {
            $vorhanden = Newsletterabo::query()->where('emailadresse_id', $bleibt)->where('newsletter_id', $abo->newsletter_id)->first();
            if ($vorhanden === null) {
                $abo->update(['emailadresse_id' => $bleibt]);
            } elseif ($vorhanden->ende !== null && $abo->ende === null) {
                $vorhanden->update(['ende' => null, 'beginn' => $abo->beginn ?? $vorhanden->beginn]);
            }
        }
    }

    /** Kontaktdaten ohne Inhaber (E-Mail-Adressen mit Newsletterabo zählen nicht dazu) @return list<int> */
    public static function verwaist(string $art): array
    {
        [$klasse] = self::KONTAKTARTEN[$art];
        $tabelle = (new $klasse)->getTable();

        return DB::table($tabelle)
            ->whereNotExists(fn ($q) => $q->from($art.'_inhaber as z')->whereColumn('z.'.$art.'_id', $tabelle.'.id'))
            ->when($art === Emailadresse::ART, fn ($q) => $q->whereNotExists(fn ($n) => $n->from('newsletterabos as n')
                ->whereColumn('n.emailadresse_id', $tabelle.'.id')->whereNull('n.ende')))
            ->orderBy('id')->pluck('id')->map(fn ($id): int => (int) $id)->all();
    }

    public static function verwaisteLoeschen(string $art): int
    {
        [$klasse] = self::KONTAKTARTEN[$art];
        $ids = self::verwaist($art);
        $klasse::query()->whereIn('id', $ids)->get()->each->delete();

        return count($ids);
    }
}

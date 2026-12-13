<?php

namespace App\Datenschutz;

use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Einstellung;
use App\Models\Person;
use App\Models\Protokolleintrag;
use App\Models\Zuwendungsbestaetigung;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Löschen personenbezogener Daten in drei Stufen (Munus 1: Prod_Delete_Person_anonymisieren):
 *
 * - Daten reduzieren: Solange Buchungen oder Zuwendungsbestätigungen der Person in der
 *   gesetzlichen Aufbewahrungsfrist liegen, bleiben Name, Adressen und Konten. Gelöscht wird
 *   alles andere: Mailadressen, Rufnummern, Zuordnungen, Beziehungen, Führungszeugnisse,
 *   Qualifikationen, Verknüpfungen mit Kalendereinträgen, Krankheiten, Hinweistexte und weitere
 *   Angaben zur Person.
 * - Anonymisieren: erst nach Ablauf der Aufbewahrungsfrist. Zusätzlich entfallen Name, Adressen
 *   und Konten; das Geburtsdatum wird auf den Monatsersten gesetzt. Anmeldungen, Buchungen und
 *   Qualifikationen bleiben für Statistik und Buchhaltung. Die Religion bleibt.
 * - Endgültig löschen: nur ohne Buchungen und Zuwendungsbestätigungen.
 *
 * In allen Stufen werden Kontaktdaten nur gelöscht, wenn sie keinem anderen Inhaber gehören, und
 * die Protokolleinträge mit den gelöschten Angaben entfernt. Im Versandprotokoll werden
 * Mailadresse (und beim Anonymisieren der Name) ersetzt. Ein neuer Protokolleintrag hält ohne
 * Inhalte fest, was geschehen ist.
 */
final class Loeschung
{
    public const EINSTELLUNG_AUFBEWAHRUNG = 'datenschutz.aufbewahrung_jahre';

    public const NAME = 'Anonymisiert';

    /** Tage im Papierkorb bis zum endgültigen Löschen bzw. Anonymisieren */
    public const PAPIERKORB_TAGE = 30;

    /** Tage nach dem Ende der letzten Freizeit, nach denen die Krankheiten gelöscht werden */
    public const KRANKHEITEN_TAGE = 90;

    /** Kontaktdaten: Art => [Kontakttabelle, Zuordnungstabelle] */
    private const KONTAKTE = [
        'adresse' => ['adressen', 'adresse_inhaber'],
        'rufnummer' => ['rufnummern', 'rufnummer_inhaber'],
        'emailadresse' => ['emailadressen', 'emailadresse_inhaber'],
        'konto' => ['konten', 'konto_inhaber'],
    ];

    /** Verknüpfungen, die beim Reduzieren gelöscht werden (Tabelle => Spalten mit der Person) */
    private const VERKNUEPFUNGEN = [
        'person_gemeinde' => ['person_id'],
        'person_verband' => ['person_id'],
        'person_jugendring' => ['person_id'],
        'person_organisation' => ['person_id'],
        'person_beziehungen' => ['person_id', 'bezugsperson_id'],
        'fuehrungszeugnisse' => ['person_id'],
        'qualifikationen' => ['person_id'],
        'kalendereintrag_person' => ['person_id'],
    ];

    /** Felder der Person, die beim Reduzieren geleert werden (Religion bleibt) */
    private const FELDER = ['weitere_vornamen', 'rufname', 'geburtsname', 'geburtsort', 'geburtsland', 'krankheiten', 'hinweistext', 'reiter'];

    public static function aufbewahrungJahre(): int
    {
        return max(1, (int) (Einstellung::wert(self::EINSTELLUNG_AUFBEWAHRUNG) ?? 10));
    }

    /**
     * Ende der Aufbewahrungsfrist: 31.12. des Jahres der letzten Buchung bzw. Zuwendungsbestätigung
     * plus die eingestellte Zahl von Jahren (§ 147 AO). null ohne Buchungen und Bestätigungen.
     */
    public static function aufbewahrungBis(Person $person): ?Carbon
    {
        $anmeldungen = DB::table('anmeldungen')->where('person_id', $person->id)->pluck('id');
        $buchung = Buchung::query()->withTrashed()
            ->where(fn ($q) => $q->where('person_id', $person->id)->orWhereIn('anmeldung_id', $anmeldungen))
            ->max('datum');
        $bestaetigung = Zuwendungsbestaetigung::query()->where('empfaenger_typ', 'person')->where('empfaenger_id', $person->id)->max('ende');
        $jahr = collect([$buchung, $bestaetigung])->filter()->map(fn ($d): int => Carbon::parse($d)->year)->max();

        return $jahr === null ? null : Carbon::create($jahr + self::aufbewahrungJahre(), 12, 31)->endOfDay();
    }

    public static function inAufbewahrung(Person $person): bool
    {
        return self::aufbewahrungBis($person)?->isFuture() ?? false;
    }

    /** Hat die Person Buchungen oder Zuwendungsbestätigungen (auch außerhalb der Frist)? */
    public static function hatBuchhaltung(Person $person): bool
    {
        return self::aufbewahrungBis($person) !== null;
    }

    /** Löscht alles, was nicht steuerrelevant ist. */
    public static function reduzieren(Person $person): void
    {
        DB::transaction(function () use ($person): void {
            $entfernt = self::grunddatenLoeschen($person, ['rufnummer', 'emailadresse']);
            DB::table('personen')->where('id', $person->id)->update([
                'daten_reduziert_am' => now(), 'geaendert_am' => now(), 'geaendert_von' => Auth::id(),
            ]);
            self::protokollBereinigen($person, $entfernt, false);
            self::vermerken($person, 'Nicht steuerrelevante Daten gelöscht (Aufbewahrungsfrist bis '
                .self::aufbewahrungBis($person)?->format('d.m.Y').')');
        });
        $person->refresh();
    }

    /** Anonymisiert die Person; nicht möglich, solange die Aufbewahrungsfrist läuft. */
    public static function anonymisieren(Person $person): void
    {
        if (($bis = self::aufbewahrungBis($person)) !== null && $bis->isFuture()) {
            throw ValidationException::withMessages(['person' => $person->name().' hat Buchungen oder Zuwendungsbestätigungen, '
                .'die bis '.$bis->format('d.m.Y').' aufbewahrt werden müssen. Bis dahin lassen sich nur die übrigen Daten löschen.']);
        }
        DB::transaction(function () use ($person): void {
            $entfernt = self::grunddatenLoeschen($person, array_keys(self::KONTAKTE));
            DB::table('personen')->where('id', $person->id)->update([
                'nachname' => self::NAME, 'vorname' => null, 'geburtsdatum' => $person->geburtsdatum?->copy()->startOfMonth(),
                'anonymisiert' => true, 'anonymisiert_am' => now(), 'geaendert_am' => now(), 'geaendert_von' => Auth::id(),
            ]);
            DB::table('mailversand_empfaenger')->where('empfaenger_typ', 'person')->where('empfaenger_id', $person->id)
                ->update(['name' => self::NAME]);
            self::protokollBereinigen($person, $entfernt, true);
            self::vermerken($person, 'Person anonymisiert');
        });
        $person->refresh();
    }

    /** Löscht die Person endgültig; nur ohne Buchungen und Zuwendungsbestätigungen. */
    public static function endgueltigLoeschen(Person $person): void
    {
        if (self::hatBuchhaltung($person)) {
            throw ValidationException::withMessages(['person' => $person->name().' hat Buchungen oder Zuwendungsbestätigungen und lässt sich nicht endgültig löschen.']);
        }
        DB::transaction(function () use ($person): void {
            $entfernt = self::grunddatenLoeschen($person, array_keys(self::KONTAKTE));
            $entfernt['anmeldungen'] = DB::table('anmeldungen')->where('person_id', $person->id)->pluck('id')->all();
            $entfernt['anmeldung_ressource'] = DB::table('anmeldung_ressource')->whereIn('anmeldung_id', $entfernt['anmeldungen'])->pluck('id')->all();
            DB::table('mailversand_empfaenger')->where('empfaenger_typ', 'person')->where('empfaenger_id', $person->id)
                ->update(['name' => self::NAME]);
            $id = $person->id;
            DB::table('personen')->where('id', $id)->delete();
            self::protokollBereinigen($person, $entfernt, true);
            Protokolleintrag::query()->create([
                'zeitpunkt' => now(), 'benutzer_id' => Auth::id(), 'aktion' => Protokolleintrag::GELOESCHT,
                'tabelle' => 'personen', 'datensatz_id' => $id, 'aenderungen' => null, 'hinweis' => 'Person endgültig gelöscht',
            ]);
        });
    }

    /**
     * Gemeinsamer Teil aller Stufen. Liefert die entfernten Datensätze je Tabelle.
     *
     * @param  list<string>  $kontaktarten
     * @return array<string, list<int>>
     */
    private static function grunddatenLoeschen(Person $person, array $kontaktarten): array
    {
        $entfernt = [];
        foreach ($kontaktarten as $art) {
            [$tabelle, $zuordnung] = self::KONTAKTE[$art];
            $zeilen = DB::table($zuordnung)->where('inhaber_typ', 'person')->where('inhaber_id', $person->id)->get(['id', $art.'_id']);
            $entfernt[$zuordnung] = $zeilen->pluck('id')->all();
            DB::table($zuordnung)->whereIn('id', $entfernt[$zuordnung])->delete();
            $verwaist = $zeilen->pluck($art.'_id')->filter(fn ($k): bool => ! DB::table($zuordnung)->where($art.'_id', $k)->exists())->values()->all();
            DB::table($tabelle)->whereIn('id', $verwaist)->delete();
            $entfernt[$tabelle] = $verwaist;
        }

        $gemeinden = DB::table('person_gemeinde')->where('person_id', $person->id)->pluck('id');
        $entfernt['person_gemeinde_aufgaben'] = DB::table('person_gemeinde_aufgaben')->whereIn('person_gemeinde_id', $gemeinden)->pluck('id')->all();
        $entfernt['mitarbeiterrueckmeldungen'] = DB::table('mitarbeiterrueckmeldungen')->whereIn('person_gemeinde_id', $gemeinden)->pluck('id')->all();
        foreach (self::VERKNUEPFUNGEN as $tabelle => $spalten) {
            $abfrage = DB::table($tabelle)->where(function ($q) use ($spalten, $person): void {
                foreach ($spalten as $spalte) {
                    $q->orWhere($spalte, $person->id);
                }
            });
            $entfernt[$tabelle] = (clone $abfrage)->pluck('id')->all();
            $abfrage->delete();
        }
        DB::table('dubletten_geprueft')->where('person_id', $person->id)->orWhere('andere_person_id', $person->id)->delete();
        DB::table('ressourcen')->where('person_id', $person->id)->update(['person_id' => null]);

        $anmeldungen = DB::table('anmeldungen')->where('person_id', $person->id)->pluck('id');
        DB::table('anmeldungen')->whereIn('id', $anmeldungen)->update(['hinweistext' => null, 'gruppenanmeldung_durch' => null]);
        DB::table('anmeldung_ressource')->whereIn('anmeldung_id', $anmeldungen)->update(['hinweistext' => null]);
        DB::table('mailversand_empfaenger')->where('empfaenger_typ', 'person')->where('empfaenger_id', $person->id)
            ->update(['adresse' => '', 'platzhalter' => null, 'link' => null]);

        $leer = array_fill_keys(self::FELDER, null);
        $leer['geburtsdatum'] = $person->geburtsdatum?->copy()->startOfMonth();
        DB::table('personen')->where('id', $person->id)->update($leer);

        return $entfernt;
    }

    /**
     * Entfernt die Protokolleinträge der Person und der gelöschten Datensätze. Bei Anmeldungen und
     * Anmeldeoptionen werden nur Hinweistexte aus den Einträgen entfernt.
     *
     * @param  array<string, list<int>>  $entfernt
     */
    private static function protokollBereinigen(Person $person, array $entfernt, bool $auchName): void
    {
        $entfernt['personen'] = [$person->id];
        foreach ($entfernt as $tabelle => $ids) {
            foreach (array_chunk($ids, 500) as $teil) {
                Protokolleintrag::query()->where('tabelle', $tabelle)->whereIn('datensatz_id', $teil)->delete();
            }
        }

        $anmeldungen = DB::table('anmeldungen')->where('person_id', $person->id)->pluck('id')->all();
        $optionen = DB::table('anmeldung_ressource')->whereIn('anmeldung_id', $anmeldungen)->pluck('id')->all();
        foreach (['anmeldungen' => $anmeldungen, 'anmeldung_ressource' => $optionen] as $tabelle => $ids) {
            Protokolleintrag::query()->where('tabelle', $tabelle)->whereIn('datensatz_id', $ids)->get()
                ->each(function (Protokolleintrag $eintrag) use ($auchName): void {
                    $werte = array_diff_key($eintrag->aenderungen ?? [], array_flip(['hinweistext', 'gruppenanmeldung_durch']));
                    $eintrag->aenderungen = $werte;
                    if ($auchName) {
                        $eintrag->hinweis = null;
                    }
                    $eintrag->save();
                });
        }
    }

    private static function vermerken(Person $person, string $hinweis): void
    {
        Protokolleintrag::query()->create([
            'zeitpunkt' => now(), 'benutzer_id' => Auth::id(), 'aktion' => Protokolleintrag::GEAENDERT,
            'tabelle' => 'personen', 'datensatz_id' => $person->id, 'aenderungen' => null, 'hinweis' => $hinweis,
        ]);
    }

    /**
     * Papierkorb: Personen, die seit 30 Tagen gelöscht sind, werden endgültig gelöscht. Mit
     * Buchungen werden sie anonymisiert oder, solange die Aufbewahrungsfrist läuft, auf die
     * steuerrelevanten Daten reduziert und nach Ablauf der Frist anonymisiert.
     *
     * @return array{geloescht: int, anonymisiert: int, reduziert: int}
     */
    public static function papierkorbAufraeumen(): array
    {
        $ergebnis = ['geloescht' => 0, 'anonymisiert' => 0, 'reduziert' => 0];
        Person::query()->onlyTrashed()->where('anonymisiert', false)
            ->where('geloescht_am', '<=', now()->subDays(self::PAPIERKORB_TAGE))
            ->orderBy('id')->each(function (Person $person) use (&$ergebnis): void {
                $bis = self::aufbewahrungBis($person);
                if ($bis === null) {
                    self::endgueltigLoeschen($person);
                    $ergebnis['geloescht']++;
                } elseif ($bis->isPast()) {
                    self::anonymisieren($person);
                    $ergebnis['anonymisiert']++;
                } elseif ($person->daten_reduziert_am === null) {
                    self::reduzieren($person);
                    $ergebnis['reduziert']++;
                }
            });

        return $ergebnis;
    }

    /**
     * Personen mit Krankheiten, deren letzte Freizeit seit 90 Tagen vorbei ist und die keine
     * spätere oder laufende Freizeit haben. Personen ohne Anmeldungen bleiben unberührt.
     *
     * @return list<int>
     */
    public static function krankheitenFaellig(): array
    {
        $grenze = now()->subDays(self::KRANKHEITEN_TAGE);

        return Person::query()->withTrashed()->whereNotNull('krankheiten')
            ->whereHas('anmeldungen')
            ->whereDoesntHave('anmeldungen', fn ($q) => $q->whereHas('freizeit', fn ($f) => $f->withTrashed()
                ->where(fn ($z) => $z->whereNull('ende')->orWhere('ende', '>', $grenze))))
            ->pluck('id')->all();
    }

    /** Löscht die Krankheiten 90 Tage nach dem Ende der letzten Freizeit. */
    public static function krankheitenLoeschen(): int
    {
        $ids = self::krankheitenFaellig();
        Person::query()->withTrashed()->whereIn('id', $ids)->get()
            ->each(fn (Person $p) => $p->forceFill(['krankheiten' => null])->save());

        return count($ids);
    }

    /** Hinweistexte zu Anmeldungen, deren Freizeit seit 90 Tagen vorbei ist (nur von Hand löschen) */
    public static function hinweistexteNachFreizeit(): Builder
    {
        return Anmeldung::query()->whereNotNull('hinweistext')->where('hinweistext', '!=', '')
            ->whereHas('freizeit', fn ($f) => $f->where('ende', '<=', now()->subDays(self::KRANKHEITEN_TAGE)));
    }
}

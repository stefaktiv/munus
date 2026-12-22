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
 *   alles andere: E-Mail-Adressen, Rufnummern, Zuordnungen, Beziehungen, Führungszeugnisse,
 *   Qualifikationen, Verknüpfungen mit Kalendereinträgen, Krankheiten, Hinweistexte und weitere
 *   Angaben zur Person.
 * - Anonymisieren: erst nach Ablauf der Aufbewahrungsfrist. Zusätzlich entfallen Name, Adressen
 *   und Konten; das Geburtsdatum wird auf den Monatsersten gesetzt. Anmeldungen, Buchungen und
 *   die Gemeindemitarbeit (ohne Hinweistexte und Rückmeldungen) bleiben für Statistik und
 *   Buchhaltung. Die Religion bleibt. Sinnvoll nur, wenn es solche Daten gibt (fuerStatistik()).
 * - Endgültig löschen: nur ohne Buchungen und Zuwendungsbestätigungen; ohne Daten für die
 *   Statistik der Normalfall statt des Anonymisierens.
 *
 * In allen Stufen werden Kontaktdaten nur gelöscht, wenn sie keinem anderen Inhaber gehören, und
 * die Protokolleinträge mit den gelöschten Angaben entfernt. Im Versandprotokoll werden
 * E-Mail-Adresse (und beim Anonymisieren der Name) ersetzt. Ein neuer Protokolleintrag hält ohne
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

    /**
     * Bleibt nach dem Anonymisieren etwas für Statistik oder Buchhaltung? Anmeldungen zu Freizeiten
     * (Teilnehmer und Mitarbeiter), Buchungen, Zuwendungsbestätigungen oder Gemeindemitarbeit.
     * Ohne all das wird die Person besser gleich endgültig gelöscht.
     */
    public static function fuerStatistik(Person $person): bool
    {
        return DB::table('anmeldungen')->where('person_id', $person->id)->exists()
            || DB::table('person_gemeinde')->where('person_id', $person->id)->exists()
            || self::hatBuchhaltung($person);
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
            $entfernt = self::grunddatenLoeschen($person, array_keys(self::KONTAKTE), true);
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
     * Gemeinsamer Teil aller Stufen. Liefert die entfernten (oder geleerten) Datensätze je Tabelle;
     * deren Protokolleinträge werden danach entfernt. Mit $gemeindenBehalten (Anonymisieren) bleibt
     * die Gemeindemitarbeit mit Zeiträumen und Aufgaben für die Statistik; Hinweistexte, Quelle,
     * Rückmeldelink und Rückmeldungen entfallen.
     *
     * @param  list<string>  $kontaktarten
     * @return array<string, list<int>>
     */
    private static function grunddatenLoeschen(Person $person, array $kontaktarten, bool $gemeindenBehalten = false): array
    {
        $entfernt = [];
        foreach ($kontaktarten as $art) {
            [$tabelle, $zuordnung] = self::KONTAKTE[$art];
            $zeilen = DB::table($zuordnung)->where('inhaber_typ', 'person')->where('inhaber_id', $person->id)->get(['id', $art.'_id']);
            $entfernt[$zuordnung] = $zeilen->pluck('id')->all();
            DB::table($zuordnung)->whereIn('id', $entfernt[$zuordnung])->delete();
            $verwaist = $zeilen->pluck($art.'_id')->filter(fn ($k): bool => ! DB::table($zuordnung)->where($art.'_id', $k)->exists())->values()->all();
            if ($tabelle === 'emailadressen') {
                self::mailadressenAusProtokoll(DB::table('emailadressen')->whereIn('id', $verwaist)->pluck('adresse')->all());
            }
            DB::table($tabelle)->whereIn('id', $verwaist)->delete();
            $entfernt[$tabelle] = $verwaist;
        }

        $gemeinden = DB::table('person_gemeinde')->where('person_id', $person->id)->pluck('id');
        $entfernt['person_gemeinde_aufgaben'] = DB::table('person_gemeinde_aufgaben')->whereIn('person_gemeinde_id', $gemeinden)->pluck('id')->all();
        $entfernt['mitarbeiterrueckmeldungen'] = DB::table('mitarbeiterrueckmeldungen')->whereIn('person_gemeinde_id', $gemeinden)->pluck('id')->all();
        if ($gemeindenBehalten) {
            DB::table('mitarbeiterrueckmeldungen')->whereIn('id', $entfernt['mitarbeiterrueckmeldungen'])->delete();
            DB::table('person_gemeinde')->whereIn('id', $gemeinden)->update(['hinweistext' => null, 'quelle' => null,
                'rueckmeldecode' => null, 'aktualisierung_angefragt_am' => null, 'aktualisierung_bestaetigt_am' => null]);
            // nicht mehr in aktuellen Listen der Gemeinde
            DB::table('person_gemeinde')->whereIn('id', $gemeinden)->where('inaktuell', false)->update(['inaktuell' => true, 'inaktuell_seit' => now()->toDateString()]);
            DB::table('person_gemeinde_aufgaben')->whereIn('person_gemeinde_id', $gemeinden)->update(['inaktuell' => true]);
            $entfernt['person_gemeinde'] = $gemeinden->all();
        }
        foreach (self::VERKNUEPFUNGEN as $tabelle => $spalten) {
            if ($gemeindenBehalten && $tabelle === 'person_gemeinde') {
                continue;
            }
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

    /**
     * Zusätzliche Sicherung: Entfernt jeden Protokolleintrag, der eine der gelöschten E-Mail-Adressen
     * enthält, gleich zu welcher Tabelle. Nur Adressen, die keinem anderen Inhaber mehr gehören;
     * die Einträge zu einer gemeinsamen Adresse bleiben beim anderen Inhaber.
     *
     * @param  list<string>  $adressen
     */
    private static function mailadressenAusProtokoll(array $adressen): void
    {
        $maske = fn (string $text): string => '%'.addcslashes($text, '\\%_').'%';
        foreach (array_filter($adressen, fn ($a): bool => is_string($a) && trim($a) !== '') as $adresse) {
            $imJson = substr((string) json_encode($adresse), 1, -1);
            Protokolleintrag::query()->where(fn ($q) => $q->where('hinweis', 'like', $maske($adresse))
                ->orWhere('aenderungen', 'like', $maske($imJson))->orWhere('aenderungen', 'like', $maske($adresse)))->delete();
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
     * Papierkorb: Personen, die seit 30 Tagen gelöscht sind, werden endgültig gelöscht. Mit Daten
     * für die Statistik (Anmeldungen, Gemeindemitarbeit, Buchungen) werden sie anonymisiert oder,
     * solange die Aufbewahrungsfrist läuft, auf die steuerrelevanten Daten reduziert und nach
     * Ablauf der Frist anonymisiert.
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
                if ($bis === null && ! self::fuerStatistik($person)) {
                    self::endgueltigLoeschen($person);
                    $ergebnis['geloescht']++;
                } elseif ($bis === null || $bis->isPast()) {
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

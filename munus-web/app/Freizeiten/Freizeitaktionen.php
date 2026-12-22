<?php

namespace App\Freizeiten;

use App\Buchhaltung\Teilnehmerkonto;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Mailversand;
use App\Models\Person;
use App\Versand\Empfaengerauswahl;
use App\Versand\Serienmail;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Aktionen für eine ganze Freizeit (Munus 1: Formulare „FZ Absage“, „FZ Absage zurücknehmen“,
 * „FZ Teilnehmergebühren ändern“, „FZ Mitarbeiterpreis ändern“, „FZ Teilnehmergebühren
 * ausbuchen“ und „FZ Datenübernahme“).
 */
class Freizeitaktionen
{
    /** Anfang des Absagegrunds bei Anmeldungen, die mit der Freizeit abgesagt wurden */
    public const ABSAGEGRUND = 'Freizeit abgesagt';

    /** Katalog 25: Normal */
    public const STATUS_NORMAL = 1;

    /** Übernahme: Teilnehmer oder Mitarbeiter */
    public const ARTEN = ['teilnehmer' => 'Teilnehmer', 'mitarbeiter' => 'Mitarbeiter'];

    // ------------------------------------------------------------ Absage

    /**
     * Die Freizeit absagen. Mit $anmeldungen werden auch alle Anmeldungen abgesagt, die weder
     * abgesagt noch storniert sind; ihre Gebühren und Rabatte werden zurückgenommen, ohne
     * Stornokosten. Schon gezahlte Beträge stehen danach als Guthaben zur Rückzahlung.
     *
     * @return Collection<int, Anmeldung> die abgesagten Anmeldungen
     */
    public static function absagen(Freizeit $freizeit, bool $anmeldungen, ?string $grund = null): Collection
    {
        return DB::transaction(function () use ($freizeit, $anmeldungen, $grund): Collection {
            $freizeit->update(['status' => Freizeit::STATUS_ABGESAGT]);
            if (! $anmeldungen) {
                return new Collection;
            }
            $text = mb_substr(self::ABSAGEGRUND.(filled($grund) ? ': '.trim((string) $grund) : ''), 0, 255);
            $betroffen = $freizeit->anmeldungen()->gueltig()->with('person')->get();
            foreach ($betroffen as $anmeldung) {
                $anmeldung->update(['absage' => true, 'absage_am' => today(), 'absage_grund' => $text]);
                Teilnehmerkonto::forderungenEntfernen($anmeldung, 'Freizeit abgesagt');
            }

            return $betroffen;
        });
    }

    /** Anmeldungen, die mit der Freizeit abgesagt wurden. @return Collection<int, Anmeldung> */
    public static function mitAbgesagt(Freizeit $freizeit): Collection
    {
        return $freizeit->anmeldungen()->where('absage', true)->where('stornierung', false)
            ->where('absage_grund', 'like', self::ABSAGEGRUND.'%')->with('person')->get();
    }

    /**
     * Die Absage zurücknehmen: Die Freizeit bekommt den gewählten Status. Mit $anmeldungen
     * werden die Anmeldungen wieder aktiv, die mit der Freizeit abgesagt wurden, und ihre
     * Gebühren, Rabatte und Aufpreise neu gebucht. Einzeln abgesagte oder stornierte
     * Anmeldungen bleiben, wie sie sind.
     *
     * @return Collection<int, Anmeldung> die wieder aktiven Anmeldungen
     */
    public static function absageZuruecknehmen(Freizeit $freizeit, int $status, bool $anmeldungen): Collection
    {
        if ($status === Freizeit::STATUS_ABGESAGT) {
            throw ValidationException::withMessages(['status' => 'Bitte einen anderen Status als „abgesagt“ wählen.']);
        }

        return DB::transaction(function () use ($freizeit, $status, $anmeldungen): Collection {
            $freizeit->update(['status' => $status]);
            if (! $anmeldungen) {
                return new Collection;
            }
            $betroffen = self::mitAbgesagt($freizeit);
            foreach ($betroffen as $anmeldung) {
                $anmeldung->update(['absage' => false]);
                Teilnehmerkonto::forderungenBuchen($anmeldung->refresh());
            }

            return $betroffen;
        });
    }

    // ------------------------------------------------------------ Preise

    /**
     * Teilnehmer- oder Mitarbeiterpreis ändern. Mit $nachtragen wird der Unterschied bei allen
     * angemeldeten Anmeldungen dieser Art nachgebucht; sonst gilt der neue Preis nur für neue
     * Anmeldungen. Auf der Warteliste fallen noch keine Gebühren an; beim Nachrücken gilt der
     * neue Preis.
     *
     * @param  'teilnehmer'|'mitarbeiter'  $art
     * @return Collection<int, Anmeldung> Anmeldungen, bei denen nachgebucht wurde
     */
    public static function preisAendern(Freizeit $freizeit, string $art, float $neu, bool $nachtragen): Collection
    {
        $neu = round($neu, 2);
        if ($neu < 0) {
            throw ValidationException::withMessages(['preis' => 'Der Preis darf nicht negativ sein.']);
        }
        $feld = $art === 'mitarbeiter' ? 'mitarbeiterpreis' : 'preis';
        if ($feld === 'preis' && $neu < (float) $freizeit->anzahlung) {
            throw ValidationException::withMessages(['preis' => 'Der Preis darf nicht niedriger sein als die Anzahlung ('.Buchung::euro($freizeit->anzahlung).').']);
        }
        $alt = (float) $freizeit->{$feld};

        return DB::transaction(function () use ($freizeit, $art, $neu, $nachtragen, $feld, $alt): Collection {
            $freizeit->update([$feld => $neu]);
            if (! $nachtragen) {
                return new Collection;
            }
            $text = ($art === 'mitarbeiter' ? 'Änderung des Mitarbeiterpreises' : 'Änderung der Teilnehmergebühren')
                .' von '.Buchung::euro($alt).' auf '.Buchung::euro($neu);
            $geaendert = new Collection;
            $anmeldungen = $freizeit->anmeldungen()->angemeldet()->with('person')
                ->when($art === 'mitarbeiter', fn ($q) => $q->mitarbeiter(), fn ($q) => $q->teilnehmer())->get();
            foreach ($anmeldungen as $anmeldung) {
                if (Teilnehmerkonto::preisNachtragen($anmeldung, $neu, $text) !== null) {
                    $geaendert->push($anmeldung);
                }
            }

            return $geaendert;
        });
    }

    /**
     * Offene Restbeträge aller Anmeldungen der Freizeit ausbuchen.
     *
     * @param  'geldeingang'|'erlass'  $wie
     * @param  list<int>|null  $anmeldungIds  nur diese Anmeldungen (null: alle)
     * @return array{anzahl: int, summe: float}
     */
    public static function ausbuchen(Freizeit $freizeit, string $wie, ?int $umsatzId = null, ?array $anmeldungIds = null): array
    {
        return DB::transaction(function () use ($freizeit, $wie, $umsatzId, $anmeldungIds): array {
            $anzahl = 0;
            $summe = 0.0;
            $anmeldungen = $freizeit->anmeldungen()->with('freizeit')
                ->when($anmeldungIds !== null, fn ($q) => $q->whereKey($anmeldungIds))
                ->whereRaw(Teilnehmerkonto::offenSql().' > 0')->orderBy('id')->get();
            foreach ($anmeldungen as $anmeldung) {
                $betrag = Teilnehmerkonto::ausbuchen($anmeldung, $wie, $umsatzId);
                if ($betrag !== null) {
                    $anzahl++;
                    $summe += $betrag;
                }
            }

            return ['anzahl' => $anzahl, 'summe' => round($summe, 2)];
        });
    }

    /** Anzahl und Summe der offenen Beträge. @return array{anzahl: int, summe: float} */
    public static function offeneBetraege(Freizeit $freizeit): array
    {
        $zeile = DB::query()->fromSub($freizeit->anmeldungen()->toBase()->selectRaw(Teilnehmerkonto::offenSql().' as offen'), 'o')
            ->where('offen', '>', 0)->selectRaw('count(*) as anzahl, coalesce(sum(offen), 0) as summe')->first();

        return ['anzahl' => (int) ($zeile->anzahl ?? 0), 'summe' => round((float) ($zeile->summe ?? 0), 2)];
    }

    // ------------------------------------------------------------ Übernahme

    /**
     * Anmeldungen der Quelle, die übernommen würden: Teilnehmer oder Mitarbeiter, weder abgesagt
     * noch storniert, ohne anonymisierte Personen und ohne Personen, die schon in der Ziel-
     * freizeit angemeldet sind.
     *
     * @param  'teilnehmer'|'mitarbeiter'  $von
     * @return Collection<int, Anmeldung>
     */
    public static function uebernahmeKandidaten(Freizeit $quelle, Freizeit $ziel, string $von): Collection
    {
        if ($quelle->is($ziel)) {
            return new Collection;
        }

        return $quelle->anmeldungen()->gueltig()
            ->when($von === 'mitarbeiter', fn ($q) => $q->mitarbeiter(), fn ($q) => $q->teilnehmer())
            ->whereHas('person', fn ($p) => $p->nichtAnonymisiert())
            ->whereNotIn('person_id', $ziel->anmeldungen()->select('person_id'))
            ->with('person')
            ->get()->sortBy(fn (Anmeldung $a): string => mb_strtolower($a->person->nachname.' '.$a->person->vorname))->values();
    }

    /**
     * Anmeldungen aus einer anderen Freizeit übernehmen (Munus 1: Anmeldung_Übernahme_aus_Freizeit).
     * Bleibt die Art gleich, bleibt auch der Status (z. B. Begleitperson, Referent). Gebühren
     * werden wie bei jeder neuen Anmeldung gebucht. Ist kein Platz mehr frei, kommen
     * Teilnehmer auf die Warteliste.
     *
     * @param  'teilnehmer'|'mitarbeiter'  $von
     * @param  'teilnehmer'|'mitarbeiter'  $als
     * @return array{uebernommen: int, warteliste: int}
     */
    public static function uebernehmen(Freizeit $quelle, Freizeit $ziel, string $von, string $als): array
    {
        if ($quelle->is($ziel)) {
            throw ValidationException::withMessages(['quelle' => 'Bitte eine andere Freizeit wählen.']);
        }

        return DB::transaction(function () use ($quelle, $ziel, $von, $als): array {
            $uebernommen = 0;
            $warteliste = 0;
            foreach (self::uebernahmeKandidaten($quelle, $ziel, $von) as $alt) {
                $status = $von === $als ? $alt->status : ($als === 'mitarbeiter' ? Anmeldung::STATUS_MITARBEITER : Anmeldung::STATUS_TEILNEHMER);
                $alsTeilnehmer = $status < Anmeldung::STATUS_MITARBEITER;
                $aufWarteliste = $alsTeilnehmer && ! $ziel->hatPlatzFuer($alt->person->geschlecht);
                Anmeldung::query()->create([
                    'person_id' => $alt->person_id, 'freizeit_id' => $ziel->id, 'status' => $status,
                    'aufgaben' => $alsTeilnehmer ? null : ($von === $als ? $alt->aufgaben : null),
                    'warteliste' => $aufWarteliste, 'angemeldet_am' => now(),
                    'quelle' => 'Übernahme aus Freizeit '.$quelle->id,
                    'hinweistext' => mb_substr('Übernommen aus '.$quelle->protokollhinweis(), 0, 255),
                ]);
                $uebernommen++;
                $warteliste += $aufWarteliste ? 1 : 0;
            }

            return ['uebernommen' => $uebernommen, 'warteliste' => $warteliste];
        });
    }

    // ------------------------------------------------------------ Hinweis per Mail

    /**
     * Mail an die Personen der Anmeldungen vorbereiten (wartet im Versandprotokoll auf das
     * Senden). Personen ohne E-Mail-Adresse werden übergangen.
     *
     * @param  Collection<int, Anmeldung>  $anmeldungen
     * @return array{0: Mailversand, 1: list<string>} Versand und Namen ohne E-Mail-Adresse
     */
    public static function hinweisAnlegen(Freizeit $freizeit, Collection $anmeldungen, string $betreff, string $text, string $anlass, Benutzer $benutzer): array
    {
        Serienmail::pruefen($betreff, $text, []);
        $empfaenger = $anmeldungen->pluck('person')->filter(fn (?Person $p): bool => $p !== null && $p->anonymisiert_am === null)
            ->unique('id')->map(fn (Person $p) => Empfaengerauswahl::person($p, false, $freizeit->bezeichnung()))->values();
        $ohne = $empfaenger->filter(fn ($e): bool => blank($e->email))->pluck('name')->values()->all();
        $kreis = $anlass.': '.$freizeit->bezeichnung();
        $versand = Serienmail::versandAnlegen($empfaenger, $betreff, $text, [], $benutzer, $kreis, Mailversand::HINWEIS, $freizeit->id);

        return [$versand, $ohne];
    }

    /** Vorschlag für den Mailtext bei einer Absage */
    public static function absagetext(Freizeit $freizeit): string
    {
        return "{Anrede},\n\nleider müssen wir die Freizeit „{Freizeit}“".($freizeit->zeitraum() ? ' ('.$freizeit->zeitraum().')' : '')
            ." absagen. Deine Anmeldung ist damit hinfällig.\n\nBereits gezahlte Beträge erstatten wir dir vollständig. "
            ."Bitte teile uns dafür deine Bankverbindung mit, falls wir sie noch nicht haben.\n\nWir bedauern die Absage sehr und hoffen, dich bei einer anderen Freizeit wiederzusehen.";
    }

    /** Vorschlag für den Mailtext bei einer Preisänderung */
    public static function preistext(Freizeit $freizeit, string $art, float $neu): string
    {
        $was = $art === 'mitarbeiter' ? 'der Mitarbeiterpreis' : 'der Preis';

        return "{Anrede},\n\nfür die Freizeit „{Freizeit}“".($freizeit->zeitraum() ? ' ('.$freizeit->zeitraum().')' : '')
            ." hat sich {$was} geändert. Er beträgt jetzt ".Buchung::euro($neu).".\n\n"
            .'Den neuen Betrag haben wir in deinem Teilnehmerkonto berücksichtigt. Bei Fragen melde dich gern bei uns.';
    }
}

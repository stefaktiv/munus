<?php

namespace App\Buchhaltung;

use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Buchung;
use App\Models\Buchungsart;
use Closure;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Validation\ValidationException;

/**
 * Teilnehmerkonto einer Anmeldung: Forderungen, Rabatte, Geldeingänge und Rückzahlungen.
 *
 * Wie in Munus 1 (Prod_Insert_PersFZ, Funktion_Frühbucherrabatt,
 * Funktion_PersFZ_Optionsauswahl_hinzufügen) entstehen beim Anlegen einer Anmeldung, von Hand
 * oder beim Import, automatisch Buchungen:
 * - Teilnehmer und Begleitpersonen: Teilnehmergebühren (Art 51) in Höhe des Freizeitpreises,
 *   Mitarbeiter: Mitarbeitergebühren (Art 54) in Höhe des Mitarbeiterpreises;
 * - Frühbucherrabatt (Art 153), wenn die Freizeit einen hat und die Anmeldung rechtzeitig kam;
 * - Aufpreise gewählter Auswahlmöglichkeiten (Art 52/55, negative Beträge als Rabatt 151/155).
 * Wird eine Auswahlmöglichkeit wieder abgewählt, wird ihre Buchung gelöscht (in einem
 * abgeschlossenen Jahr storniert).
 *
 * Die Übernahme aus Munus 1 schreibt direkt in die Tabellen und löst nichts aus.
 */
class Teilnehmerkonto
{
    /** Gebühren und Extrakosten (Forderungen) */
    public const GEBUEHREN = [51, 52, 54, 55];

    public const STORNOGEBUEHREN = [53];

    /** Geldeingänge und Rückzahlungen auf Teilnehmergebühren */
    public const ZAHLUNGEN = [11, 111];

    /** Geldeingänge und Rückzahlungen auf Stornogebühren */
    public const STORNOZAHLUNGEN = [13, 113];

    /** Rabatte haben Buchungsarten über 150. */
    public const RABATTE_AB = 151;

    private static bool $automatik = true;

    /**
     * Führt etwas ohne automatische Buchungen aus.
     *
     * @template T
     *
     * @param  Closure(): T  $aufgabe
     * @return T
     */
    public static function ohneAutomatik(Closure $aufgabe): mixed
    {
        $vorher = self::$automatik;
        self::$automatik = false;
        try {
            return $aufgabe();
        } finally {
            self::$automatik = $vorher;
        }
    }

    /** @return array{gebuehren: float, stornogebuehren: float, rabatte: float, bezahlt: float, storno_bezahlt: float, offen: float, anzahlung_offen: float|null} */
    public static function stand(Anmeldung $anmeldung): array
    {
        $summen = Buchung::query()->where('anmeldung_id', $anmeldung->id)
            ->selectRaw('buchungsart_id, sum(betrag) as summe')->groupBy('buchungsart_id')
            ->pluck('summe', 'buchungsart_id')->map(fn ($s): float => (float) $s);
        $summe = fn (array $arten): float => round($summen->only($arten)->sum(), 2);

        $gebuehren = $summe(self::GEBUEHREN);
        $storno = $summe(self::STORNOGEBUEHREN);
        $rabatte = round($summen->filter(fn (float $s, int $art): bool => $art >= self::RABATTE_AB)->sum(), 2);
        $bezahlt = $summe(self::ZAHLUNGEN);
        $stornoBezahlt = $summe(self::STORNOZAHLUNGEN);

        // Anzahlung: höchstens der Preis nach Rabatten (Munus 1 rechnete den Rabatt mit falschem Vorzeichen)
        $freizeit = $anmeldung->freizeit;
        $anzahlung = (float) ($freizeit?->anzahlung ?? 0);
        $anzahlungOffen = $anzahlung > 0 && ! $anmeldung->istMitarbeiter()
            ? round(max(0, min($anzahlung, (float) $freizeit->preis + $rabatte) - $bezahlt), 2) : null;

        return [
            'gebuehren' => $gebuehren,
            'stornogebuehren' => $storno,
            'rabatte' => $rabatte,
            'bezahlt' => $bezahlt,
            'storno_bezahlt' => $stornoBezahlt,
            'offen' => round($gebuehren + $storno + $rabatte - $bezahlt - $stornoBezahlt, 2),
            'anzahlung_offen' => $anzahlungOffen,
        ];
    }

    /** Offener Betrag (positiv: noch zu zahlen, negativ: Guthaben) */
    public static function offen(Anmeldung $anmeldung): float
    {
        return self::stand($anmeldung)['offen'];
    }

    /** SQL-Ausdruck für den offenen Betrag, z. B. für Spalten und Filter der Anmeldungsliste. */
    public static function offenSql(string $anmeldungId = 'anmeldungen.id'): string
    {
        $plus = implode(', ', [...self::GEBUEHREN, ...self::STORNOGEBUEHREN]);
        $minus = implode(', ', [...self::ZAHLUNGEN, ...self::STORNOZAHLUNGEN]);

        return "(select coalesce(sum(case when b.buchungsart_id in ({$plus}) or b.buchungsart_id >= ".self::RABATTE_AB.' then b.betrag'
            ." when b.buchungsart_id in ({$minus}) then -b.betrag else 0 end), 0)"
            ." from buchungen b where b.anmeldung_id = {$anmeldungId} and b.geloescht_am is null)";
    }

    /** Beim Anlegen einer Anmeldung: Gebühren und Frühbucherrabatt buchen. */
    public static function anmeldungAngelegt(Anmeldung $anmeldung): void
    {
        $freizeit = $anmeldung->freizeit;
        // Wie in Munus 1: Auf der Warteliste, abgesagt oder storniert fallen keine Gebühren an.
        if (! self::$automatik || $freizeit === null || $anmeldung->warteliste || $anmeldung->absage || $anmeldung->stornierung) {
            return;
        }

        $mitarbeiter = $anmeldung->istMitarbeiter();
        $preis = (float) ($mitarbeiter ? $freizeit->mitarbeiterpreis : $freizeit->preis);
        if ($preis > 0) {
            self::buchen($anmeldung, $mitarbeiter ? Buchungsart::MITARBEITERGEBUEHREN : Buchungsart::TEILNEHMERGEBUEHREN, $preis,
                $mitarbeiter ? 'Mitarbeitergebühren' : 'Teilnehmergebühren');
        }

        $angemeldet = $anmeldung->angemeldet_am ?? now();
        if (! $mitarbeiter && $freizeit->fruehbucherrabatt && $freizeit->fruehbucherrabatt_bis !== null && $freizeit->fruehbucherpreis !== null
            && $angemeldet->copy()->startOfDay()->lte($freizeit->fruehbucherrabatt_bis)) {
            $rabatt = round((float) $freizeit->fruehbucherpreis - (float) $freizeit->preis, 2);
            if ($rabatt < 0) {
                self::buchen($anmeldung, Buchungsart::FRUEHBUCHERRABATT, $rabatt, 'Frühbucherrabatt');
            }
        }
    }

    /** Beim Wählen einer Auswahlmöglichkeit: Aufpreis buchen. */
    public static function auswahlGewaehlt(AnmeldungRessource $zuordnung): void
    {
        $ressource = $zuordnung->ressource;
        $anmeldung = $zuordnung->anmeldung;
        $aufpreis = round((float) ($ressource?->aufpreis ?? 0), 2);
        if (! self::$automatik || $anmeldung === null || $aufpreis === 0.0 || $zuordnung->inaktuell) {
            return;
        }

        $art = match (true) {
            $anmeldung->istMitarbeiter() => $aufpreis > 0 ? Buchungsart::MITARBEITERGEBUEHREN_EXTRAKOSTEN : Buchungsart::RABATT_MITARBEITERGEBUEHREN,
            default => $aufpreis > 0 ? Buchungsart::TEILNEHMERGEBUEHREN_EXTRAKOSTEN : Buchungsart::RABATT_TEILNEHMERGEBUEHREN,
        };
        $text = trim(($ressource->option?->titel ? $ressource->option->titel.' - ' : '').$ressource->titel);
        self::buchen($anmeldung, $art, $aufpreis, mb_substr($text, 0, 250), ['ressource_id' => $ressource->id]);
    }

    /** Beim Abwählen: die Buchung des Aufpreises löschen, in einem abgeschlossenen Jahr stornieren. */
    public static function auswahlEntfernt(AnmeldungRessource $zuordnung): void
    {
        if (! self::$automatik) {
            return;
        }
        $buchungen = Buchung::query()->where('anmeldung_id', $zuordnung->anmeldung_id)->where('ressource_id', $zuordnung->ressource_id)
            ->whereNull('storno_von_id')->whereDoesntHave('storno')->get();
        foreach ($buchungen as $buchung) {
            if ($buchung->sperrgrund() === null) {
                $buchung->delete();
            } else {
                $buchung->stornieren('Auswahlmöglichkeit abgewählt', today());
            }
        }
    }

    /**
     * Gebühren und Rabatte einer Anmeldung zurücknehmen, z. B. wenn die ganze Freizeit abgesagt
     * wird (Munus 1: Prod_Update_PersFZ_Statusänderung). Gelöscht wird, was sich noch ändern
     * lässt, sonst storniert. Geldeingänge bleiben; ein Guthaben wird zurückgezahlt. Mit
     * $mitStorno fallen auch Stornogebühren weg (Absage, Warteliste, Wiederaufnahme).
     *
     * @return int Anzahl der zurückgenommenen Buchungen
     */
    public static function forderungenEntfernen(Anmeldung $anmeldung, string $hinweis, bool $mitStorno = false): int
    {
        $arten = $mitStorno ? [...self::GEBUEHREN, ...self::STORNOGEBUEHREN] : self::GEBUEHREN;

        return self::zuruecknehmen(Buchung::query()->where('anmeldung_id', $anmeldung->id)
            ->where(fn ($q) => $q->whereIn('buchungsart_id', $arten)->orWhere('buchungsart_id', '>=', self::RABATTE_AB)), $hinweis);
    }

    /** Stornogebühren zurücknehmen, z. B. wenn sich das Stornodatum ändert. */
    public static function stornogebuehrenEntfernen(Anmeldung $anmeldung, string $hinweis): int
    {
        return self::zuruecknehmen(Buchung::query()->where('anmeldung_id', $anmeldung->id)
            ->whereIn('buchungsart_id', self::STORNOGEBUEHREN), $hinweis);
    }

    /** @param  Builder<Buchung>  $abfrage */
    private static function zuruecknehmen($abfrage, string $hinweis): int
    {
        $buchungen = $abfrage->whereNull('storno_von_id')->whereDoesntHave('storno')->get();
        foreach ($buchungen as $buchung) {
            if ($buchung->sperrgrund() === null) {
                $buchung->delete();
            } else {
                $buchung->stornieren($hinweis, today());
            }
        }

        return $buchungen->count();
    }

    /**
     * Gebühren, Frühbucherrabatt und Aufpreise der gewählten Auswahlmöglichkeiten neu buchen,
     * z. B. wenn die Absage einer Freizeit zurückgenommen wird.
     */
    public static function forderungenBuchen(Anmeldung $anmeldung): void
    {
        self::anmeldungAngelegt($anmeldung);
        foreach ($anmeldung->zuordnungen()->where('inaktuell', false)->with(['ressource.option', 'anmeldung.freizeit'])->get() as $zuordnung) {
            self::auswahlGewaehlt($zuordnung);
        }
    }

    /**
     * Den Preis nachträglich ändern (Munus 1: „FZ Teilnehmergebühren ändern“ und „FZ
     * Mitarbeiterpreis ändern“, Schaltfläche „Nachtragen“): Der Unterschied zwischen dem neuen
     * Preis und den schon gebuchten Gebühren (Art 51 bzw. 54) wird als eigene Buchung
     * nachgetragen. So bleiben bisherige Buchungen unverändert.
     *
     * @return float|null der nachgetragene Betrag, null ohne Änderung
     */
    public static function preisNachtragen(Anmeldung $anmeldung, float $neuerPreis, string $text): ?float
    {
        $art = $anmeldung->istMitarbeiter() ? Buchungsart::MITARBEITERGEBUEHREN : Buchungsart::TEILNEHMERGEBUEHREN;
        $gebucht = (float) Buchung::query()->where('anmeldung_id', $anmeldung->id)->where('buchungsart_id', $art)->sum('betrag');
        $unterschied = round($neuerPreis - $gebucht, 2);
        if ($unterschied === 0.0) {
            return null;
        }
        self::buchen($anmeldung, $art, $unterschied, mb_substr($text, 0, 250));

        return $unterschied;
    }

    /**
     * Offenen Restbetrag ausbuchen (Munus 1: „FZ Teilnehmergebühren ausbuchen“,
     * Freizeit_Buchungen_schließen): als Geldeingang (Art 11, nach Absage oder Stornierung 13),
     * wahlweise auf einen Umsatz (z. B. eine Sammelüberweisung), oder als Erlass (Rabatt 151
     * bzw. 155). Ein Guthaben bleibt unberührt.
     *
     * @return float|null der ausgebuchte Betrag, null wenn nichts offen ist
     */
    public static function ausbuchen(Anmeldung $anmeldung, string $wie, ?int $umsatzId = null): ?float
    {
        $offen = self::offen($anmeldung);
        if ($offen <= 0) {
            return null;
        }
        $mitarbeiter = $anmeldung->istMitarbeiter();
        if ($wie === 'erlass') {
            self::buchen($anmeldung, $mitarbeiter ? Buchungsart::RABATT_MITARBEITERGEBUEHREN : Buchungsart::RABATT_TEILNEHMERGEBUEHREN,
                -$offen, 'Erlass des Restbetrags');
        } else {
            $storno = $anmeldung->absage || $anmeldung->stornierung;
            self::buchen($anmeldung, $storno ? Buchungsart::STORNOGEBUEHREN_GELDEINGANG : Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG,
                $offen, ($mitarbeiter ? 'Mitarbeitergebühren' : 'Teilnehmergebühren').' Geldeingang', ['umsatz_id' => $umsatzId]);
        }

        return $offen;
    }

    /** @param  array<string, mixed>  $weitere */
    private static function buchen(Anmeldung $anmeldung, int $art, float $betrag, string $text, array $weitere = []): void
    {
        try {
            Buchung::automatisch(fn (): Buchung => Buchung::query()->create(['datum' => today()->toDateString(), 'betrag' => $betrag,
                'buchungsart_id' => $art, 'anmeldung_id' => $anmeldung->id, 'text' => $text, ...$weitere]));
        } catch (ValidationException $fehler) {
            throw ValidationException::withMessages(['anmeldung' => 'Die Buchung „'.$text.'“ konnte nicht angelegt werden: '
                .implode(' ', $fehler->validator->errors()->all())]);
        }
    }
}

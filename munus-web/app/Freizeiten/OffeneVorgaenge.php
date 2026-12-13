<?php

namespace App\Freizeiten;

use App\Buchhaltung\Teilnehmerkonto;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Freizeit;
use Illuminate\Database\Eloquent\Builder;

/**
 * Übersichten der Startseite von Munus 1 (Hauptmenü, Bereich Anmeldungen): Anmeldungen, bei
 * denen noch etwas zu tun ist. Bedingungen nach den Prozeduren Prod_Aufruf_Elternbestätigung_fehlt,
 * Prod_Aufruf_offener_Postversand, Prod_Suche_offene_Zahlung, Prod_Suche_offene_Rückzahlung und
 * Prod_Suche_offene_Stornokosten.
 */
class OffeneVorgaenge
{
    /** Schlüssel => [Bezeichnung, Beschreibung, Buchhaltungsrecht nötig] */
    public const ARTEN = [
        'eltern' => ['Fehlende Elternbestätigungen', 'Teilnehmer und Mitarbeiter künftiger Freizeiten, die zu Beginn noch nicht volljährig sind und deren Elternbestätigung fehlt.', false],
        'postversand' => ['Bestätigungen für den Postversand', 'Die Teilnahmebestätigung ging vor mehr als zwei Wochen per Mail hinaus, der Empfang ist aber nicht bestätigt. Diese Bestätigungen am besten per Post schicken.', false],
        'zahlungen' => ['Offene Zahlungen', 'Gültige Anmeldungen, bei denen noch ein Betrag offen ist.', true],
        'rueckzahlungen' => ['Offene Rückzahlungen', 'Anmeldungen mit Guthaben: Es wurde mehr gezahlt als gefordert, z. B. nach einer Absage oder Stornierung.', true],
        'stornokosten' => ['Offene Stornokosten', 'Stornierte Anmeldungen, deren Stornokosten noch nicht bezahlt sind.', true],
    ];

    /** Tage nach der Mail, ab denen eine Bestätigung als „nicht angekommen“ gilt (Munus 1: 14) */
    public const TAGE_POSTVERSAND = 14;

    public static function erlaubt(string $art, ?Benutzer $benutzer): bool
    {
        if (! isset(self::ARTEN[$art]) || ! $benutzer?->can('viewAny', Freizeit::class)) {
            return false;
        }

        return ! self::ARTEN[$art][2] || $benutzer->can('viewAny', Buchung::class);
    }

    /** @return list<string> */
    public static function erlaubteArten(?Benutzer $benutzer): array
    {
        return array_values(array_filter(array_keys(self::ARTEN), fn (string $art): bool => self::erlaubt($art, $benutzer)));
    }

    /** @return Builder<Anmeldung> */
    public static function abfrage(string $art): Builder
    {
        $abfrage = Anmeldung::query()->select('anmeldungen.*')
            ->join('freizeiten', 'freizeiten.id', '=', 'anmeldungen.freizeit_id')->whereNull('freizeiten.geloescht_am')
            ->join('personen', 'personen.id', '=', 'anmeldungen.person_id')->whereNull('personen.geloescht_am');
        $offen = Teilnehmerkonto::offenSql();

        return match ($art) {
            'eltern' => $abfrage->angemeldet()->where('anmeldungen.elternbestaetigung', false)
                ->where('freizeiten.beginn', '>=', today())->whereNotNull('personen.geburtsdatum')
                ->whereRaw('timestampdiff(year, personen.geburtsdatum, freizeiten.beginn) < 18'),
            'postversand' => $abfrage->angemeldet()->teilnehmer()->where('freizeiten.beginn', '>=', today())
                ->where(fn (Builder $q) => $q->whereNull('freizeiten.art')->orWhere('freizeiten.art', '!=', Freizeit::ART_EVENT))
                ->where('anmeldungen.teilnahmebestaetigung', true)->where('anmeldungen.teilnahmebestaetigung_per_post', false)
                ->whereNull('anmeldungen.empfang_bestaetigt_am')
                ->where('anmeldungen.teilnahmebestaetigung_am', '<=', today()->subDays(self::TAGE_POSTVERSAND)),
            'zahlungen' => $abfrage->angemeldet()->whereRaw("{$offen} >= 0.01"),
            'rueckzahlungen' => $abfrage->where('anmeldungen.warteliste', false)->whereRaw("{$offen} <= -0.01"),
            'stornokosten' => $abfrage->where('anmeldungen.stornierung', true)->whereRaw("{$offen} >= 0.01"),
        };
    }

    /** Anzahl je Art (nur erlaubte, nur künftige Freizeiten bei den Zahlungen wie in der Voreinstellung der Seite). @return array<string, int> */
    public static function anzahlen(?Benutzer $benutzer): array
    {
        $anzahlen = [];
        foreach (self::erlaubteArten($benutzer) as $art) {
            $anzahlen[$art] = self::abfrage($art)
                ->when(in_array($art, ['zahlungen', 'stornokosten'], true), fn (Builder $q) => $q->where('freizeiten.beginn', '>=', today()))
                ->count();
        }

        return $anzahlen;
    }
}

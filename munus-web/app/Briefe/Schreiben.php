<?php

namespace App\Briefe;

use App\Buchhaltung\Teilnehmerkonto;
use App\Models\Anmeldung;

/**
 * Bestätigungen und Schreiben zu einer Anmeldung (Munus 1: Berichte 200–249). Mehrere
 * Fassungen aus Munus 1 sind zu einem Schreiben zusammengefasst, das seine Absätze selbst
 * wählt (Zahlweise, Elternbestätigung, Stornokosten).
 */
final class Schreiben
{
    public const ANMELDUNG = 'anmeldung';

    public const WARTELISTE = 'warteliste';

    public const MITARBEITER = 'mitarbeiter';

    public const ELTERN_ANFORDERN = 'eltern_anfordern';

    public const ELTERN_MAHNEN = 'eltern_mahnen';

    public const ANZAHLUNG = 'anzahlung';

    public const ZAHLUNG = 'zahlung';

    /** Zahlungserinnerung, zugleich die erste Mahnstufe */
    public const ERINNERUNG = 'erinnerung';

    /** Zweite Mahnstufe */
    public const MAHNUNG = 'mahnung';

    public const FREIZEITTICKET = 'freizeitticket';

    public const STORNIERUNG = 'stornierung';

    public const ZAHLUNGEN = 'zahlungen';

    /** Formular zur schriftlichen, verbindlichen Anmeldung */
    public const SCHRIFTLICH = 'schriftlich';

    /** Übersichtsblatt mit allen Angaben der Anmeldung */
    public const UEBERSICHT = 'uebersicht';

    /** Erinnerung an den Bestätigungslink der Anmeldebestätigung */
    public const LINK_MAHNEN = 'link_mahnen';

    /** Schreiben an eine Person ohne Bezug zu einer Anmeldung (Datenschutz) */
    public const AUSSONDERUNG = 'aussonderung';

    public const AUSKUNFT = 'auskunft';

    /** Schlüssel => [Bezeichnung, Berichte in Munus 1, Bezeichnung mit Artikel für die Mail] */
    public const ALLE = [
        self::SCHRIFTLICH => ['Schriftliche Anmeldung', '204', 'das Formular für die schriftliche Anmeldung'],
        self::ANMELDUNG => ['Anmeldebestätigung', '203, 208–211', 'die Anmeldebestätigung'],
        self::LINK_MAHNEN => ['Bestätigungslink anmahnen', '221', 'die Erinnerung an die Empfangsbestätigung'],
        self::WARTELISTE => ['Wartelistenbestätigung', '207', 'die Wartelistenbestätigung'],
        self::MITARBEITER => ['Bestätigung für Mitarbeiter', '218', 'die Bestätigung der Mitarbeit'],
        self::ELTERN_ANFORDERN => ['Elternbestätigung anfordern', '205', 'die Bitte um die Elternbestätigung'],
        self::ELTERN_MAHNEN => ['Elternbestätigung anmahnen', '206', 'die Erinnerung an die Elternbestätigung'],
        self::ANZAHLUNG => ['Anzahlungsaufforderung', '214', 'die Aufforderung zur Anzahlung'],
        self::ZAHLUNG => ['Zahlungsaufforderung', '216', 'die Zahlungsaufforderung'],
        self::ERINNERUNG => ['Zahlungserinnerung (1. Mahnstufe)', '215, 223', 'die Zahlungserinnerung'],
        self::MAHNUNG => ['Mahnung (2. Mahnstufe)', '–', 'die Mahnung'],
        self::STORNIERUNG => ['Stornierungsbestätigung', '212, 213', 'die Stornierungsbestätigung'],
        self::ZAHLUNGEN => ['Übersicht der Zahlungen', '217, 227', 'die Übersicht der Zahlungen'],
        self::UEBERSICHT => ['Übersichtsblatt der Anmeldung', '201', 'die Übersicht der Anmeldung'],
        self::FREIZEITTICKET => ['Freizeitticket', '224', 'das Freizeitticket'],
    ];

    /** Schreiben an eine Person: Schlüssel => [Bezeichnung, Berichte in Munus 1, Bezeichnung mit Artikel] */
    public const PERSONENSCHREIBEN = [
        self::AUSSONDERUNG => ['Infoschreiben vor der Aussonderung', '307', 'das Infoschreiben vor der Aussonderung'],
        self::AUSKUNFT => ['Datenauskunft', '308', 'die Auskunft über die gespeicherten Daten'],
    ];

    /** Schreiben mit GiroCode, wenn noch etwas zu überweisen ist */
    public const MIT_GIROCODE = [self::ANMELDUNG, self::MITARBEITER, self::ANZAHLUNG, self::ZAHLUNG, self::ERINNERUNG, self::MAHNUNG,
        self::STORNIERUNG, self::FREIZEITTICKET];

    /**
     * Schreiben, denen das Formular immer beiliegt (sonst nur, wenn die Einverständniserklärung noch
     * fehlt): unter 18 die Einverständniserklärung, sonst die verbindliche Anmeldung.
     */
    public const MIT_FORMULAR = [self::SCHRIFTLICH, self::ELTERN_ANFORDERN, self::ELTERN_MAHNEN];

    /** Mahnstufe, die das Schreiben an der Anmeldung vermerkt */
    public const MAHNSTUFE = [self::ERINNERUNG => 1, self::MAHNUNG => 2];

    /** @return array<string, string> */
    public static function auswahl(): array
    {
        return array_map(fn (array $s): string => $s[0], self::ALLE);
    }

    public static function bezeichnung(string $schluessel): string
    {
        return (self::ALLE[$schluessel] ?? self::PERSONENSCHREIBEN[$schluessel] ?? [$schluessel])[0];
    }

    /**
     * Schreiben, die zum Stand der Anmeldung passen, wie die Schaltflächen im Anmeldemenü von
     * Munus 1 (Prod_Aufruf_Anmeldung_Menü):
     * - schriftliche Anmeldung, solange die Anmeldung noch nicht bestätigt ist;
     * - Bestätigungslink anmahnen, wenn die Bestätigung per Mail mit Link ging und der Empfang
     *   noch nicht bestätigt ist;
     * - Anmelde- bzw. Mitarbeiterbestätigung und Freizeitticket bei gültiger Anmeldung,
     *   Wartelistenbestätigung auf der Warteliste, Stornierungsbestätigung nach der Stornierung;
     * - Elternbestätigung anfordern unter 18, solange sie fehlt; anmahnen, wenn angefordert;
     * - Anzahlung, solange sie offen ist, mehr als 14 Tage vor Beginn und frühestens 10 Tage nach
     *   der Bestätigung; Zahlungserinnerung 15 bis 59 Tage vor Beginn, Zahlungsaufforderung
     *   weniger als 22 Tage vor Beginn, Mahnung nach der Erinnerung; jeweils bei offenem Betrag;
     * - Übersicht der Zahlungen, sobald es Buchungen gibt; Übersichtsblatt immer.
     *
     * @return list<string>
     */
    public static function passend(Anmeldung $anmeldung): array
    {
        $aktiv = ! $anmeldung->absage && ! $anmeldung->stornierung && ! $anmeldung->warteliste;
        $freizeit = $anmeldung->freizeit;
        $alter = $anmeldung->person && $freizeit ? $freizeit->alterBeiBeginn($anmeldung->person) : null;
        $tage = $freizeit?->beginn ? (int) today()->diffInDays($freizeit->beginn->copy()->startOfDay(), false) : null;
        $stand = Teilnehmerkonto::stand($anmeldung);
        $offen = $stand['offen'] > 0;
        $seitBestaetigung = $anmeldung->teilnahmebestaetigung_am ? (int) $anmeldung->teilnahmebestaetigung_am->diffInDays(today()) : null;

        $passend = [];
        if ($aktiv && ! $anmeldung->teilnahmebestaetigung) {
            $passend[] = self::SCHRIFTLICH;
        }
        if ($aktiv) {
            $passend[] = $anmeldung->istMitarbeiter() ? self::MITARBEITER : self::ANMELDUNG;
        }
        if ($aktiv && $anmeldung->teilnahmebestaetigung && ! $anmeldung->teilnahmebestaetigung_per_post
            && filled($anmeldung->bestaetigungscode) && $anmeldung->empfang_bestaetigt_am === null) {
            $passend[] = self::LINK_MAHNEN;
        }
        if ($anmeldung->warteliste && ! $anmeldung->absage && ! $anmeldung->stornierung) {
            $passend[] = self::WARTELISTE;
        }
        if ($aktiv && $alter !== null && $alter < 18 && ! $anmeldung->elternbestaetigung) {
            $passend[] = self::ELTERN_ANFORDERN;
            if ($anmeldung->elternbestaetigung_angefordert_am !== null) {
                $passend[] = self::ELTERN_MAHNEN;
            }
        }
        if ($aktiv && ($stand['anzahlung_offen'] ?? 0) > 0 && ($tage === null || $tage > 14) && ($seitBestaetigung === null || $seitBestaetigung > 10)) {
            $passend[] = self::ANZAHLUNG;
        }
        if ($offen && $tage !== null && $tage > 14 && $tage < 60) {
            $passend[] = self::ERINNERUNG;
        }
        if ($offen && $tage !== null && $tage < 22) {
            $passend[] = self::ZAHLUNG;
        }
        if ($offen && $anmeldung->mahnstufe >= 1) {
            $passend[] = self::MAHNUNG;
        }
        if ($anmeldung->stornierung) {
            $passend[] = self::STORNIERUNG;
        }
        if ($stand['gebuehren'] + $stand['stornogebuehren'] + $stand['bezahlt'] + $stand['storno_bezahlt'] != 0) {
            $passend[] = self::ZAHLUNGEN;
        }
        if ($aktiv) {
            $passend[] = self::FREIZEITTICKET;
        }
        $passend[] = self::UEBERSICHT;

        return $passend;
    }

    /** Passendes Schreiben nach dem Stand der Anmeldung */
    public static function vorschlag(Anmeldung $anmeldung): string
    {
        return match (true) {
            $anmeldung->stornierung => self::STORNIERUNG,
            $anmeldung->warteliste => self::WARTELISTE,
            $anmeldung->istMitarbeiter() => self::MITARBEITER,
            default => self::ANMELDUNG,
        };
    }
}

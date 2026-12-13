<?php

namespace App\Briefe;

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

    /** Schreiben an eine Person ohne Bezug zu einer Anmeldung (Datenschutz) */
    public const AUSSONDERUNG = 'aussonderung';

    public const AUSKUNFT = 'auskunft';

    /** Schlüssel => [Bezeichnung, Berichte in Munus 1, Bezeichnung mit Artikel für die Mail] */
    public const ALLE = [
        self::ANMELDUNG => ['Anmeldebestätigung', '203, 208–211', 'die Anmeldebestätigung'],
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

    /** Schreiben, denen das Formular der Einverständniserklärung immer beiliegt (sonst nur, wenn sie noch fehlt) */
    public const MIT_FORMULAR = [self::ELTERN_ANFORDERN, self::ELTERN_MAHNEN];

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

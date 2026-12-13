<?php

namespace App\Vorlagen;

use App\Briefe\Bestaetigung;
use App\Briefe\Schreiben;
use App\Buchhaltung\Ueberweisungen;
use App\Listen\Kontaktangaben;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Konto;
use App\Models\Person;
use App\Versand\Anschrift;
use App\Versand\Empfaengerauswahl;
use App\Versand\Fuehrungszeugnisanforderung;

/**
 * Werte der Platzhalter für Wordvorlagen und Formbriefe. Schreiben zu einer Anmeldung kennen
 * dieselben Platzhalter wie die Brieftexte und zusätzlich die Angaben des Freizeittickets.
 */
class Platzhalter
{
    /** Bezeichnungen für die Hilfe: Platzhalter => Bedeutung */
    public const PERSON = [
        'Anrede' => '„Lieber Max“, „Liebe Erika“ (ohne Komma)',
        'Vorname' => 'Rufname, sonst Vorname', 'Nachname' => '', 'Name' => 'Vor- und Nachname',
        'Anschrift' => 'mehrzeilig, wie auf dem Umschlag', 'Straße' => 'Straße und Hausnummer', 'PLZ' => '', 'Wohnort' => '',
        'Geburtsdatum' => '', 'Mailadresse' => '', 'Telefon' => '',
        'Kontoinhaber' => '', 'IBAN' => '', 'BIC' => '', 'Bank' => '',
        'Verband' => '', 'Verbandsanschrift' => 'einzeilig', 'Benutzer' => 'Name des angemeldeten Benutzers', 'Funktion' => 'des Benutzers',
        'Datum' => 'heute', 'Betreff' => 'nur beim Formbrief', 'Text' => 'nur beim Formbrief',
    ];

    public const ANMELDUNG = [
        'Freizeit' => '', 'Freizeitnummer' => '', 'Beginn' => '', 'Ende' => '', 'Zeitraum' => '', 'Ort' => 'Ort der Freizeit',
        'Anmeldenummer' => '', 'Anmeldedatum' => '', 'Teilnahme als' => 'Status der Anmeldung', 'Gruppe' => '', 'Gruppenleiter' => '',
        'Auswahl' => 'gewählte Zusatzoptionen', 'Bezahlt' => 'insgesamt bezahlt', 'Noch offen' => 'mit Fälligkeit',
        'Betrag' => 'offener Betrag', 'Zahlungsziel' => '', 'Verwendungszweck' => '', 'Hinweise' => 'Hinweise des Freizeittickets, mehrzeilig',
    ];

    /** @return array<string, string> */
    public static function person(Person $person, ?Benutzer $benutzer): array
    {
        $empfaenger = Empfaengerauswahl::person($person);
        $adresse = Anschrift::adresse($person);
        $konto = Ueberweisungen::kontoVon($person);
        $verband = Fuehrungszeugnisanforderung::verband();

        return [
            'Anrede' => $empfaenger->anrede(),
            'Vorname' => (string) $empfaenger->vorname,
            'Nachname' => (string) $person->nachname,
            'Name' => $empfaenger->name,
            'Anschrift' => implode("\n", [$empfaenger->name, ...($empfaenger->anschrift ?? [])]),
            'Straße' => (string) Kontaktangaben::strasseNr($adresse),
            'PLZ' => (string) $adresse?->plz,
            'Wohnort' => (string) $adresse?->ort,
            'Geburtsdatum' => (string) $person->geburtsdatum?->format('d.m.Y'),
            'Mailadresse' => (string) $empfaenger->email,
            'Telefon' => (string) Kontaktangaben::telefon(Kontaktangaben::rufnummer($person)),
            'Kontoinhaber' => $konto ? Ueberweisungen::kontoinhaber($konto, $person) : '',
            'IBAN' => (string) Konto::ibanFormatiert($konto?->iban),
            'BIC' => (string) $konto?->bic,
            'Bank' => (string) $konto?->bank,
            'Verband' => (string) $verband?->name,
            'Verbandsanschrift' => $verband ? Anschrift::einzeilig((string) $verband->name, $verband) : '',
            'Benutzer' => (string) $benutzer?->name(),
            'Funktion' => (string) $benutzer?->funktion,
            'Datum' => today()->format('d.m.Y'),
        ];
    }

    /** @return array<string, string> */
    public static function anmeldung(Anmeldung $anmeldung, ?Benutzer $benutzer): array
    {
        $brief = Bestaetigung::erstellen($anmeldung, Schreiben::FREIZEITTICKET, $benutzer);
        $ticket = Bestaetigung::ticket($anmeldung);
        $zeilen = collect($ticket['ticket'])->mapWithKeys(fn (array $z): array => [$z[0] => $z[1]]);

        return [
            ...self::person($anmeldung->person, $benutzer),
            ...array_map('strval', $brief->werte),
            'Zeitraum' => (string) $anmeldung->freizeit->zeitraum(),
            'Teilnahme als' => (string) $zeilen->get('Teilnahme als', ''),
            'Auswahl' => (string) $zeilen->get('Auswahl', ''),
            'Bezahlt' => (string) $zeilen->get('Insgesamt bezahlt', ''),
            'Noch offen' => (string) $zeilen->get('Noch offen', ''),
            'Hinweise' => implode("\n", $ticket['hinweise']),
        ];
    }
}

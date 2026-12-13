<?php

namespace App\Vorlagen;

use App\Buchhaltung\Ueberweisungen;
use App\Models\Konto;
use App\Models\Person;
use App\Versand\Anschrift;
use App\Versand\Empfaengerauswahl;
use App\Versand\Fuehrungszeugnisanforderung;
use Illuminate\Support\Str;

/**
 * Fahrtkostenabrechnung zum Ausfüllen (Munus 1: Wordvorlage „Verband Fahrtkostenabrechnung“):
 * Name, Anschrift und Bankverbindung sind eingetragen, Fahrten und Auslagen trägt die Person ein.
 */
class Fahrtkostenabrechnung
{
    public const KILOMETERSATZ = 0.30;

    public const ZEILEN = 9;

    public static function pdf(Person $person, ?string $anlass, float $kilometersatz = self::KILOMETERSATZ): string
    {
        $verband = Fuehrungszeugnisanforderung::verband();
        $empfaenger = Empfaengerauswahl::person($person);
        $konto = Ueberweisungen::kontoVon($person);

        return Pdf::aus('versand.fahrtkosten', [
            'verband' => $verband, 'verbandZeilen' => $verband ? Anschrift::zeilen($verband) : null,
            'name' => trim(($person->vorname ?? '').' '.$person->nachname), 'anschrift' => implode(', ', $empfaenger->anschrift ?? []),
            'kontoinhaber' => $konto ? Ueberweisungen::kontoinhaber($konto, $person) : null,
            'iban' => Konto::ibanFormatiert($konto?->iban), 'bank' => $konto?->bank,
            'anlass' => $anlass, 'satz' => number_format($kilometersatz, 2, ',', '.'), 'zeilen' => self::ZEILEN,
        ]);
    }

    public static function dateiname(Person $person): string
    {
        return Str::slug('Fahrtkostenabrechnung '.$person->vorname.' '.$person->nachname, '-', 'de').'.pdf';
    }
}

<?php

namespace App\Vorlagen;

use App\Models\Benutzer;
use App\Models\Konto;
use App\Models\Person;
use App\Qr\GiroCode;
use App\Qr\QrCode;
use App\Versand\Anschrift;
use App\Versand\Empfaengerauswahl;
use App\Versand\Fuehrungszeugnisanforderung;
use Illuminate\Support\Str;

/**
 * Formbrief des Verbands (Munus 1: „Bericht Formbrief Verband“ und die Wordvorlage „Verband
 * offizielles Schreiben“): Briefkopf, Anschrift, Betreff, Anrede, freier Text und Unterschrift,
 * auf Wunsch mit GiroCode für eine Zahlung an den Verband.
 */
class Formbrief
{
    /**
     * @param  array{betreff: string, anrede: string, text: string, gruss?: string|null, betrag?: float|string|null, zweck?: string|null}  $angaben
     */
    public static function pdf(Person $person, Benutzer $benutzer, array $angaben): string
    {
        $verband = Fuehrungszeugnisanforderung::verband();
        $empfaenger = Empfaengerauswahl::person($person);
        $betrag = filled($angaben['betrag'] ?? null) ? round((float) str_replace(',', '.', (string) $angaben['betrag']), 2) : null;
        $konto = Konto::standardkonto();
        $girocode = $betrag !== null && $konto ? GiroCode::fuerKonto($konto, $betrag, $angaben['zweck'] ?? null) : null;

        return Pdf::aus('versand.formbrief', [
            'verband' => $verband, 'verbandZeilen' => $verband ? Anschrift::zeilen($verband) : null,
            'name' => $empfaenger->name, 'personZeilen' => $empfaenger->anschrift,
            'betreff' => $angaben['betreff'], 'anrede' => $angaben['anrede'],
            'absaetze' => array_values(array_filter(array_map('trim', preg_split('/\n\s*\n/', str_replace("\r", '', $angaben['text'])) ?: []))),
            'gruss' => $angaben['gruss'] ?? 'Viele Grüße',
            'benutzer' => $benutzer, 'unterschrift' => Fuehrungszeugnisanforderung::unterschrift($benutzer),
            'girocode' => $girocode ? QrCode::datenUrl($girocode) : null, 'betrag' => $betrag, 'konto' => $girocode ? $konto : null,
            'zweck' => $angaben['zweck'] ?? null,
        ]);
    }

    public static function dateiname(Person $person, string $betreff): string
    {
        return Str::slug(Str::limit($betreff, 40, '').' '.$person->vorname.' '.$person->nachname, '-', 'de').'.pdf';
    }
}

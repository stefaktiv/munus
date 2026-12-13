<?php

namespace App\Listen;

use App\Online\Hochladen;
use App\Online\Listenanforderungen;

/**
 * Munus 1: Bericht 74 „Teilnehmerlistenanforderung“ für die Freizeitleitung: Links, mit denen
 * sie jederzeit eine aktuelle Liste anfordern kann, und die Anmeldelinks. Die Liste kommt beim
 * nächsten Abholen per Mail an die Freizeitleiter. Leer, solange die Freizeit nicht online ist.
 */
class Teilnehmerlistenanforderung extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 74;
    }

    public static function titel(): string
    {
        return 'Teilnehmerlistenanforderung';
    }

    public static function gruppe(): string
    {
        return 'weitere';
    }

    public function querformat(): bool
    {
        return false;
    }

    public function abschnitt(): ?string
    {
        return 'Bereich';
    }

    public function nummeriert(array $datensatz): bool
    {
        return false;
    }

    public function eckdaten(): array
    {
        return ['Hinweis' => 'Diese Übersicht ist für die Freizeitleitung bestimmt. Ein Klick auf einen Link fordert die Liste an; '
            .'sie kommt nach dem nächsten Abholen durch den Verband per Mail an die Freizeitleiter.'];
    }

    public function datensaetze(): array
    {
        $f = $this->freizeit;
        if (! Listenanforderungen::moeglich($f)) {
            return [];
        }
        $datensaetze = [];
        foreach (Listenanforderungen::LISTEN as $kuerzel => [$klasse, $bereich]) {
            $datensaetze[] = ['Bereich' => $bereich, 'Liste' => $klasse::titel(), 'Kürzel' => $kuerzel, 'Link' => Listenanforderungen::link($f, $kuerzel)];
        }
        $anmeldung = Hochladen::anmeldeadresse($f);
        if ($anmeldung !== null && blank($f->online_adresse_extern)) {
            $datensaetze[] = ['Bereich' => 'Anmeldelinks', 'Liste' => 'Anmeldung für Teilnehmer', 'Kürzel' => null, 'Link' => $anmeldung.'&qi=TLA'];
            $datensaetze[] = ['Bereich' => 'Anmeldelinks', 'Liste' => 'Anmeldung für Mitarbeiter', 'Kürzel' => null, 'Link' => $anmeldung.'&sp=ma&qi=TLA'];
        }

        return $datensaetze;
    }

    public function spalten(): array
    {
        return [
            new Spalte('Liste', 3600, 'Liste'),
            new Spalte('Link (anklicken oder in den Browser kopieren)', 7000, 'Link'),
        ];
    }
}

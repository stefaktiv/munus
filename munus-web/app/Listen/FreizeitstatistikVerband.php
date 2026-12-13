<?php

namespace App\Listen;

use App\Models\Anmeldung;
use App\Models\Postleitzahl;
use App\Models\Verband;

/**
 * Munus 1: Bericht 82 „Freizeitstatistik Verband (soweit zuordenbar)“: angemeldete Personen je
 * Verband. Zugeordnet wird über die Gemeinde der aktuellen Adresse und die Postleitzahlentabelle
 * (Spalte verband_id, Munus 1: PLZVorwahl.VER_ID); Personen ohne Zuordnung fehlen.
 */
class FreizeitstatistikVerband extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 82;
    }

    public static function titel(): string
    {
        return 'Freizeitstatistik Verband (soweit zuordenbar)';
    }

    public static function gruppe(): string
    {
        return 'statistik';
    }

    public function kopf(): string
    {
        return self::KOPF_SCHMAL;
    }

    public function querformat(): bool
    {
        return false;
    }

    public function datensaetze(): array
    {
        $verbaende = [];
        foreach ($this->alleAnmeldungen() as $anmeldung) {
            $schluessel = $this->personendaten($anmeldung)['Gemeindeschlüssel'];
            // Wie in Munus 1 der kleinste Verband, der der Gemeinde zugeordnet ist.
            $verband = $schluessel ? Postleitzahl::query()->where('kommune_schluessel', $schluessel)->whereNotNull('verband_id')->min('verband_id') : null;
            if ($verband === null) {
                continue;
            }
            $verbaende[$verband] ??= ['VER-ID' => (int) $verband, 'Verband' => null, 'Gesamt' => 0, 'Teilnehmer' => 0, 'Mitarbeiter' => 0, 'Begleitpersonen' => 0];
            $verbaende[$verband]['Gesamt']++;
            $verbaende[$verband][match (true) {
                $anmeldung->status >= Anmeldung::STATUS_MITARBEITER => 'Mitarbeiter',
                $anmeldung->status >= Anmeldung::STATUS_BEGLEITPERSON => 'Begleitpersonen',
                default => 'Teilnehmer',
            }]++;
        }
        $namen = Verband::withTrashed()->whereIn('id', array_keys($verbaende))->pluck('name', 'id');
        foreach ($verbaende as $id => $zeile) {
            $verbaende[$id]['Verband'] = $namen[$id] ?? null;
        }
        ksort($verbaende);

        return array_values($verbaende);
    }

    public function spalten(): array
    {
        return [
            new Spalte('VER-ID', 1185, 'VER-ID'),
            new Spalte('Verband', 4125, 'Verband'),
            new Spalte('Gesamt', 1245, 'Gesamt', 'rechts'),
            new Spalte('Teilnehmer', 1245, 'Teilnehmer', 'rechts'),
            new Spalte('Mitarbeiter', 1245, 'Mitarbeiter', 'rechts'),
            new Spalte('Begleitp.', 1275, 'Begleitpersonen', 'rechts'),
        ];
    }
}

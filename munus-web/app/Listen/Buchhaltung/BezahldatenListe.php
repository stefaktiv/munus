<?php

namespace App\Listen\Buchhaltung;

use App\Buchhaltung\Teilnehmerkonto;
use App\Listen\Freizeitliste;
use App\Listen\Spalte;
use App\Models\Anmeldung;
use App\Models\Freizeit;
use Illuminate\Support\Collection;

/**
 * Munus 1: Berichte 13 und 60 „Teilnehmerliste/Mitarbeiterliste mit Bezahldaten“ (Bericht
 * Teilnehmerliste bezahlte Beträge): fällige Gebühren mit Rabatten, Extrakosten und
 * Stornogebühren, bezahlter Betrag und Restbetrag; ohne Warteliste und Absagen (außer bei
 * abgesagter Freizeit), stornierte Anmeldungen in einem eigenen Abschnitt.
 */
abstract class BezahldatenListe extends Freizeitliste
{
    use MitBuchhaltung;

    abstract protected function mitarbeiter(): bool;

    public static function gruppe(): string
    {
        return 'buchhaltung';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname', 2106, 'Nachname'),
            new Spalte('Vorname', 1644, 'Vorname'),
            new Spalte('Geb.dat.', 1320, 'Geburtsdatum'),
            new Spalte('Rabatt', 800, 'Rabatt'),
            new Spalte('Storno', 800, 'Storno'),
            new Spalte('Fällige Gebühren', 1665, 'Fällige Gebühren', 'rechts'),
            new Spalte('Bezahlter Betrag', 1605, 'Bezahlter Betrag', 'rechts'),
            new Spalte('Restbetrag', 1400, 'Restbetrag', 'rechts'),
            new Spalte('Mahn-'."\n".'stufe', 700, 'Mahnstufe', 'rechts'),
            new Spalte('Angemahnt am', 1250, 'Angemahnt am'),
        ];
    }

    public function abschnitt(): ?string
    {
        return '_abschnitt';
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        $summen = ['faellig' => 0.0, 'bezahlt' => 0.0, 'offen' => 0.0];
        foreach ([false, true] as $storniert) {
            $teil = $this->sortieren($this->anmeldungenAuswahl()->filter(fn (Anmeldung $a): bool => (bool) $a->stornierung === $storniert)
                ->map(function (Anmeldung $a) use ($storniert): array {
                    $stand = Teilnehmerkonto::stand($a);
                    $faellig = $stand['gebuehren'] + $stand['rabatte'] + $stand['stornogebuehren'];
                    $bezahlt = $stand['bezahlt'] + $stand['storno_bezahlt'];

                    return [...$this->personendaten($a),
                        '_abschnitt' => $storniert ? 'Stornierte Anmeldungen' : 'Anmeldungen',
                        'Rabatt' => $stand['rabatte'] !== 0.0 ? 'ja' : null,
                        'Storno' => $a->stornierung ? 'ja' : null,
                        '_faellig' => $faellig, '_bezahlt' => $bezahlt, '_offen' => $stand['offen'],
                        'Fällige Gebühren' => self::euro($faellig),
                        'Bezahlter Betrag' => self::euro($bezahlt),
                        'Restbetrag' => self::euro($stand['offen']),
                        'Mahnstufe' => $a->mahnstufe > 0 ? (string) $a->mahnstufe : null,
                        'Angemahnt am' => $a->angemahnt_am?->format('d.m.Y'),
                    ];
                })->values()->all());
            foreach ($teil as $zeile) {
                $summen['faellig'] += $zeile['_faellig'];
                $summen['bezahlt'] += $zeile['_bezahlt'];
                $summen['offen'] += $zeile['_offen'];
            }
            $zeilen = [...$zeilen, ...$teil];
        }
        if ($zeilen !== []) {
            $zeilen[] = ['_fett' => true, '_abschnitt' => end($zeilen)['_abschnitt'], 'Nachname' => 'Summe',
                'Fällige Gebühren' => self::euro($summen['faellig']), 'Bezahlter Betrag' => self::euro($summen['bezahlt']),
                'Restbetrag' => self::euro($summen['offen'])];
        }

        return $zeilen;
    }

    /** @return Collection<int, Anmeldung> */
    private function anmeldungenAuswahl(): Collection
    {
        $abgesagt = $this->freizeit->status === Freizeit::STATUS_ABGESAGT;

        return $this->freizeit->anmeldungen()->where('warteliste', false)
            ->when(! $abgesagt, fn ($q) => $q->where('absage', false))
            ->when($this->mitarbeiter(), fn ($q) => $q->mitarbeiter(), fn ($q) => $q->teilnehmer())
            ->with(['person', 'ressourcen', 'freizeit'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null)->values();
    }
}

<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Spalte;
use App\Models\Buchung;
use Illuminate\Database\Eloquent\Builder;

/** Einzelbuchungen eines Jahres mit Summe; die Auswahl bestimmt query(). */
abstract class Buchungsliste extends Buchhaltungsliste
{
    /** Buchungen der Liste (ohne Zeitraum). @return Builder<Buchung> */
    abstract protected function abfrage(): Builder;

    /** Abschnitt je Buchung, z. B. das Konto. */
    protected function abschnittVon(Buchung $buchung): ?string
    {
        return null;
    }

    public function abschnitt(): ?string
    {
        return '_abschnitt';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Datum', 1100, 'Datum'),
            new Spalte('Buchungsart', 2600, 'Buchungsart'),
            new Spalte('Konto oder Freizeit', 2600, 'Konto oder Freizeit'),
            new Spalte('Text', 3800, 'Text'),
            new Spalte('Beleg', 1100, 'Beleg'),
            new Spalte('Betrag', 1400, 'Betrag', 'rechts'),
        ];
    }

    public function datensaetze(): array
    {
        $buchungen = $this->abfrage()->whereBetween('datum', [$this->beginn()->toDateString(), $this->ende()->toDateString()])
            ->with(['buchungsart', 'buchungskonto.kategorie', 'freizeit.kategorieEinnahmen', 'freizeit.kategorieAusgaben', 'person'])->orderBy('datum')->orderBy('id')->get();
        $zeilen = [];
        $summen = [];
        foreach ($buchungen as $b) {
            $abschnitt = $this->abschnittVon($b);
            $summen[$abschnitt ?? ''] = ($summen[$abschnitt ?? ''] ?? 0.0) + (float) $b->betrag;
            $zeilen[] = ['_abschnitt' => $abschnitt, '_betrag' => (float) $b->betrag, 'Buchung-ID' => $b->id, 'Datum' => $b->datum->format('d.m.Y'),
                'Buchungsart' => $b->buchungsart_id.' '.$b->buchungsart?->titel,
                'Konto oder Freizeit' => $b->buchungskonto ? $b->buchungskonto->kontonummer().' '.$b->buchungskonto->titel : $b->freizeit?->bezeichnung(),
                'Text' => trim(($b->text ?? '').($b->person ? ' ('.$b->person->vorname.' '.$b->person->nachname.')' : '')),
                'Beleg' => $b->beleg_fehlt ? 'fehlt' : $b->belegnummer,
                'Betrag' => self::euro($b->betrag)];
        }
        // nach Abschnitt sortiert, Summe am Ende jedes Abschnitts
        usort($zeilen, fn (array $a, array $b): int => strcmp((string) $a['_abschnitt'], (string) $b['_abschnitt']));
        $ergebnis = [];
        foreach ($zeilen as $i => $zeile) {
            $ergebnis[] = $zeile;
            $naechster = $zeilen[$i + 1]['_abschnitt'] ?? false;
            if ($naechster !== $zeile['_abschnitt'] && count($summen) > 1) {
                $ergebnis[] = ['_abschnitt' => $zeile['_abschnitt'], '_fett' => true, 'Buchungsart' => 'Summe', 'Betrag' => self::euro($summen[$zeile['_abschnitt'] ?? ''])];
            }
        }
        if ($ergebnis !== []) {
            $ergebnis[] = ['_abschnitt' => end($ergebnis)['_abschnitt'], '_fett' => true, 'Buchungsart' => 'Summe gesamt', 'Betrag' => self::euro(array_sum($summen))];
        }

        return $ergebnis;
    }
}

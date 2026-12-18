<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Spalte;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungskategorie;
use App\Models\Buchungskonto;
use App\Models\Freizeit;
use Illuminate\Support\Facades\DB;

/**
 * Munus 1: „Einnahmen-Überschuss-Rechnung EÜR“: Einnahmen, Ausgaben und Saldo eines Jahres je
 * Buchungskonto, nach Kategorien; Freizeiten erscheinen als Unterkonten ihrer Kategorien für
 * Einnahmen und Ausgaben (z. B. „80 00-17“).
 * Berücksichtigt werden Buchungsarten mit dem Merkmal EÜR; Konten und Kategorien außerhalb der
 * EÜR fehlen (sie zeigt die Liste „Buchungen außerhalb der EÜR“). Die Fassung mit Kostenrahmen stellt jedem Konto seinen Kostenrahmen gegenüber.
 */
class Euer extends Buchhaltungsliste
{
    public static function titel(): string
    {
        return 'Einnahmen-Überschuss-Rechnung';
    }

    public static function gruppe(): string
    {
        return 'euer';
    }

    protected function mitKostenrahmen(): bool
    {
        return false;
    }

    /** Nur die Konten außerhalb der EÜR (Munus 1: „EÜR ausgebuchter Beträge“) */
    protected function ausserhalb(): bool
    {
        return false;
    }

    public function querformat(): bool
    {
        return $this->mitKostenrahmen();
    }

    public function spalten(): array
    {
        return [
            new Spalte('Konto', 900, 'Konto'),
            new Spalte('Bezeichnung', 4200, 'Bezeichnung'),
            new Spalte('Einnahmen', 1500, 'Einnahmen', 'rechts'),
            new Spalte('Ausgaben', 1500, 'Ausgaben', 'rechts'),
            new Spalte('Saldo', 1500, 'Saldo', 'rechts'),
            ...($this->mitKostenrahmen() ? [
                new Spalte('Kostenrahmen', 1500, 'Kostenrahmen', 'rechts'),
                new Spalte('Abweichung', 1500, 'Abweichung', 'rechts'),
            ] : []),
        ];
    }

    public function abschnitt(): ?string
    {
        return '_abschnitt';
    }

    public function fussnote(): ?string
    {
        return 'Berücksichtigt sind alle Buchungen mit EÜR-Buchungsarten vom 01.01. bis 31.12.'.$this->jahr
            .'. Konten und Kategorien außerhalb der EÜR und Planwerte fehlen.';
    }

    /** Summen je Buchungskonto oder Freizeit: [schluessel => [einnahmen, ausgaben]] @return array<string, array{float, float}> */
    private function summen(string $spalte): array
    {
        return Buchung::query()->euer()->whereBetween('datum', [$this->beginn()->toDateString(), $this->ende()->toDateString()])
            ->whereNotNull($spalte)
            ->groupBy($spalte)
            ->select($spalte)
            ->selectRaw('sum(case when betrag > 0 then betrag else 0 end) as einnahmen, sum(case when betrag < 0 then betrag else 0 end) as ausgaben')
            ->toBase()->get()
            ->mapWithKeys(fn ($z): array => [(string) $z->{$spalte} => [(float) $z->einnahmen, (float) $z->ausgaben]])->all();
    }

    /** @return array<int, float> */
    private function kostenrahmen(): array
    {
        return Buchung::query()->where('buchungsart_id', Buchungsart::KOSTENRAHMEN)
            ->whereBetween('datum', [$this->beginn()->toDateString(), $this->ende()->toDateString()])->whereNotNull('buchungskonto_id')
            ->groupBy('buchungskonto_id')->select('buchungskonto_id', DB::raw('sum(betrag) as summe'))->toBase()->get()
            ->mapWithKeys(fn ($z): array => [(int) $z->buchungskonto_id => (float) $z->summe])->all();
    }

    /** @param  array{float, float}  $werte */
    private function zeile(string $abschnitt, ?string $konto, string $bezeichnung, array $werte, ?float $rahmen, bool $fett = false): array
    {
        $saldo = round($werte[0] + $werte[1], 2);

        return [
            '_abschnitt' => $abschnitt, '_fett' => $fett, '_saldo' => $saldo,
            'Konto' => $konto, 'Bezeichnung' => $bezeichnung,
            'Einnahmen' => self::euro($werte[0]), 'Ausgaben' => self::euro($werte[1]), 'Saldo' => self::euro($saldo),
            'Kostenrahmen' => $this->mitKostenrahmen() ? self::euro($rahmen) : null,
            'Abweichung' => $this->mitKostenrahmen() && $rahmen !== null ? self::euro($saldo - $rahmen) : null,
        ];
    }

    private static function freizeittext(Freizeit $freizeit): string
    {
        return trim($freizeit->bezeichnung().($freizeit->ort ? ' in '.$freizeit->ort : '').($freizeit->beginn ? ' '.$freizeit->beginn->format('Y') : ''));
    }

    public function datensaetze(): array
    {
        $konten = $this->summen('buchungskonto_id');
        $freizeiten = $this->ausserhalb() ? [] : $this->summen('freizeit_id');
        $rahmen = $this->mitKostenrahmen() ? $this->kostenrahmen() : [];
        $zeilen = [];
        $gesamt = [0.0, 0.0];
        $gesamtRahmen = 0.0;

        $liste = Freizeit::withTrashed()->whereKey(array_keys($freizeiten))->orderBy('beginn')
            ->with(['kategorieEinnahmen', 'kategorieAusgaben'])->get();
        $kategorien = Buchungskategorie::query()->orderBy('nummer')
            ->with(['konten' => fn ($q) => $q->orderBy('nummer')])->get();
        foreach ($kategorien as $kategorie) {
            $summe = [0.0, 0.0];
            $summeRahmen = null;
            foreach ($kategorie->konten as $konto) {
                /** @var Buchungskonto $konto */
                $konto->setRelation('kategorie', $kategorie);
                if ($konto->ausserhalbEuer() !== $this->ausserhalb()) {
                    continue;
                }
                $werte = $konten[(string) $konto->id] ?? null;
                $kr = $rahmen[$konto->id] ?? null;
                if ($werte === null && $kr === null) {
                    continue;
                }
                $werte ??= [0.0, 0.0];
                $zeilen[] = $this->zeile($kategorie->bezeichnung(), $konto->kontonummer(), $konto->titel, $werte, $kr);
                $summe = [$summe[0] + $werte[0], $summe[1] + $werte[1]];
                $summeRahmen = $kr !== null ? ($summeRahmen ?? 0.0) + $kr : $summeRahmen;
            }
            // Freizeiten als Unterkonten ihrer Kategorie: Einnahmen und Ausgaben getrennt (Munus 1: „80 00-17“)
            foreach ($liste as $freizeit) {
                foreach ([true, false] as $einnahmen) {
                    $id = $einnahmen ? $freizeit->buchungskategorie_einnahmen_id : $freizeit->buchungskategorie_ausgaben_id;
                    $wert = $freizeiten[(string) $freizeit->id][$einnahmen ? 0 : 1];
                    if ($id !== $kategorie->id || $wert == 0) {
                        continue;
                    }
                    $werte = $einnahmen ? [$wert, 0.0] : [0.0, $wert];
                    $zeilen[] = $this->zeile($kategorie->bezeichnung(), $freizeit->kontonummer($einnahmen), self::freizeittext($freizeit), $werte, null);
                    $summe = [$summe[0] + $werte[0], $summe[1] + $werte[1]];
                }
            }
            if ($summe !== [0.0, 0.0] || $summeRahmen !== null) {
                $zeilen[] = $this->zeile($kategorie->bezeichnung(), null, 'Summe '.$kategorie->titel, $summe, $summeRahmen, true);
                $gesamt = [$gesamt[0] + $summe[0], $gesamt[1] + $summe[1]];
                $gesamtRahmen += $summeRahmen ?? 0.0;
            }
        }

        // Ohne Kategorie bleiben Einnahmen oder Ausgaben einer Freizeit in einem eigenen Abschnitt.
        $ohne = 'Freizeiten ohne Buchungskategorie';
        $summe = [0.0, 0.0];
        foreach ($liste as $freizeit) {
            $werte = $freizeiten[(string) $freizeit->id];
            $werte = [$freizeit->buchungskategorie_einnahmen_id === null ? $werte[0] : 0.0,
                $freizeit->buchungskategorie_ausgaben_id === null ? $werte[1] : 0.0];
            if ($werte === [0.0, 0.0]) {
                continue;
            }
            $zeilen[] = $this->zeile($ohne, $freizeit->beginn?->format('Y'), self::freizeittext($freizeit), $werte, null);
            $summe = [$summe[0] + $werte[0], $summe[1] + $werte[1]];
        }
        if ($summe !== [0.0, 0.0]) {
            $zeilen[] = $this->zeile($ohne, null, 'Summe '.$ohne, $summe, null, true);
            $gesamt = [$gesamt[0] + $summe[0], $gesamt[1] + $summe[1]];
        }

        $zeilen[] = $this->zeile('Gesamt', null, ($this->ausserhalb() ? 'Summe außerhalb der EÜR ' : 'Ergebnis der EÜR ').$this->jahr, $gesamt, $this->mitKostenrahmen() ? $gesamtRahmen : null, true);

        return $zeilen;
    }
}

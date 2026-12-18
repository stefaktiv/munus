<?php

namespace App\Listen\Buchhaltung;

use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Buchhaltung\KalkulationRelationManager;
use App\Listen\Freizeitliste;
use App\Listen\Spalte;
use App\Models\Anmeldung;
use App\Models\Buchung;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;

/**
 * Munus 1: Bericht 71 „Finanzübersicht“ (Prod_Bericht_Freizeitlisten und
 * Prod_Aufruf_Freizeit_Finanzen_Eckdaten): Eckdaten der Teilnehmerkonten, Planwerte der
 * Kalkulation (je Person hochgerechnet) und die übrigen Buchungen der Freizeit, die nicht an
 * einer Anmeldung hängen. Ergebnis wie dort: Gebühren und Stornogebühren plus Planwerte.
 */
class Finanzuebersicht extends Freizeitliste
{
    use MitBuchhaltung;

    public static function nummer(): ?int
    {
        return 71;
    }

    public static function titel(): string
    {
        return 'Finanzübersicht';
    }

    public static function gruppe(): string
    {
        return 'buchhaltung';
    }

    public function querformat(): bool
    {
        return false;
    }

    public function spalten(): array
    {
        return [
            new Spalte('Datum', 1100, 'Datum'),
            new Spalte('Buchungsart', 2800, 'Buchungsart'),
            new Spalte('Text', 3400, 'Text'),
            new Spalte('Betrag', 1300, 'Betrag', 'rechts'),
            new Spalte('Anzahl', 800, 'Anzahl', 'rechts'),
            new Spalte('Gesamt', 1400, 'Gesamt', 'rechts'),
        ];
    }

    public function abschnitt(): ?string
    {
        return '_abschnitt';
    }

    /** @return array{gebuehren: float, regulaer: float, rabatte: float, bezahlt: float, storno: float, storno_bezahlt: float} */
    private function konten(): array
    {
        $summe = ['gebuehren' => 0.0, 'regulaer' => 0.0, 'rabatte' => 0.0, 'bezahlt' => 0.0, 'storno' => 0.0, 'storno_bezahlt' => 0.0];
        foreach ($this->freizeit->anmeldungen()->with('freizeit')->get() as $anmeldung) {
            $stand = Teilnehmerkonto::stand($anmeldung);
            $summe['regulaer'] += $stand['gebuehren'];
            $summe['rabatte'] += $stand['rabatte'];
            $summe['gebuehren'] += $stand['gebuehren'] + $stand['rabatte'];
            $summe['bezahlt'] += $stand['bezahlt'];
            $summe['storno'] += $stand['stornogebuehren'];
            $summe['storno_bezahlt'] += $stand['storno_bezahlt'];
        }

        return array_map(fn (float $w): float => round($w, 2), $summe);
    }

    /** @return array{plan: list<Buchung>, ist: list<Buchung>} */
    private function buchungen(): array
    {
        $alle = Buchung::query()->where('freizeit_id', $this->freizeit->id)->whereNull('anmeldung_id')
            ->whereHas('buchungsart', fn (Builder $a) => $a->where('bei_anmeldung', false))
            ->with('buchungsart')->orderBy('datum')->orderBy('id')->get();

        return [
            'plan' => $alle->filter(fn (Buchung $b): bool => (bool) $b->buchungsart->kostenvoranschlag)->values()->all(),
            'ist' => $alle->filter(fn (Buchung $b): bool => ! $b->buchungsart->kostenvoranschlag)->values()->all(),
        ];
    }

    /**
     * Eckdaten wie in Munus 1 (Prod_Aufruf_Freizeit_Finanzen_Eckdaten): Teilnehmerbeiträge und
     * Stornogebühren, sonstige Einnahmen und Ausgaben der Freizeit, Differenz; jeweils Soll und Ist.
     *
     * @return array{teilnehmer_soll: float, teilnehmer_ist: float, sonstige_soll: float, sonstige_ist: float, differenz_soll: float, differenz_ist: float}
     */
    public function eckdaten(): array
    {
        $k = $this->konten();
        $plan = round(KalkulationRelationManager::summen($this->freizeit)['plan'], 2);
        $ist = round(array_sum(array_map(fn (Buchung $b): float => (float) $b->betrag, $this->buchungen()['ist'])), 2);
        $teilnehmerSoll = round($k['gebuehren'] + $k['storno'], 2);
        $teilnehmerIst = round($k['bezahlt'] + $k['storno_bezahlt'], 2);

        return ['teilnehmer_soll' => $teilnehmerSoll, 'teilnehmer_ist' => $teilnehmerIst,
            'sonstige_soll' => $plan, 'sonstige_ist' => $ist,
            'differenz_soll' => round($teilnehmerSoll + $plan, 2), 'differenz_ist' => round($teilnehmerIst + $ist, 2)];
    }

    public function vortabellen(): array
    {
        $k = $this->konten();
        $plan = KalkulationRelationManager::summen($this->freizeit)['plan'];
        $ist = round(array_sum(array_map(fn (Buchung $b): float => (float) $b->betrag, $this->buchungen()['ist'])), 2);
        $anzahl = fn (int $zielgruppe): int => KalkulationRelationManager::anzahl($this->freizeit, $zielgruppe);

        return [
            ['titel' => 'Teilnehmerkonten', 'zeilen' => [
                ['Teilnehmer / Begleitpersonen / Mitarbeiter:', $anzahl(1).' / '.$anzahl(2).' / '.$anzahl(4)],
                ['Gebühren ohne Rabatte:', self::euro($k['regulaer'])],
                ['Gewährte Rabatte:', self::euro($k['rabatte'])],
                ['Gebühren gesamt:', self::euro($k['gebuehren'])],
                ['Davon bezahlt:', self::euro($k['bezahlt'])],
                ['Stornogebühren / bezahlt:', self::euro($k['storno']).' / '.self::euro($k['storno_bezahlt'])],
            ]],
            ['titel' => 'Ergebnis', 'zeilen' => [
                ['Planwerte der Kalkulation:', self::euro($plan)],
                ['Finanzübersicht (Gebühren, Stornogebühren und Planwerte):', self::euro($k['gebuehren'] + $k['storno'] + $plan)],
                ['Eingegangene Beträge abzüglich gebuchter Ausgaben:', self::euro($k['bezahlt'] + $k['storno_bezahlt'] + $ist)],
            ]],
        ];
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        foreach (['plan' => 'Kalkulation (Planwerte)', 'ist' => 'Gebuchte Einnahmen und Ausgaben'] as $teil => $titel) {
            $summe = 0.0;
            foreach ($this->buchungen()[$teil] as $b) {
                $jePerson = $teil === 'plan' && $b->buchungsart->je_anmeldung;
                $gesamt = $teil === 'plan' ? KalkulationRelationManager::gesamt($b, $this->freizeit) : (float) $b->betrag;
                $summe += $gesamt;
                $zeilen[] = ['_abschnitt' => $titel, 'Buchung-ID' => $b->id, 'Datum' => $b->datum->format('d.m.Y'),
                    'Buchungsart' => $b->buchungsart_id.' '.$b->buchungsart->titel, 'Text' => $b->text,
                    'Betrag' => self::euro($b->betrag),
                    'Anzahl' => $jePerson ? KalkulationRelationManager::anzahl($this->freizeit, (int) $b->buchungsart->zielgruppe) : null,
                    'Gesamt' => self::euro($gesamt)];
            }
            $zeilen[] = ['_abschnitt' => $titel, '_fett' => true, 'Buchungsart' => 'Summe', 'Gesamt' => self::euro($summe)];
        }

        return $zeilen;
    }

    /** Anmeldungen werden hier nicht einzeln aufgeführt. */
    protected function anmeldungen(): Collection
    {
        return collect();
    }
}

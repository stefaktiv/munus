<?php

namespace App\Listen;

use App\Models\Buchung;
use App\Models\Ressource;

/**
 * Munus 1: Bericht 79 „Freizeitoption“ und „Freizeit Ressourcenübersicht“: Plätze, Belegung und
 * freie Plätze der Gruppen und Auswahlmöglichkeiten, je Option ein Abschnitt mit Summe.
 */
class BelegungAuswahl extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 79;
    }

    public static function titel(): string
    {
        return 'Belegung der Gruppen und Auswahlmöglichkeiten';
    }

    public static function gruppe(): string
    {
        return 'weitere';
    }

    public function abschnitt(): ?string
    {
        return 'Option';
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        $abschnitte = [];
        $gruppen = $this->freizeit->gruppenliste()->get();
        if ($gruppen->isNotEmpty()) {
            $abschnitte['Gruppen'] = $gruppen;
        }
        foreach ($this->freizeit->optionen()->with('ressourcen')->get() as $option) {
            $abschnitte[$option->titel] = $option->ressourcen->sortBy('titel');
        }
        foreach ($abschnitte as $titel => $ressourcen) {
            $summe = array_fill_keys(['Max gesamt', 'Max männlich', 'Max weiblich', 'Belegt gesamt', 'Belegt männlich', 'Belegt weiblich'], 0);
            foreach ($ressourcen as $r) {
                /** @var Ressource $r */
                $b = $r->belegung();
                $zeile = [
                    'Option' => $titel, 'Ressource-ID' => $r->id, 'Titel' => $r->titel.($r->aktuell ? '' : ' (nicht mehr wählbar)'),
                    'Aufpreis' => (float) $r->aufpreis !== 0.0 ? Buchung::euro($r->aufpreis) : null,
                    'Max gesamt' => $r->max_gesamt, 'Max männlich' => $r->geschlecht_egal ? null : $r->max_maennlich,
                    'Max weiblich' => $r->geschlecht_egal ? null : $r->max_weiblich,
                    'Belegt gesamt' => $b['gesamt'], 'Belegt männlich' => $b['maennlich'], 'Belegt weiblich' => $b['weiblich'],
                    'Frei gesamt' => $r->max_gesamt ? max(0, $r->max_gesamt - $b['gesamt']) : null,
                    'Frei männlich' => ! $r->geschlecht_egal && $r->max_maennlich ? max(0, $r->max_maennlich - $b['maennlich']) : null,
                    'Frei weiblich' => ! $r->geschlecht_egal && $r->max_weiblich ? max(0, $r->max_weiblich - $b['weiblich']) : null,
                    'Nur männlich' => $r->nur_maennlich ? '✓' : null, 'Nur weiblich' => $r->nur_weiblich ? '✓' : null,
                ];
                foreach ($summe as $feld => $wert) {
                    $summe[$feld] = $wert + (int) $zeile[$feld];
                }
                $zeilen[] = $zeile;
            }
            $zeilen[] = ['_fett' => true, 'Option' => $titel, 'Titel' => 'Summe', ...$summe];
        }

        return $zeilen;
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Titel', 3600, 'Titel'),
            new Spalte('Aufpreis', 1100, 'Aufpreis', 'rechts'),
            new Spalte('Max ges.', 900, 'Max gesamt', 'rechts'),
            new Spalte('Max ♂', 800, 'Max männlich', 'rechts'),
            new Spalte('Max ♀', 800, 'Max weiblich', 'rechts'),
            new Spalte('Belegt ges.', 1000, 'Belegt gesamt', 'rechts'),
            new Spalte('Belegt ♂', 900, 'Belegt männlich', 'rechts'),
            new Spalte('Belegt ♀', 900, 'Belegt weiblich', 'rechts'),
            new Spalte('Frei ges.', 900, 'Frei gesamt', 'rechts'),
            new Spalte('Frei ♂', 800, 'Frei männlich', 'rechts'),
            new Spalte('Frei ♀', 800, 'Frei weiblich', 'rechts'),
            new Spalte('Nur ♂', 700, 'Nur männlich'),
            new Spalte('Nur ♀', 700, 'Nur weiblich'),
        ];
    }

    public function fussnote(): ?string
    {
        return 'Belegt: Anmeldungen, die weder abgesagt noch storniert sind (auch Warteliste und Mitarbeiter).';
    }
}

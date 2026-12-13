<?php

namespace App\Listen\Uebersicht;

use App\Listen\Spalte;
use App\Models\Freizeit;
use App\Models\Katalogwert;

/** Munus 1: Bericht 90 „Freizeiten Anmeldestand“: alle kommenden Freizeiten mit Plätzen und Belegung. */
class FreizeitenAnmeldestand extends Uebersichtsliste
{
    public static function nummer(): ?int
    {
        return 90;
    }

    public static function titel(): string
    {
        return 'Anmeldestand der kommenden Freizeiten';
    }

    public function untertitel(): ?string
    {
        return 'Beginn ab '.today()->format('d.m.Y');
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        foreach ($this->kuenftigeFreizeiten()->get() as $f) {
            $b = $f->belegung();
            $zeilen[] = [
                'Freizeit-ID' => $f->id, 'Titel' => $f->bezeichnung(), 'Ort' => $f->ort,
                'Land' => Katalogwert::klartext(Freizeit::KATALOG_LAND, $f->land), 'Beginn' => $f->beginn?->format('d.m.Y'),
                'TN max' => $f->teilnehmer_max, 'TN ist' => $b['teilnehmer'],
                'TN max männlich' => $f->geschlecht_egal ? null : $f->teilnehmer_max_maennlich, 'TN ist männlich' => $b['maennlich'],
                'TN max weiblich' => $f->geschlecht_egal ? null : $f->teilnehmer_max_weiblich, 'TN ist weiblich' => $b['weiblich'],
                'Warteliste' => $b['warteliste'], 'Mitarbeiter' => $b['mitarbeiter'],
            ];
        }
        if ($zeilen !== []) {
            $summe = fn (string $feld): int => array_sum(array_map(fn (array $z): int => (int) $z[$feld], $zeilen));
            $zeilen[] = ['_fett' => true, 'Titel' => 'Gesamtsumme', 'TN max' => $summe('TN max'), 'TN ist' => $summe('TN ist'),
                'TN max männlich' => $summe('TN max männlich'), 'TN ist männlich' => $summe('TN ist männlich'),
                'TN max weiblich' => $summe('TN max weiblich'), 'TN ist weiblich' => $summe('TN ist weiblich'),
                'Warteliste' => $summe('Warteliste'), 'Mitarbeiter' => $summe('Mitarbeiter')];
        }

        return $zeilen;
    }

    public function spalten(): array
    {
        return [
            new Spalte('ID', 700, 'Freizeit-ID', 'rechts'),
            new Spalte('Titel', 3600, 'Titel'),
            new Spalte('Ort', 1800, 'Ort'),
            new Spalte('Land', 1300, 'Land'),
            new Spalte('Beginn', 1150, 'Beginn'),
            new Spalte('TN max', 850, 'TN max', 'rechts'),
            new Spalte('TN ist', 850, 'TN ist', 'rechts'),
            new Spalte('max ♂', 800, 'TN max männlich', 'rechts'),
            new Spalte('ist ♂', 800, 'TN ist männlich', 'rechts'),
            new Spalte('max ♀', 800, 'TN max weiblich', 'rechts'),
            new Spalte('ist ♀', 800, 'TN ist weiblich', 'rechts'),
            new Spalte('Warteliste', 1000, 'Warteliste', 'rechts'),
            new Spalte('MA', 700, 'Mitarbeiter', 'rechts'),
        ];
    }

    public function fussnote(): ?string
    {
        return 'TN ist: Teilnehmer und Begleitpersonen auf festen Plätzen, ohne Warteliste, Absagen und Stornierungen.';
    }
}

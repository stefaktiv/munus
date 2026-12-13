<?php

namespace App\Listen\Uebersicht;

use App\Listen\Spalte;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Katalogwert;
use Illuminate\Database\Eloquent\Builder;

/** Munus 1: Bericht 91 „Freizeitenliste“ (Anmeldestand eines Jahres), wahlweise nur bestimmte Arten. */
class Freizeitenuebersicht extends Uebersichtsliste
{
    public static function nummer(): ?int
    {
        return 91;
    }

    public static function titel(): string
    {
        return 'Freizeitenliste eines Jahres';
    }

    public static function felder(): array
    {
        return ['jahr', 'arten'];
    }

    public static function pflichtfelder(): array
    {
        return ['jahr'];
    }

    /** @return Builder<Freizeit> */
    protected function auswahl(): Builder
    {
        return $this->freizeiten();
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        foreach ($this->auswahl()->get() as $f) {
            $zeilen[] = [
                'Freizeit-ID' => $f->id, 'Titel' => $f->bezeichnung(), 'Ort' => $f->ort,
                'Land' => Katalogwert::klartext(Freizeit::KATALOG_LAND, $f->land), 'Beginn' => $f->beginn?->format('d.m.Y'),
                'Ende' => $f->ende?->format('d.m.Y'), 'Alter von' => $f->alter_min ?: null, 'Alter bis' => $f->alter_max,
                'Preis' => $f->preis !== null ? Buchung::euro($f->preis) : null, 'Art' => Katalogwert::klartext(Freizeit::KATALOG_ART, $f->art),
                'Status' => Katalogwert::klartext(Freizeit::KATALOG_STATUS, $f->status),
                'TN max' => $f->teilnehmer_max, 'TN ist' => self::teilnehmerzahl($f),
            ];
        }
        if ($zeilen !== []) {
            $zeilen[] = ['_fett' => true, 'Titel' => 'Gesamtsumme', 'TN max' => array_sum(array_column($zeilen, 'TN max')),
                'TN ist' => array_sum(array_column($zeilen, 'TN ist'))];
        }

        return $zeilen;
    }

    public function spalten(): array
    {
        return [
            new Spalte('ID', 700, 'Freizeit-ID', 'rechts'),
            new Spalte('Titel', 3600, 'Titel'),
            new Spalte('Ort', 1800, 'Ort'),
            new Spalte('Land', 1200, 'Land'),
            new Spalte('Beginn', 1150, 'Beginn'),
            new Spalte('Alter von', 900, 'Alter von', 'rechts'),
            new Spalte('Alter bis', 900, 'Alter bis', 'rechts'),
            new Spalte('Preis', 1000, 'Preis', 'rechts'),
            new Spalte('Art', 1300, 'Art'),
            new Spalte('Status', 1200, 'Status'),
            new Spalte('TN max', 850, 'TN max', 'rechts'),
            new Spalte('TN ist', 850, 'TN ist', 'rechts'),
        ];
    }
}

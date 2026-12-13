<?php

namespace App\Listen\Buchhaltung;

use App\Buchhaltung\Teilnehmerkonto;
use App\Listen\Spalte;
use App\Models\Anmeldung;
use App\Models\Freizeit;

/** Prüfliste: Anmeldungen mit offenem Betrag oder Guthaben nach dem Ende einer Freizeit des Jahres. */
class OffeneTeilnehmerbetraege extends Buchhaltungsliste
{
    public static function titel(): string
    {
        return 'Offene Beträge nach Ende der Freizeit';
    }

    public static function gruppe(): string
    {
        return 'pruefung';
    }

    public function abschnitt(): ?string
    {
        return '_abschnitt';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname', 2200, 'Nachname'),
            new Spalte('Vorname', 1800, 'Vorname'),
            new Spalte('Stand', 1800, 'Stand'),
            new Spalte('Offen', 1400, 'Offen', 'rechts'),
        ];
    }

    public function fussnote(): ?string
    {
        return 'Ein negativer Betrag ist ein Guthaben des Teilnehmers.';
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        $freizeiten = Freizeit::query()->whereYear('ende', $this->jahr)->where('ende', '<', now())->orderBy('beginn')->get();
        foreach ($freizeiten as $freizeit) {
            $anmeldungen = Anmeldung::query()->with('person')->where('freizeit_id', $freizeit->id)
                ->select('anmeldungen.*')->selectRaw(Teilnehmerkonto::offenSql().' as offen_betrag')
                ->whereRaw(Teilnehmerkonto::offenSql().' <> 0')->get()
                ->sortBy(fn (Anmeldung $a): string => $a->person?->nachname.' '.$a->person?->vorname);
            foreach ($anmeldungen as $a) {
                $zeilen[] = ['_abschnitt' => $freizeit->bezeichnung(), 'Anmeldung-ID' => $a->id, 'Nachname' => $a->person?->nachname,
                    'Vorname' => $a->person?->vorname, 'Stand' => Anmeldung::STAENDE[$a->stand()][0], 'Offen' => self::euro($a->offen_betrag)];
            }
        }

        return $zeilen;
    }
}

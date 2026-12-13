<?php

namespace App\Listen;

use App\Models\Anmeldung;
use App\Models\Ressource;
use Illuminate\Support\Collection;

/**
 * Munus 1: Bericht 7 „Teilnehmerliste mit gewählten Zusatzoptionen“: je Option ein Abschnitt
 * mit allen Teilnehmern und Begleitpersonen, sortiert nach der gewählten Möglichkeit.
 */
class TeilnehmerlisteZusatzoptionen extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 7;
    }

    public static function titel(): string
    {
        return 'Teilnehmerliste mit gewählten Zusatzoptionen';
    }

    public function abschnitt(): ?string
    {
        return 'Option';
    }

    public function datensaetze(): array
    {
        $datensaetze = [];
        foreach ($this->anmeldungen() as $anmeldung) {
            $anmeldung->loadMissing('ressourcen.option');
            foreach ($anmeldung->ressourcen->whereNotNull('freizeitoption_id') as $ressource) {
                /** @var Ressource $ressource */
                $datensaetze[] = $this->personendaten($anmeldung) + [
                    'Option' => $ressource->option?->titel,
                    'Option-ID' => $ressource->freizeitoption_id,
                    'Auswahl' => $ressource->titel,
                ];
            }
        }

        return $this->sortieren($datensaetze, ['Option', 'Option-ID', 'Auswahl', 'Nachname', 'Vorname', 'Alter']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('BP*', 450, 'Begleitperson'),
            new Spalte('Nachname', 1920, 'Nachname'),
            new Spalte('Vorname', 1830, 'Vorname'),
            new Spalte('Alter', 780, 'Alter', 'rechts'),
            new Spalte('Geschlecht', 1320, 'Geschlecht'),
            new Spalte('Ausgewählte Zusatzoption', 8070, 'Auswahl'),
        ];
    }

    public function fussnote(): ?string
    {
        return '* BP: Begleitperson';
    }

    /** Teilnehmer und Begleitpersonen (Status 100 bis 299). */
    protected function anmeldungen(): Collection
    {
        return parent::anmeldungen()->filter(fn (Anmeldung $a): bool => $a->status < Anmeldung::STATUS_MITARBEITER)->values();
    }
}

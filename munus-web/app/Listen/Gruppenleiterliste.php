<?php

namespace App\Listen;

use App\Models\Person;
use App\Models\Ressource;

/** Munus 1: Bericht 8 „Liste der Gruppenleiter“: je Gruppe der Freizeit ihr Gruppenleiter. */
class Gruppenleiterliste extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 8;
    }

    public static function titel(): string
    {
        return 'Liste der Gruppenleiter';
    }

    public function datensaetze(): array
    {
        $datensaetze = [];
        $gruppen = $this->freizeit->gruppenliste()->where('aktuell', true)->whereNotNull('person_id')->with('person')->get();
        foreach ($gruppen as $gruppe) {
            /** @var Ressource $gruppe */
            $person = $gruppe->person;
            if (! $person instanceof Person) {
                continue;
            }
            $mail = $person->emailadressen()->wherePivot('inaktuell', false)->where('emailadressen.aktuell', true)
                ->reorder()->orderByDesc('emailadresse_inhaber.geaendert_am')->first();
            $datensaetze[] = [
                'Person-ID' => $person->id,
                'Nachname' => $person->nachname,
                'Vorname' => $person->vorname,
                'Geburtsdatum' => $person->geburtsdatum?->format('d.m.Y'),
                'Alter' => $this->freizeit->alterBeiBeginn($person),
                'Gruppen-ID' => $gruppe->id,
                'Gruppe' => $gruppe->titel,
                'E-Mail' => $mail?->adresse,
            ];
        }

        return $this->sortieren($datensaetze);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname', 2085, 'Nachname'),
            new Spalte('Vorname', 1830, 'Vorname'),
            new Spalte('Alter', 780, 'Alter', 'rechts'),
            new Spalte('Gr. ID', 855, 'Gruppen-ID', 'rechts'),
            new Spalte('Gruppe', 4125, 'Gruppe'),
            new Spalte('E-Mail-Adresse', 4695, 'E-Mail'),
        ];
    }
}

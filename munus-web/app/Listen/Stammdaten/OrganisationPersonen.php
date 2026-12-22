<?php

namespace App\Listen\Stammdaten;

use App\Listen\Spalte;
use App\Models\Katalogwert;
use App\Models\Organisation;
use App\Models\PersonOrganisation;

/** Munus 1: Bericht 180 „Personenliste der Organisation“ mit Art der Verbindung (Katalog 17). */
class OrganisationPersonen extends Stammdatenliste
{
    public static function fuer(): string
    {
        return Organisation::class;
    }

    public static function nummer(): ?int
    {
        return 180;
    }

    public static function titel(): string
    {
        return 'Personenliste der Organisation';
    }

    public function datensaetze(): array
    {
        $zeilen = PersonOrganisation::query()->where('organisation_id', $this->datensatz->getKey())->where('inaktuell', false)
            ->whereHas('person')->with('person')->get()
            ->map(fn (PersonOrganisation $z): array => self::personenangaben($z->person) + [
                'Art' => trim((Katalogwert::klartext(PersonOrganisation::KATALOG_ART, $z->art) ?? '').($z->zusatz ? ' – '.$z->zusatz : ''), ' –') ?: null,
            ])->values()->all();

        return self::sortiert($zeilen, ['Nachname', 'Vorname']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Name', 2500, 'Name'),
            new Spalte('Geb.-Datum', 1150, 'Geburtsdatum'),
            new Spalte('Straße, Nr.', 2400, 'Straße, Nr.'),
            new Spalte('PLZ, Ort', 2100, 'PLZ, Ort'),
            new Spalte('Telefon', 1800, 'Telefon'),
            new Spalte('E-Mail-Adresse', 2700, 'E-Mail'),
            new Spalte('Art / Funktion', 2300, 'Art'),
        ];
    }
}

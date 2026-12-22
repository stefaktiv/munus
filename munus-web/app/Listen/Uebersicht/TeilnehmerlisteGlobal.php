<?php

namespace App\Listen\Uebersicht;

use App\Listen\Kontaktangaben;
use App\Listen\Spalte;
use App\Models\Anmeldung;
use App\Models\Katalogwert;
use App\Models\Person;

/**
 * Munus 1: Bericht 94 „Teilnehmerliste Global“: alle Personen der Freizeiten, deren Titel einen
 * Suchbegriff enthält (mindestens drei Zeichen, * als Platzhalter), wahlweise mit Zeitraum und
 * Status der Anmeldung. Jede Person steht einmal in der Liste, mit ihren Freizeiten.
 */
class TeilnehmerlisteGlobal extends Uebersichtsliste
{
    public static function nummer(): ?int
    {
        return 94;
    }

    public static function titel(): string
    {
        return 'Teilnehmerliste über mehrere Freizeiten';
    }

    public static function felder(): array
    {
        return ['titel', 'von', 'bis', 'status'];
    }

    public static function pflichtfelder(): array
    {
        return ['titel'];
    }

    public function vertraulich(): bool
    {
        return true;
    }

    public function datensaetze(): array
    {
        $suche = str_replace('*', '%', trim((string) ($this->angaben['titel'] ?? '')));
        if (mb_strlen(str_replace('%', '', $suche)) < 3) {
            return [];
        }
        $status = (int) ($this->angaben['status'] ?? 0);
        $freizeiten = $this->freizeiten()->where('titel', 'like', '%'.$suche.'%')->pluck('id');
        $anmeldungen = Anmeldung::query()->whereIn('freizeit_id', $freizeiten)->angemeldet()
            ->when($status > 0, fn ($q) => $q->where('status', $status))
            ->with(['person', 'freizeit'])->get()->filter(fn (Anmeldung $a): bool => $a->person !== null && $a->person->anonymisiert_am === null);

        $zeilen = [];
        foreach ($anmeldungen->groupBy('person_id') as $gruppe) {
            $person = $gruppe->first()->person;
            $adresse = Kontaktangaben::adresse($person);
            $geschlecht = Katalogwert::klartext(Person::KATALOG_GESCHLECHT, $person->geschlecht);
            $zeilen[] = [
                'Person-ID' => $person->id, 'Nachname' => $person->nachname, 'Vorname' => $person->vorname,
                'Name' => $person->nachname.', '.$person->vorname,
                'Geburtsdatum' => $person->geburtsdatum?->format('d.m.Y'),
                'G' => $geschlecht !== null ? mb_strtoupper(mb_substr($geschlecht, 0, 1)) : null,
                'Straße, Nr.' => Kontaktangaben::strasseNr($adresse), 'PLZ, Ort' => Kontaktangaben::plzOrt($adresse),
                'Telefon' => Kontaktangaben::telefon(Kontaktangaben::rufnummer($person)),
                'E-Mail' => Kontaktangaben::mail($person)?->adresse,
                'Freizeiten' => $gruppe->sortBy(fn (Anmeldung $a) => $a->freizeit->beginn)
                    ->map(fn (Anmeldung $a): string => $a->freizeit->titel.($a->freizeit->beginn ? ' '.$a->freizeit->beginn->year : ''))->implode(', '),
            ];
        }
        $sortierung = new \Collator('de_DE');
        usort($zeilen, fn (array $a, array $b): int => $sortierung->compare($a['Name'], $b['Name']));

        return $zeilen;
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname, Vorname', 2500, 'Name'),
            new Spalte('Geb.dat.', 1150, 'Geburtsdatum'),
            new Spalte('G', 350, 'G'),
            new Spalte('Straße, Nr.', 2200, 'Straße, Nr.'),
            new Spalte('PLZ, Ort', 2000, 'PLZ, Ort'),
            new Spalte('Rufnummer', 1800, 'Telefon'),
            new Spalte('E-Mail-Adresse', 2800, 'E-Mail'),
            new Spalte('Freizeiten', 2600, 'Freizeiten'),
        ];
    }
}

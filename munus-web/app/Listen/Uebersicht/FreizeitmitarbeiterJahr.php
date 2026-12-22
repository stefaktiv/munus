<?php

namespace App\Listen\Uebersicht;

use App\Listen\Kontaktangaben;
use App\Listen\Spalte;
use App\Models\Anmeldung;
use App\Models\Katalogwert;
use Illuminate\Database\Eloquent\Builder;

/**
 * Munus 1: Bericht 92 „Freizeitmitarbeiter des Jahres“: Mitarbeiter aller Freizeiten eines
 * Jahres, wahlweise nur bestimmte Arten und Aufgaben (Munus 1: Leiter, Kasse, Küche, Material).
 */
class FreizeitmitarbeiterJahr extends Uebersichtsliste
{
    public static function nummer(): ?int
    {
        return 92;
    }

    public static function titel(): string
    {
        return 'Mitarbeiter aller Freizeiten eines Jahres';
    }

    public static function felder(): array
    {
        return ['jahr', 'arten', 'aufgaben'];
    }

    public static function pflichtfelder(): array
    {
        return ['jahr'];
    }

    public function untertitel(): ?string
    {
        $aufgaben = array_filter(array_map(fn (int $a): ?string => Katalogwert::klartext(Anmeldung::KATALOG_AUFGABE, $a), $this->aufgaben()));

        return trim(parent::untertitel().($aufgaben ? ' · Aufgaben: '.implode(', ', $aufgaben) : ''), ' ·') ?: null;
    }

    public function datensaetze(): array
    {
        $freizeiten = $this->freizeiten()->pluck('id');
        $anmeldungen = Anmeldung::query()->whereIn('freizeit_id', $freizeiten)->angemeldet()->mitarbeiter()
            ->with(['person', 'freizeit'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null && ($this->aufgaben() === []
                || array_intersect($this->aufgaben(), array_map('intval', $a->aufgaben ?? [])) !== []));

        $zeilen = $anmeldungen->map(fn (Anmeldung $a): array => [
            'Anmeldung-ID' => $a->id, 'Person-ID' => $a->person_id,
            'Nachname' => $a->person->nachname, 'Vorname' => $a->person->vorname,
            'Telefon' => Kontaktangaben::telefon(Kontaktangaben::rufnummer($a->person)),
            'E-Mail' => Kontaktangaben::mail($a->person)?->adresse,
            'Freizeit' => $a->freizeit->bezeichnung().($a->freizeit->ort ? ' / '.$a->freizeit->ort : ''),
            'Beginn' => $a->freizeit->beginn?->format('d.m.Y'), '_beginn' => $a->freizeit->beginn?->timestamp ?? 0,
            'Aufgaben' => implode(', ', $a->aufgabentexte()) ?: null,
        ])->sortBy([['Nachname', 'asc'], ['Vorname', 'asc'], ['_beginn', 'asc']])->values()->all();

        return $zeilen;
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname', 1800, 'Nachname'),
            new Spalte('Vorname', 1500, 'Vorname'),
            new Spalte('Telefon', 1900, 'Telefon'),
            new Spalte('E-Mail-Adresse', 3000, 'E-Mail'),
            new Spalte('Titel / Ort der Freizeit', 3800, 'Freizeit'),
            new Spalte('Beginn', 1150, 'Beginn'),
            new Spalte('Aufgaben', 2300, 'Aufgaben'),
        ];
    }

    protected function freizeiten(): Builder
    {
        return parent::freizeiten()->whereNull('freizeiten.geloescht_am');
    }
}

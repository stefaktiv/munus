<?php

namespace App\Listen;

use App\Models\Anmeldung;
use App\Models\Person;
use Illuminate\Support\Collection;

/**
 * Munus 1: Bericht 9 „Teilnehmerliste Gruppenanmeldung“: alle Personen, die einer Gruppe der
 * Freizeit zugeordnet sind, mit Kennzeichen für Gruppenleiter und Begleitpersonen.
 */
class TeilnehmerlisteGruppenanmeldung extends Freizeitliste
{
    public static function nummer(): ?int
    {
        return 9;
    }

    public static function titel(): string
    {
        return 'Teilnehmerliste Gruppenanmeldung';
    }

    /** Alle gültigen Anmeldungen mit Gruppe, gleich welcher Status. */
    protected function anmeldungen(): Collection
    {
        return $this->freizeit->anmeldungen()->angemeldet()->with(['person', 'ressourcen'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null && $this->personendaten($a)['Gruppen-ID'] !== null)->values();
    }

    public function datensaetze(): array
    {
        $leiter = $this->freizeit->gruppenliste()->whereNotNull('person_id')->pluck('person_id')->all();

        return array_map(fn (array $d): array => $d + [
            'GL' => in_array($d['Person-ID'], $leiter, true) ? 'GL' : null,
            'BP' => $d['Begleitperson'] ? 'BP' : null,
        ], parent::datensaetze());
    }

    public function eckdaten(): array
    {
        $anmeldungen = $this->anmeldungen();

        return [
            'Gruppenmitglieder' => $anmeldungen->count(),
            'Begleitpersonen' => $anmeldungen->where('status', Anmeldung::STATUS_BEGLEITPERSON)->count(),
            'Männlich' => $anmeldungen->filter(fn (Anmeldung $a): bool => $a->person->geschlecht === Person::GESCHLECHT_MAENNLICH)->count(),
            'Weiblich' => $anmeldungen->filter(fn (Anmeldung $a): bool => $a->person->geschlecht === Person::GESCHLECHT_WEIBLICH)->count(),
        ];
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('GL*', 465, 'GL'),
            new Spalte('BP**', 510, 'BP'),
            new Spalte('Nachname', 2085, 'Nachname'),
            new Spalte('Vorname', 1830, 'Vorname'),
            new Spalte('Geb.dat.', 1245, 'Geburtsdatum'),
            new Spalte('Anmeldedatum', 1530, 'Anmeldedatum'),
            new Spalte('Gr. ID', 855, 'Gruppen-ID', 'rechts'),
            new Spalte('Gruppe', 3690, 'Gruppe'),
            new Spalte('Offene Restzahlung', 1905, 'Offener Betrag', 'rechts'),
        ];
    }

    public function fussnote(): ?string
    {
        return '* GL: Gruppenleiter · ** BP: Begleitperson';
    }
}

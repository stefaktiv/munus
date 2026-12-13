<?php

namespace App\Listen;

use App\Models\Anmeldung;
use App\Models\Person;
use Illuminate\Support\Collection;

/**
 * Munus 1: Bericht 77 „Freizeitstatistik“: Teilnehmer- und Mitarbeiterzahlen, Entwicklung der
 * Anmeldungen in den Wochen vor Beginn und Altersverteilung. Teilnehmerzahlen mit
 * Begleitpersonen, Alter ohne Begleitpersonen (wie in Munus 1).
 */
class Freizeitstatistik extends Freizeitliste
{
    /** Wochen vor Beginn wie im Bericht von Munus 1. */
    public const WOCHEN = [20, 16, 12, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0];

    public static function nummer(): ?int
    {
        return 77;
    }

    public static function titel(): string
    {
        return 'Freizeitstatistik';
    }

    public static function gruppe(): string
    {
        return 'statistik';
    }

    public function kopf(): string
    {
        return self::KOPF_SCHMAL;
    }

    public function querformat(): bool
    {
        return false;
    }

    /** Alter der Teilnehmer ohne Begleitpersonen. */
    public function datensaetze(): array
    {
        $alter = $this->ohneBegleitpersonen()->map(fn (Anmeldung $a): ?int => $this->freizeit->alterBeiBeginn($a->person))
            ->filter(fn (?int $a): bool => $a !== null)->countBy()->sortKeys();

        return $alter->map(fn (int $anzahl, int $jahre): array => ['Alter' => $jahre, 'Anzahl' => $anzahl])->values()->all();
    }

    public function spalten(): array
    {
        return [
            new Spalte('Alter der Teilnehmer', 2730, 'Alter', 'rechts'),
            new Spalte('Anzahl Teilnehmer', 2325, 'Anzahl', 'rechts'),
        ];
    }

    public function vortabellen(): array
    {
        $teilnehmer = $this->anmeldungen();
        $mitarbeiter = $this->mitarbeiteranmeldungen();
        $geschlecht = fn (Collection $a, int $g): int => $a->filter(fn (Anmeldung $x): bool => (int) $x->person->geschlecht === $g)->count();
        $alter = $this->ohneBegleitpersonen()->map(fn (Anmeldung $a): ?int => $this->freizeit->alterBeiBeginn($a->person))->filter(fn (?int $a): bool => $a !== null);
        $durchschnitt = $alter->isEmpty() ? '' : number_format($alter->avg(), 2, ',', '');

        $beginn = $this->freizeit->beginn?->copy()->startOfDay();
        $wochen = array_map(fn (int $w): int => $w === 0 || $beginn === null ? $teilnehmer->count()
            : $teilnehmer->filter(fn (Anmeldung $a): bool => $a->angemeldet_am !== null && $a->angemeldet_am->lt($beginn->copy()->subDays(7 * $w)))->count(),
            self::WOCHEN);

        return [
            ['titel' => 'Teilnehmer und Mitarbeiter', 'zeilen' => [
                ['Teilnehmerzahl:', $teilnehmer->count(), '(mit Begleitpersonen)', 'Mitarbeiterzahl:', $mitarbeiter->count()],
                ['Darunter männlich:', $geschlecht($teilnehmer, Person::GESCHLECHT_MAENNLICH), '', 'Darunter männlich:', $geschlecht($mitarbeiter, Person::GESCHLECHT_MAENNLICH)],
                ['Darunter weiblich:', $geschlecht($teilnehmer, Person::GESCHLECHT_WEIBLICH), '', 'Darunter weiblich:', $geschlecht($mitarbeiter, Person::GESCHLECHT_WEIBLICH)],
                ['Altersdurchschnitt:', $durchschnitt, '(ohne Begleitpersonen)', '', ''],
            ]],
            ['titel' => 'Entwicklung der Teilnehmerzahlen - Wochen vor Freizeitbeginn', 'zeilen' => [
                ['Wochen v. FZ:', ...self::WOCHEN],
                ['Teilnehmer:', ...$wochen],
            ]],
        ];
    }

    /** @return Collection<int, Anmeldung> */
    private function ohneBegleitpersonen(): Collection
    {
        return $this->anmeldungen()->filter(fn (Anmeldung $a): bool => $a->status < Anmeldung::STATUS_BEGLEITPERSON)->values();
    }
}

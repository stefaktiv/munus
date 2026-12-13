<?php

namespace App\Listen\Uebersicht;

use App\Buchhaltung\Teilnehmerkonto;
use App\Listen\Buchhaltung\MitBuchhaltung;
use App\Listen\Spalte;
use App\Models\Anmeldung;

/**
 * Munus 1: Bericht 250 „Übersicht bezahlte Beträge“: Teilnehmerkonten aller Anmeldungen der
 * kommenden Freizeiten, je Freizeit mit Summe. Nur mit einem Buchhaltungsrecht.
 */
class BezahlteBetraege extends Uebersichtsliste
{
    use MitBuchhaltung;

    public static function nummer(): ?int
    {
        return 250;
    }

    public static function titel(): string
    {
        return 'Bezahlte und offene Beträge der kommenden Freizeiten';
    }

    public function untertitel(): ?string
    {
        return 'Beginn ab '.today()->format('d.m.Y');
    }

    public function abschnitt(): ?string
    {
        return 'Freizeit';
    }

    public function vertraulich(): bool
    {
        return true;
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        foreach ($this->kuenftigeFreizeiten()->get() as $f) {
            $abschnitt = $f->bezeichnung().($f->zeitraum() ? ' ('.$f->zeitraum().')' : '');
            $summe = ['gebuehren' => 0.0, 'rabatte' => 0.0, 'bezahlt' => 0.0, 'offen' => 0.0];
            $anmeldungen = $f->anmeldungen()->gueltig()->with(['person', 'freizeit'])->get()
                ->filter(fn (Anmeldung $a): bool => $a->person !== null)
                ->sortBy(fn (Anmeldung $a): string => mb_strtolower($a->person->nachname.' '.$a->person->vorname));
            foreach ($anmeldungen as $a) {
                $stand = Teilnehmerkonto::stand($a);
                $zeilen[] = [
                    'Freizeit' => $abschnitt, 'Anmeldung-ID' => $a->id, 'Nachname' => $a->person->nachname, 'Vorname' => $a->person->vorname,
                    'Geburtsdatum' => $a->person->geburtsdatum?->format('d.m.Y'),
                    'Gebühren' => self::euro($stand['gebuehren'] + $stand['stornogebuehren']), 'Rabatt' => self::euro($stand['rabatte']),
                    'Bezahlt' => self::euro($stand['bezahlt'] + $stand['storno_bezahlt']), 'Restbetrag' => self::euro($stand['offen']),
                    'Anzahlung offen' => self::euro($stand['anzahlung_offen']),
                ];
                $summe['gebuehren'] += $stand['gebuehren'] + $stand['stornogebuehren'];
                $summe['rabatte'] += $stand['rabatte'];
                $summe['bezahlt'] += $stand['bezahlt'] + $stand['storno_bezahlt'];
                $summe['offen'] += $stand['offen'];
            }
            if ($anmeldungen->isNotEmpty()) {
                $zeilen[] = ['_fett' => true, 'Freizeit' => $abschnitt, 'Nachname' => 'Summe', 'Gebühren' => self::euro($summe['gebuehren']),
                    'Rabatt' => self::euro($summe['rabatte']), 'Bezahlt' => self::euro($summe['bezahlt']), 'Restbetrag' => self::euro($summe['offen'])];
            }
        }

        return $zeilen;
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname', 2200, 'Nachname'),
            new Spalte('Vorname', 1800, 'Vorname'),
            new Spalte('Geb.dat.', 1150, 'Geburtsdatum'),
            new Spalte('Fällige Gebühren', 1600, 'Gebühren', 'rechts'),
            new Spalte('Rabatt', 1300, 'Rabatt', 'rechts'),
            new Spalte('Bezahlt', 1500, 'Bezahlt', 'rechts'),
            new Spalte('Restbetrag', 1500, 'Restbetrag', 'rechts'),
            new Spalte('Anzahlung offen', 1600, 'Anzahlung offen', 'rechts'),
        ];
    }
}

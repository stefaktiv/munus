<?php

namespace App\Listen\Stammdaten;

use App\Listen\Kontaktangaben;
use App\Listen\Spalte;
use App\Models\Adresse;
use App\Models\Emailadresse;
use App\Models\Katalogwert;
use App\Models\Konto;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\PersonOrganisation;
use App\Models\PersonVerband;
use App\Models\Rufnummer;

/**
 * Munus 1: Bericht 300 „Übersichtsblatt der Person“: Stammdaten, aktuelle Kontaktdaten,
 * Gemeinden, Verbände, Organisationen und Konten. Religion und Krankheiten stehen nicht darauf.
 */
class PersonUebersicht extends Stammdatenliste
{
    public static function fuer(): string
    {
        return Person::class;
    }

    public static function nummer(): ?int
    {
        return 300;
    }

    public static function titel(): string
    {
        return 'Übersichtsblatt der Person';
    }

    public function querformat(): bool
    {
        return false;
    }

    public function vertraulich(): bool
    {
        return true;
    }

    public function abschnitt(): ?string
    {
        return 'Bereich';
    }

    public function nummeriert(array $datensatz): bool
    {
        return false;
    }

    public function protokolleintrag(string $format): ?array
    {
        return ['tabelle' => 'personen', 'datensatz_id' => $this->datensatz->getKey(), 'hinweis' => static::titel().' ('.$format.')'];
    }

    public function datensaetze(): array
    {
        /** @var Person $p */
        $p = $this->datensatz;
        $zeilen = [];
        $zeile = function (string $bereich, string $angabe, ?string $wert) use (&$zeilen): void {
            if (filled($wert)) {
                $zeilen[] = ['Bereich' => $bereich, 'Angabe' => $angabe, 'Wert' => $wert];
            }
        };

        $zeile('Person', 'Name', trim(($p->vorname ?? '').' '.$p->nachname));
        $zeile('Person', 'Rufname', $p->rufname);
        $zeile('Person', 'Geburtsname', $p->geburtsname);
        $zeile('Person', 'Geburtsdatum', $p->geburtsdatum ? $p->geburtsdatum->format('d.m.Y').' ('.$p->alter().' Jahre)' : null);
        $zeile('Person', 'Geburtsort', trim(($p->geburtsort ?? '').' '.(($l = Katalogwert::klartext(Person::KATALOG_LAND, $p->geburtsland)) ? '('.$l.')' : '')));
        $zeile('Person', 'Geschlecht', Katalogwert::klartext(Person::KATALOG_GESCHLECHT, $p->geschlecht));
        $zeile('Person', 'Person-ID', (string) $p->id);

        foreach ($p->adressen()->wherePivot('inaktuell', false)->where('adressen.aktuell', true)->get() as $a) {
            /** @var Adresse $a */
            $zeile('Kontakt', 'Adresse', trim(Kontaktangaben::strasseNr($a).', '.Kontaktangaben::plzOrt($a), ', '));
        }
        foreach ($p->rufnummern()->wherePivot('inaktuell', false)->where('rufnummern.aktuell', true)->get() as $r) {
            /** @var Rufnummer $r */
            $zeile('Kontakt', $r->arten() ? implode(', ', array_map('ucfirst', $r->arten())) : 'Telefon', $r->bezeichnung());
        }
        foreach ($p->emailadressen()->wherePivot('inaktuell', false)->where('emailadressen.aktuell', true)->get() as $m) {
            /** @var Emailadresse $m */
            $zeile('Kontakt', 'E-Mail-Adresse', $m->adresse);
        }

        foreach (PersonGemeinde::query()->where('person_id', $p->id)->where('inaktuell', false)->with(['gemeinde', 'aufgaben'])->get() as $g) {
            $aufgaben = $g->aufgaben->filter(fn ($a): bool => ! $a->inaktuell && ($a->ende === null || $a->ende->gte(today())))
                ->map->bezeichnung()->implode(', ');
            $zeile('Gemeinden', $g->gemeinde?->bezeichnung() ?? '?', implode(', ', array_filter([...$g->arten(), $aufgaben])) ?: '–');
        }
        foreach (PersonVerband::query()->where('person_id', $p->id)->where('inaktuell', false)->with('verband')->get() as $v) {
            $zeile('Verbände', $v->verband?->name ?? '?', implode(', ', array_filter([
                Katalogwert::klartext(PersonVerband::KATALOG_FUNKTION, $v->funktion),
                Katalogwert::klartext(PersonVerband::KATALOG_ARBEITSBEREICH, $v->arbeitsbereich),
                $v->vorstand ? 'Vorstand' : null, $v->hauptamtlich ? 'hauptamtlich' : null,
            ])) ?: '–');
        }
        foreach (PersonOrganisation::query()->where('person_id', $p->id)->where('inaktuell', false)->with('organisation')->get() as $o) {
            $zeile('Organisationen', $o->organisation?->name ?? '?',
                trim((Katalogwert::klartext(PersonOrganisation::KATALOG_ART, $o->art) ?? '').($o->zusatz ? ' – '.$o->zusatz : ''), ' –') ?: '–');
        }
        foreach ($p->konten()->wherePivot('inaktuell', false)->where('konten.aktuell', true)->get() as $k) {
            /** @var Konto $k */
            $zeile('Konten', 'Konto', $k->bezeichnung());
        }

        return $zeilen;
    }

    public function spalten(): array
    {
        return [
            new Spalte('Angabe', 3200, 'Angabe'),
            new Spalte('Wert', 7000, 'Wert'),
        ];
    }
}

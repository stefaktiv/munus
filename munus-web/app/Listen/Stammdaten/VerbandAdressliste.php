<?php

namespace App\Listen\Stammdaten;

use App\Listen\Spalte;
use App\Models\Katalogwert;
use App\Models\PersonGemeinde;
use App\Models\PersonVerband;
use App\Models\Verband;

/**
 * Munus 1: Berichte 150–158 „Adresslisten des Verbands“ (Prozedur Prod_Bericht_VER_Listen):
 * Vorstand, Ehrenamtliche (weder Vorstand noch hauptamtlich), Hauptamtliche, alle nach
 * Funktion oder nach Arbeitsbereich. Nur aktuelle Zuordnungen.
 */
class VerbandAdressliste extends Stammdatenliste
{
    public const VARIANTEN = [
        'vorstand' => 'Vorstand',
        'ehrenamtlich' => 'Ehrenamtliche (ohne Vorstand)',
        'hauptamtlich' => 'Hauptamtliche',
        'funktion' => 'Alle nach Funktion',
        'arbeitsbereich' => 'Alle nach Arbeitsbereich',
    ];

    public static function fuer(): string
    {
        return Verband::class;
    }

    public static function nummer(): ?int
    {
        return 150;
    }

    public static function titel(): string
    {
        return 'Adressliste des Verbands';
    }

    public static function wertfeld(): ?array
    {
        return ['bezeichnung' => 'Personenkreis', 'optionen' => self::VARIANTEN, 'pflicht' => true];
    }

    public function ueberschrift(): string
    {
        return 'Adressliste '.(self::VARIANTEN[$this->wert] ?? '');
    }

    public function abschnitt(): ?string
    {
        return match ($this->wert) {
            'funktion' => 'Funktion',
            'arbeitsbereich' => 'Arbeitsbereich',
            default => null,
        };
    }

    public function datensaetze(): array
    {
        $zuordnungen = PersonVerband::query()->where('verband_id', $this->datensatz->getKey())->where('inaktuell', false)
            ->whereHas('person')->with('person')
            ->when($this->wert === 'vorstand', fn ($q) => $q->where('vorstand', true))
            ->when($this->wert === 'hauptamtlich', fn ($q) => $q->where('hauptamtlich', true))
            ->when($this->wert === 'ehrenamtlich', fn ($q) => $q->where('vorstand', false)->where('hauptamtlich', false))
            ->get();

        $zeilen = $zuordnungen->map(fn (PersonVerband $z): array => self::personenangaben($z->person) + [
            'Funktion' => Katalogwert::klartext(PersonVerband::KATALOG_FUNKTION, $z->funktion) ?? 'ohne Funktion',
            'Arbeitsbereich' => Katalogwert::klartext(PersonVerband::KATALOG_ARBEITSBEREICH, $z->arbeitsbereich) ?? 'ohne Arbeitsbereich',
            'Gemeinde' => PersonGemeinde::query()->where('person_id', $z->person_id)->where('inaktuell', false)->where('mitglied', true)
                ->with('gemeinde')->get()->map(fn (PersonGemeinde $g): ?string => $g->gemeinde?->bezeichnung())->filter()->implode(', ') ?: null,
        ])->values()->all();

        return self::sortiert($zeilen, [...($this->abschnitt() ? [$this->abschnitt()] : []), 'Nachname', 'Vorname']);
    }

    public function spalten(): array
    {
        $zusatz = match ($this->wert) {
            'funktion' => new Spalte('Arbeitsbereich', 2200, 'Arbeitsbereich'),
            'arbeitsbereich', 'vorstand', 'ehrenamtlich', 'hauptamtlich' => new Spalte('Funktion', 2200, 'Funktion'),
            default => null,
        };

        return array_values(array_filter([
            Spalte::nummer(),
            new Spalte('Nachname', 1700, 'Nachname'),
            new Spalte('Vorname', 1400, 'Vorname'),
            new Spalte('Anschrift', 2800, 'Anschrift'),
            new Spalte('Telefon', 1800, 'Telefon'),
            new Spalte('E-Mail-Adresse', 2700, 'E-Mail'),
            $zusatz,
            new Spalte('Gemeinde (Mitglied)', 2200, 'Gemeinde'),
        ]));
    }
}

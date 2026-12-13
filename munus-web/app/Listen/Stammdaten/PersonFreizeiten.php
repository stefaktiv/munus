<?php

namespace App\Listen\Stammdaten;

use App\Listen\Spalte;
use App\Models\Anmeldung;
use App\Models\Freizeit;
use App\Models\Katalogwert;
use App\Models\Person;

/** Munus 1: Bericht 301 „Freizeiten der Person“, wahlweise nur eine Art (Freizeit, Event, Schulung …). */
class PersonFreizeiten extends Stammdatenliste
{
    public static function fuer(): string
    {
        return Person::class;
    }

    public static function nummer(): ?int
    {
        return 301;
    }

    public static function titel(): string
    {
        return 'Freizeiten der Person';
    }

    public static function wertfeld(): ?array
    {
        return ['bezeichnung' => 'Art der Freizeit (leer: alle)', 'pflicht' => false,
            'optionen' => array_map('strval', Katalogwert::auswahl(Freizeit::KATALOG_ART))];
    }

    public function ueberschrift(): string
    {
        $art = $this->wert !== null ? Katalogwert::klartext(Freizeit::KATALOG_ART, (int) $this->wert) : null;

        return parent::ueberschrift().($art ? ' ('.$art.')' : '');
    }

    public function farbe(array $datensatz): ?string
    {
        return in_array($datensatz['_stand'] ?? null, ['abgesagt', 'storniert'], true) ? '808080' : null;
    }

    public function datensaetze(): array
    {
        return Anmeldung::query()->where('person_id', $this->datensatz->getKey())
            ->whereHas('freizeit', fn ($q) => $q->when($this->wert !== null, fn ($q) => $q->where('art', (int) $this->wert)))
            ->with('freizeit')->get()
            ->sortBy(fn (Anmeldung $a): string => $a->freizeit->beginn?->format('Y-m-d') ?? '')
            ->map(fn (Anmeldung $a): array => [
                'Freizeit-ID' => $a->freizeit_id, 'Titel' => $a->freizeit->bezeichnung(), 'Ort' => $a->freizeit->ort,
                'Beginn' => $a->freizeit->beginn?->format('d.m.Y'), 'Ende' => $a->freizeit->ende?->format('d.m.Y'),
                'Status' => trim((Katalogwert::klartext(Anmeldung::KATALOG_STATUS, $a->status) ?? '')
                    .($a->stand() !== 'angemeldet' ? ', '.Anmeldung::STAENDE[$a->stand()][0] : ''), ', ') ?: null,
                '_stand' => $a->stand(),
            ])->values()->all();
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('ID', 800, 'Freizeit-ID', 'rechts'),
            new Spalte('Titel', 4500, 'Titel'),
            new Spalte('Ort', 2500, 'Ort'),
            new Spalte('Beginn', 1200, 'Beginn'),
            new Spalte('Ende', 1200, 'Ende'),
            new Spalte('Status', 2800, 'Status'),
        ];
    }
}

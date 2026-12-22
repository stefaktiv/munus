<?php

namespace App\Listen\Uebersicht;

use App\Listen\Kontaktangaben;
use App\Listen\Spalte;
use App\Models\Benutzer;
use App\Models\Gemeinde;
use App\Models\Katalogwert;

/** Munus 1: Bericht 121 „Adressliste der Gemeinden“ (nur aktuelle Gemeinden). */
class GemeindenAdressen extends Uebersichtsliste
{
    public static function gruppe(): string
    {
        return 'gemeinden';
    }

    public static function nummer(): ?int
    {
        return 121;
    }

    public static function titel(): string
    {
        return 'Adressliste der Gemeinden';
    }

    public static function erlaubt(?Benutzer $benutzer): bool
    {
        return (bool) $benutzer?->can('viewAny', Gemeinde::class);
    }

    public function datensaetze(): array
    {
        $sortierung = new \Collator('de_DE');
        $zeilen = Gemeinde::query()->where('aktuell', true)->with('erwachsenenverband')->get()
            ->map(function (Gemeinde $g): array {
                $adresse = Kontaktangaben::adresse($g);

                return [
                    'Gemeinde-ID' => $g->id, 'Name' => $g->name, 'Ort der Gemeinde' => $g->ort,
                    'Straße, Nr.' => Kontaktangaben::strasseNr($adresse), 'PLZ' => $adresse?->plz, 'Ort' => $adresse?->ort,
                    'Telefon' => Kontaktangaben::telefon(Kontaktangaben::rufnummer($g)),
                    'E-Mail' => Kontaktangaben::mail($g)?->adresse,
                    'Verband' => $g->erwachsenenverband?->name,
                    'Konfession' => Katalogwert::klartext(Gemeinde::KATALOG_KONFESSION, $g->konfession),
                ];
            })->all();
        usort($zeilen, fn (array $x, array $y): int => $sortierung->compare((string) $x['Name'], (string) $y['Name'])
            ?: $sortierung->compare((string) $x['Ort der Gemeinde'], (string) $y['Ort der Gemeinde']));

        return $zeilen;
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Name', 2800, 'Name'),
            new Spalte('Straße, Nr.', 2500, 'Straße, Nr.'),
            new Spalte('PLZ', 700, 'PLZ'),
            new Spalte('Ort', 1800, 'Ort'),
            new Spalte('Telefon', 1800, 'Telefon'),
            new Spalte('E-Mail-Adresse', 2600, 'E-Mail'),
            new Spalte('Verband', 2000, 'Verband'),
            new Spalte('Konfession', 1500, 'Konfession'),
        ];
    }

    public function dateiname(string $endung): string
    {
        return self::dateinameAus(static::titel(), $endung);
    }
}

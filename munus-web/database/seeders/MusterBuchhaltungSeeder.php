<?php

namespace Database\Seeders;

use App\Models\Buchungskategorie;
use App\Models\Buchungsschlagwort;
use App\Models\Freizeit;
use Illuminate\Database\Seeder;

/**
 * Musterkontenrahmen und Schlagworte (wie die Grunddaten von Munus 1). Die Buchungsarten
 * kommen mit der Migration.
 */
class MusterBuchhaltungSeeder extends Seeder
{
    /** Nummer => [Titel, Freizeiten, außerhalb der EÜR, Konten (Nummer => [Titel, aktuell])] */
    private const KONTENRAHMEN = [
        10 => ['Ausgaben allgemein', false, false, []],
        30 => ['Freizeiten Ausgaben', true, false, []],
        38 => ['Sonstige Ausgaben', false, false, []],
        41 => ['Verwaltung, Organisation', false, false, [
            11 => ['Mieten Geschäftsstelle', true],
            12 => ['Nebenkosten Geschäftsstelle', true],
            13 => ['Arbeitsmittel u. -geräte inkl. EDV', true],
            21 => ['Portokosten', true],
            22 => ['Telefonkosten, Internet', true],
        ]],
        80 => ['Freizeiten Einnahmen', true, false, []],
        83 => ['Spenden', false, false, [
            10 => ['Spenden allgemein', true],
            20 => ['Spenden zweckgebunden', true],
            21 => ['Winterspielplatz', false],
        ]],
        99 => ['Externe Buchungskategorie (außerhalb EÜR)', false, true, [
            99 => ['Umbuchungen (außerhalb der EÜR)', true],
        ]],
    ];

    public function run(): void
    {
        foreach (self::KONTENRAHMEN as $nummer => [$titel, $freizeiten, $ausserhalb, $konten]) {
            $kategorie = Buchungskategorie::query()->create([
                'nummer' => $nummer, 'titel' => $titel, 'freizeiten' => $freizeiten, 'ausserhalb_euer' => $ausserhalb,
            ]);
            foreach ($konten as $kontonummer => [$kontotitel, $aktuell]) {
                $kategorie->konten()->create(['nummer' => $kontonummer, 'titel' => $kontotitel, 'aktuell' => $aktuell]);
            }
        }

        // Freizeiten in die Kategorien 80 (Einnahmen) und 30 (Ausgaben) einhängen
        Freizeit::withTrashed()->update(Freizeit::vorgabeKategorien());

        Buchungsschlagwort::query()->create(['titel' => 'Sozialfonds',
            'beschreibung' => 'Zuschüsse für Kinder aus Familien mit geringem Einkommen']);
        Buchungsschlagwort::query()->create(['titel' => 'Bastelmaterial aller Freizeiten']);
    }
}

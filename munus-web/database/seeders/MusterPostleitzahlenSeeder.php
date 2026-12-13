<?php

namespace Database\Seeders;

use App\Models\Adresse;
use App\Models\Postleitzahl;
use Illuminate\Database\Seeder;

/**
 * Erfundene Postleitzahlen der Musterorte (wie in den Testdaten von Munus 1). Vorhandene
 * Adressen mit diesen PLZ bekommen ihre regionale Zuordnung nachgetragen.
 */
class MusterPostleitzahlenSeeder extends Seeder
{
    public function run(): void
    {
        foreach (['77777' => ['Musterstadt', '001'], '77778' => ['Beispielheim', '002'], '77779' => ['Talhausen', '003']] as $plz => [$ort, $nr]) {
            Postleitzahl::query()->firstOrCreate(['plz' => $plz], [
                'ort' => $ort, 'bundesland_schluessel' => '08', 'bundesland' => 'Baden-Württemberg',
                'kreis_schluessel' => '08999', 'kreis' => 'Musterkreis', 'kommune_schluessel' => '08999'.$nr, 'kommune' => $ort,
                'vorwahl' => '07777',
            ]);

            Adresse::query()->where('plz', $plz)->whereNull('bundesland')->get()
                ->each(fn (Adresse $adresse) => $adresse->fill(Postleitzahl::regionaleFelder($plz))->save());
        }
    }
}

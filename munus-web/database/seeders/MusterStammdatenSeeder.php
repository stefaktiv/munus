<?php

namespace Database\Seeders;

use App\Models\Gemeinde;
use App\Models\Jugendring;
use App\Models\Organisation;
use App\Models\Verband;
use Illuminate\Database\Seeder;

/**
 * Erfundene Gemeinden, Verbände, Jugendringe und Organisationen. Orte heißen „Musterstadt“,
 * „Beispielheim“ usw., Webadressen liegen unter example.org.
 */
class MusterStammdatenSeeder extends Seeder
{
    public function run(): void
    {
        Verband::query()->create([
            'name' => 'Musterjugendverband e. V.', 'kuerzel' => 'MJV', 'art' => 10,
            'homepage' => 'https://jugendverband.example.org',
        ]);
        $erwachsenenverband = Verband::query()->create([
            'name' => 'Musterverband der Gemeinden', 'kuerzel' => 'MVG', 'art' => 20,
            'homepage' => 'https://verband.example.org',
        ]);
        Verband::query()->create(['name' => 'Beispielverband', 'kuerzel' => 'BV', 'art' => 10]);

        foreach ([
            ['Gemeinde am Markt', 'Musterstadt', 1, 1],
            ['Gemeinde Nord', 'Musterstadt', 1, 1],
            ['Kreuzgemeinde', 'Beispielheim', 2, 2],
            ['Gemeinde im Tal', 'Talhausen', 1, 2],
            ['Internationale Gemeinde', 'Musterstadt', 3, 1],
        ] as $i => [$name, $ort, $konfession, $bezirk]) {
            Gemeinde::query()->create([
                'name' => $name, 'ort' => $ort, 'konfession' => $konfession, 'bezirk' => $bezirk,
                'erwachsenenverband_id' => $erwachsenenverband->id,
                'internationale_gemeinde' => $name === 'Internationale Gemeinde',
                'homepage' => 'https://gemeinde'.($i + 1).'.example.org',
            ]);
        }
        Gemeinde::query()->create(['name' => 'Ehemalige Gemeinde', 'ort' => 'Altdorf', 'bezirk' => 2, 'aktuell' => false]);

        foreach ([[1, 'Musterland', null], [11, 'Nord', 1], [101, 'Musterkreis', 1], [102, 'Musterstadt', 1]] as [$ebene, $ort, $bezirk]) {
            Jugendring::query()->create(['ebene' => $ebene, 'ort' => $ort, 'bezirk' => $bezirk]);
        }

        Organisation::query()->create(['name' => 'Musterdruckerei GmbH', 'art' => 1, 'rechtsform' => 1]);
        Organisation::query()->create(['name' => 'Förderverein Jugendarbeit e. V.', 'art' => 2, 'rechtsform' => 2]);
        Organisation::query()->create(['name' => 'Stadtverwaltung Musterstadt', 'art' => 3, 'rechtsform' => 4]);

    }
}

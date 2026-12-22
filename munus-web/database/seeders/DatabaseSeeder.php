<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

/**
 * Musterdaten für Entwicklung und Testumgebung. Nur erfundene Werte, E-Mail-Adressen nur
 * unter example.org.
 */
class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            MusterBenutzerSeeder::class,
            MusterStammdatenSeeder::class,
            MusterPersonenSeeder::class,
            MusterVerknuepfungenSeeder::class,
            MusterFreizeitenSeeder::class,
            MusterAnmeldungenSeeder::class,
            MusterOptionenSeeder::class,
            MusterFuehrungszeugnisseSeeder::class,
            MusterBuchhaltungSeeder::class,
            MusterBuchungenSeeder::class,
            MusterUmsaetzeSeeder::class,
            MusterZuwendungenSeeder::class,
        ]);
    }
}

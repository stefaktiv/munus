<?php

namespace Database\Seeders;

use App\Models\Anmeldung;
use App\Models\Freizeit;
use App\Models\Person;
use Illuminate\Database\Seeder;

/**
 * Erfundene Anmeldungen zu den Musterfreizeiten: Teilnehmer, Mitarbeiter mit Aufgaben,
 * eine Absage und eine Stornierung.
 */
class MusterAnmeldungenSeeder extends Seeder
{
    public function run(): void
    {
        $person = fn (string $vorname): ?Person => Person::query()->where('vorname', $vorname)->first();
        $freizeit = fn (string $titel): ?Freizeit => Freizeit::query()->where('titel', $titel)->first();

        $anmeldungen = [
            ['Sommerfreizeit', 'Lena', ['status' => Anmeldung::STATUS_TEILNEHMER, 'angemeldet_am' => now()->subDays(20), 'elternbestaetigung' => true]],
            ['Sommerfreizeit', 'Paul', ['status' => Anmeldung::STATUS_TEILNEHMER, 'angemeldet_am' => now()->subDays(12), 'gruppenanmeldung' => true, 'gruppenanmeldung_durch' => 'Erika Mustermann']],
            ['Sommerfreizeit', 'Jonas', ['status' => Anmeldung::STATUS_TEILNEHMER, 'angemeldet_am' => now()->subDays(10), 'absage' => true, 'absage_grund' => 'Freizeitsperre']],
            ['Sommerfreizeit', 'Max', ['status' => Anmeldung::STATUS_MITARBEITER, 'aufgaben' => [Anmeldung::AUFGABE_FREIZEITLEITER]]],
            ['Sommerfreizeit', 'Anna', ['status' => Anmeldung::STATUS_MITARBEITER, 'aufgaben' => [20, 40]]],
            ['Skifreizeit', 'Paul', ['status' => Anmeldung::STATUS_TEILNEHMER, 'angemeldet_am' => now()->startOfYear()->subMonths(2), 'teilnahmebestaetigung' => true, 'anwesend' => true]],
            ['Skifreizeit', 'Erika', ['status' => Anmeldung::STATUS_TEILNEHMER, 'angemeldet_am' => now()->startOfYear()->subMonths(2), 'stornierung' => true, 'stornierung_am' => now()->startOfYear()]],
            ['Skifreizeit', 'Max', ['status' => Anmeldung::STATUS_MITARBEITER, 'aufgaben' => [Anmeldung::AUFGABE_FREIZEITLEITER, 30], 'anwesend' => true]],
            ['Jungscharlager', 'Lena', ['status' => Anmeldung::STATUS_TEILNEHMER, 'warteliste' => true, 'hinweistext' => 'Möchte mit einer Freundin ins Zelt']],
        ];

        foreach ($anmeldungen as [$titel, $vorname, $daten]) {
            $f = $freizeit($titel);
            $p = $person($vorname);
            if ($f && $p) {
                Anmeldung::query()->firstOrCreate(['freizeit_id' => $f->id, 'person_id' => $p->id], $daten);
            }
        }
    }
}

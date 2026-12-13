<?php

namespace Database\Seeders;

use App\Models\Gemeinde;
use App\Models\GemeindeJugendring;
use App\Models\Jugendring;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\PersonBeziehung;
use App\Models\PersonGemeinde;
use App\Models\PersonJugendring;
use App\Models\PersonOrganisation;
use App\Models\PersonVerband;
use App\Models\Verband;
use Illuminate\Database\Seeder;

/**
 * Erfundene Verknüpfungen zu den Musterpersonen und Musterstammdaten: Familie Mustermann in
 * der Gemeinde am Markt mit Aufgaben und Beziehungen untereinander, Mitarbeit im Verband und
 * im Jugendring. Fehlt ein Musterdatensatz, wird die betreffende Verknüpfung übersprungen.
 */
class MusterVerknuepfungenSeeder extends Seeder
{
    public function run(): void
    {
        $person = fn (string $vorname, string $nachname): ?Person => Person::query()
            ->where('vorname', $vorname)->where('nachname', $nachname)->first();
        $max = $person('Max', 'Mustermann');
        $erika = $person('Erika', 'Mustermann');
        $paul = $person('Paul', 'Mustermann');
        $lena = $person('Lena', 'Mustermann');
        $anna = $person('Anna', 'Beispiel');
        $jonas = $person('Jonas', 'Probe');

        $markt = Gemeinde::query()->where('name', 'Gemeinde am Markt')->first();
        $tal = Gemeinde::query()->where('name', 'Gemeinde im Tal')->first();
        $verband = Verband::query()->where('kuerzel', 'MJV')->first();
        $kreisjugendring = Jugendring::query()->where('ort', 'Musterkreis')->first();
        $druckerei = Organisation::query()->where('name', 'Musterdruckerei GmbH')->first();

        if ($markt) {
            foreach ([
                [$max, ['mitglied' => true, 'mitglied_seit' => '2001-05-01'], [[10, 10400, '2015-09-01'], [10, 50100, null]]],
                [$erika, ['mitglied' => true, 'mitglied_seit' => '2003-10-12'], [[10, 10100, '2018-01-01']]],
                [$paul, ['freundesliste' => true, 'dauerbesuch' => true], []],
                [$lena, ['freundesliste' => true, 'dauerbesuch' => true], []],
                [$jonas, ['dauerbesuch' => true, 'quelle' => 'Jugendfreizeit'], []],
            ] as [$p, $angaben, $aufgaben]) {
                if ($p === null) {
                    continue;
                }
                $verknuepfung = PersonGemeinde::query()->create(['person_id' => $p->id, 'gemeinde_id' => $markt->id, ...$angaben]);
                foreach ($aufgaben as [$art, $funktion, $beginn]) {
                    $verknuepfung->aufgaben()->create(['art' => $art, 'funktion' => $funktion, 'beginn' => $beginn]);
                }
            }
        }
        if ($tal && $anna) {
            PersonGemeinde::query()->create(['person_id' => $anna->id, 'gemeinde_id' => $tal->id, 'mitglied' => true])
                ->aufgaben()->create(['art' => 20, 'funktion' => 30200, 'beginn' => '2022-09-01']);
        }

        if ($verband) {
            if ($max) {
                PersonVerband::query()->create(['person_id' => $max->id, 'verband_id' => $verband->id, 'arbeitsbereich' => 5,
                    'funktion' => 5, 'vorstand' => true, 'gewaehlt' => true, 'letzte_wahl' => '2024-03-02', 'seit' => '2021-01-01']);
            }
            if ($anna) {
                PersonVerband::query()->create(['person_id' => $anna->id, 'verband_id' => $verband->id, 'arbeitsbereich' => 2,
                    'funktion' => 4, 'hauptamtlich' => true, 'stundenzahl' => 20, 'seit' => '2022-09-01']);
            }
            if ($erika) {
                PersonVerband::query()->create(['person_id' => $erika->id, 'verband_id' => $verband->id, 'arbeitsbereich' => 6,
                    'funktion' => 3, 'seit' => '2016-01-01', 'inaktuell' => true, 'inaktuell_seit' => '2023-12-31']);
            }
        }

        if ($kreisjugendring) {
            if ($max) {
                PersonJugendring::query()->create(['person_id' => $max->id, 'jugendring_id' => $kreisjugendring->id,
                    'verbandsvertreter' => true, 'vertreter_seit' => '2023-01-01', 'zusatz' => 'Vollversammlung']);
            }
            if ($markt) {
                GemeindeJugendring::query()->create(['gemeinde_id' => $markt->id, 'jugendring_id' => $kreisjugendring->id,
                    'mitglied' => true, 'mitglied_seit' => '2019-01-01']);
            }
            if ($tal) {
                GemeindeJugendring::query()->create(['gemeinde_id' => $tal->id, 'jugendring_id' => $kreisjugendring->id,
                    'mitgliedschaft_beantragt' => true]);
            }
        }

        if ($druckerei && $erika) {
            PersonOrganisation::query()->create(['person_id' => $erika->id, 'organisation_id' => $druckerei->id, 'art' => 3]);
        }

        // „Bezugsperson ist … der Person“; das Gegenstück entsteht automatisch.
        foreach ([[$max, $erika, 303], [$max, $paul, 101], [$max, $lena, 101], [$erika, $paul, 101],
            [$erika, $lena, 101], [$paul, $lena, 301], [$anna, $jonas, 203]] as [$p, $bezug, $beziehung]) {
            if ($p && $bezug) {
                PersonBeziehung::query()->create(['person_id' => $p->id, 'bezugsperson_id' => $bezug->id, 'beziehung' => $beziehung]);
            }
        }
    }
}

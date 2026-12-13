<?php

namespace Database\Seeders;

use App\Models\Freizeit;
use App\Models\Fuehrungszeugnis;
use App\Models\Person;
use App\Models\Qualifikation;
use App\Models\Verband;
use Illuminate\Database\Seeder;

/**
 * Erfundene Führungszeugnisse und Qualifikationen der Musterpersonen. Bei der
 * Mitarbeiterschulung ist noch offen, ob ein Führungszeugnis nötig ist.
 */
class MusterFuehrungszeugnisseSeeder extends Seeder
{
    public function run(): void
    {
        $person = fn (string $vorname): ?Person => Person::query()->where('vorname', $vorname)->first();
        $verband = Verband::query()->where('kuerzel', 'MJV')->value('id');

        if ($max = $person('Max')) {
            Fuehrungszeugnis::query()->create(['person_id' => $max->id, 'verband_id' => $verband,
                'ausgestellt_am' => today()->subYears(2), 'eingesehen_am' => today()->subYears(2)->addDays(10),
                'eingesehen_durch' => 'Admin Munus', 'verurteilung' => false]);
            Qualifikation::query()->create(['person_id' => $max->id, 'art' => 1100, 'verband_id' => $verband,
                'gueltig_von' => today()->subYear(), 'gueltig_bis' => today()->addYears(2)]);
            Qualifikation::query()->create(['person_id' => $max->id, 'art' => 1150]);
        }
        if ($anna = $person('Anna')) {
            Fuehrungszeugnis::query()->create(['person_id' => $anna->id, 'verband_id' => $verband,
                'ausgestellt_am' => today()->subYears(4)->subMonths(6), 'eingesehen_am' => today()->subYears(4)->subMonths(5),
                'eingesehen_durch' => 'Admin Munus', 'verurteilung' => false]);
            Qualifikation::query()->create(['person_id' => $anna->id, 'art' => 4000,
                'gueltig_von' => today()->subYears(2)->subMonth(), 'gueltig_bis' => today()->subMonth(), 'hinweistext' => 'Auffrischung nötig']);
        }

        Freizeit::query()->where('titel', 'Mitarbeiterschulung')->update(['fuehrungszeugnis_erforderlich' => null]);
    }
}

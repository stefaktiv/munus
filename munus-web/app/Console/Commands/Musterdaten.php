<?php

namespace App\Console\Commands;

use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungskategorie;
use App\Models\Buchungsschlagwort;
use App\Models\Freizeit;
use App\Models\Freizeitoption;
use App\Models\Fuehrungszeugnis;
use App\Models\Gemeinde;
use App\Models\Jugendring;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\PersonBeziehung;
use App\Models\PersonGemeinde;
use App\Models\PersonVerband;
use App\Models\Postleitzahl;
use App\Models\Qualifikation;
use App\Models\Ressource;
use App\Models\Umsatz;
use App\Models\Verband;
use App\Models\Zuwendungsbestaetigung;
use App\Support\Aussperrschutz;
use Database\Seeders\MusterAnmeldungenSeeder;
use Database\Seeders\MusterBenutzerSeeder;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterBuchungenSeeder;
use Database\Seeders\MusterFreizeitenSeeder;
use Database\Seeders\MusterFuehrungszeugnisseSeeder;
use Database\Seeders\MusterOptionenSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterPostleitzahlenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Database\Seeders\MusterUmsaetzeSeeder;
use Database\Seeders\MusterVerknuepfungenSeeder;
use Database\Seeders\MusterZuwendungenSeeder;
use Illuminate\Console\Command;

/**
 * Baut die Datenbank neu auf und spielt die Musterdaten ein. Nur in Entwicklung und
 * Testumgebung erlaubt, nie in einer Installation mit echten Daten.
 */
class Musterdaten extends Command
{
    protected $signature = 'munus:musterdaten
        {--nur-wenn-leer : Nur ergänzen, was fehlt (ohne Neuaufbau)}
        {--force : Ohne Rückfrage}';

    protected $description = 'Datenbank mit Musterdaten neu aufbauen (nur Entwicklung und Testumgebung)';

    public function handle(): int
    {
        $erlaubt = config('munus.musterdaten_erlaubt_in', []);
        if (! app()->environment($erlaubt)) {
            $this->error('Musterdaten sind in der Umgebung „'.app()->environment().'“ nicht erlaubt.');

            return self::FAILURE;
        }

        if ($this->option('nur-wenn-leer')) {
            $this->nurWennLeer();

            return self::SUCCESS;
        }

        if (! $this->option('force')
            && ! $this->confirm('Alle Daten dieser Datenbank werden gelöscht. Fortfahren?')) {
            return self::FAILURE;
        }

        $this->call('migrate:fresh', ['--seed' => true, '--force' => true]);
        $this->info('Datenbank neu aufgebaut, Musterdaten eingespielt.');

        return self::SUCCESS;
    }

    /**
     * Ergänzt nur, was fehlt: die Musterbenutzer, wenn es keinen Benutzer gibt oder keiner
     * Benutzer verwalten darf (z. B. nach Einführung der Rollen), die Musterstammdaten, wenn
     * es noch keine Gemeinden, Verbände, Jugendringe und Organisationen gibt, die Musterpersonen,
     * wenn es noch keine Personen gibt, die Musterverknüpfungen, Musterfreizeiten und den
     * Musterkontenrahmen, Musterbuchungen und Musterumsätze, wenn es noch keine gibt. Wiederholbar.
     */
    private function nurWennLeer(): void
    {
        $eingespielt = false;

        if (! Benutzer::query()->exists() || Aussperrschutz::verletzt()) {
            $this->call('db:seed', ['--class' => MusterBenutzerSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Gemeinde::query()->withTrashed()->exists() && ! Verband::query()->withTrashed()->exists()
            && ! Jugendring::query()->withTrashed()->exists() && ! Organisation::query()->withTrashed()->exists()) {
            $this->call('db:seed', ['--class' => MusterStammdatenSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Postleitzahl::query()->exists()) {
            $this->call('db:seed', ['--class' => MusterPostleitzahlenSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Person::query()->withTrashed()->exists()) {
            $this->call('db:seed', ['--class' => MusterPersonenSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! PersonGemeinde::query()->exists() && ! PersonVerband::query()->exists() && ! PersonBeziehung::query()->exists()) {
            $this->call('db:seed', ['--class' => MusterVerknuepfungenSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Freizeit::query()->withTrashed()->exists()) {
            $this->call('db:seed', ['--class' => MusterFreizeitenSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Anmeldung::query()->exists()) {
            $this->call('db:seed', ['--class' => MusterAnmeldungenSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Freizeitoption::query()->exists() && ! Ressource::query()->exists()) {
            $this->call('db:seed', ['--class' => MusterOptionenSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Fuehrungszeugnis::query()->exists() && ! Qualifikation::query()->exists()) {
            $this->call('db:seed', ['--class' => MusterFuehrungszeugnisseSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Buchungskategorie::query()->exists() && ! Buchungsschlagwort::query()->exists()) {
            $this->call('db:seed', ['--class' => MusterBuchhaltungSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Buchung::withTrashed()->exists() && Buchungskategorie::query()->exists()) {
            $this->call('db:seed', ['--class' => MusterBuchungenSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Umsatz::withTrashed()->exists()) {
            $this->call('db:seed', ['--class' => MusterUmsaetzeSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        if (! Zuwendungsbestaetigung::query()->exists() && Buchungskategorie::query()->exists()) {
            $this->call('db:seed', ['--class' => MusterZuwendungenSeeder::class, '--force' => true]);
            $eingespielt = true;
        }

        $this->info($eingespielt ? 'Musterdaten ergänzt.' : 'Es sind schon Daten vorhanden, Musterdaten werden nicht eingespielt.');
    }
}

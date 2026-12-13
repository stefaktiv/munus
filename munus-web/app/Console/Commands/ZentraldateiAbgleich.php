<?php

namespace App\Console\Commands;

use App\Zentraldatei\Zentraldatei;
use Illuminate\Console\Command;

/**
 * Zentraldatei einrichten (Tabellen in der gemeinsamen Datenbank anlegen) und abgleichen: alle
 * meldbaren Führungszeugnisse und Qualifikationen dieses Verbands melden und Einträge entfernen,
 * die es hier nicht mehr gibt. Läuft täglich über den Zeitplan (routes/console.php).
 */
class ZentraldateiAbgleich extends Command
{
    protected $signature = 'munus:zentraldatei {--einrichten : Tabellen der Zentraldatei anlegen oder ergänzen}
        {--musterverband : Einträge eines fiktiven zweiten Verbands anlegen (nur Test- und Musterumgebungen)}';

    protected $description = 'Gleicht die Zentraldatei mit den Führungszeugnissen und Qualifikationen dieses Verbands ab';

    public function handle(): int
    {
        if (! Zentraldatei::eingerichtet()) {
            $this->warn('Die Zentraldatei ist nicht eingerichtet (ZENTRALDATEI_DB_DATABASE, ZENTRALDATEI_KENNUNG und ZENTRALDATEI_SCHLUESSEL in der .env).');

            return self::SUCCESS;
        }
        if ($this->option('einrichten')) {
            $this->call('migrate', ['--database' => Zentraldatei::VERBINDUNG, '--path' => 'database/zentraldatei', '--force' => true]);
        }
        if ($this->option('musterverband')) {
            if (app()->isProduction()) {
                $this->error('Den Musterverband gibt es nur in Test- und Musterumgebungen.');

                return self::FAILURE;
            }
            $m = Zentraldatei::musterverband();
            $this->info("Musterverband Süd: {$m['fuehrungszeugnisse']} Führungszeugnisse, {$m['qualifikationen']} Qualifikationen.");
        }
        $e = Zentraldatei::abgleichen();
        $this->info("Gemeldet: {$e['fuehrungszeugnisse']} Führungszeugnisse, {$e['qualifikationen']} Qualifikationen; entfernt: {$e['entfernt']}.");

        return self::SUCCESS;
    }
}

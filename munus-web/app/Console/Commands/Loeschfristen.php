<?php

namespace App\Console\Commands;

use App\Datenschutz\Loeschung;
use App\Models\Fuehrungszeugnis;
use Illuminate\Console\Command;

/**
 * Löscht Angaben, deren Löschfrist erreicht ist: Führungszeugnisse drei Monate nach Ende der
 * Tätigkeit (§ 72a Abs. 5 SGB VIII), Krankheiten 90 Tage nach der letzten Freizeit und Personen,
 * die seit 30 Tagen im Papierkorb liegen (mit Buchungen: anonymisieren bzw. reduzieren). Läuft täglich über den Zeitplan (routes/console.php), falls
 * ein Cron-Eintrag besteht; sonst über die Tagesaufgaben (App\Support\Tagesaufgaben) beim
 * ersten Seitenaufruf des Tages.
 */
class Loeschfristen extends Command
{
    protected $signature = 'munus:loeschfristen {--nur-pruefen : Nur anzeigen, nichts löschen}';

    protected $description = 'Löscht Führungszeugnisse, Krankheiten und Personen im Papierkorb, deren Löschfrist erreicht ist';

    public function handle(): int
    {
        $faellig = Fuehrungszeugnis::faellige();
        if ($this->option('nur-pruefen')) {
            $this->info("Fällig zur Löschung: {$faellig->count()} Führungszeugnisse.");
            $this->info('Krankheiten fällig zur Löschung: '.count(Loeschung::krankheitenFaellig()).' Personen.');

            return self::SUCCESS;
        }
        $faellig->each->delete();
        $this->info("Gelöscht: {$faellig->count()} Führungszeugnisse.");
        $this->info('Krankheiten gelöscht: '.Loeschung::krankheitenLoeschen().' Personen.');
        $p = Loeschung::papierkorbAufraeumen();
        $this->info("Papierkorb: {$p['geloescht']} endgültig gelöscht, {$p['anonymisiert']} anonymisiert, {$p['reduziert']} auf steuerrelevante Daten reduziert.");

        return self::SUCCESS;
    }
}

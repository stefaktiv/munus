<?php

namespace App\Console\Commands;

use App\Online\Aufraeumen;
use Illuminate\Console\Command;

/** Entfernt vergangene Freizeiten aus der Onlinekomponente (Frist unter „Einstellungen“). */
class OnlineAufraeumen extends Command
{
    protected $signature = 'munus:online-aufraeumen {--nur-pruefen : Nur anzeigen, nichts entfernen}';

    protected $description = 'Entfernt vergangene Freizeiten aus der Onlinekomponente';

    public function handle(): int
    {
        if ($this->option('nur-pruefen')) {
            $faellig = Aufraeumen::faellige();
            $this->info('Fällig: '.($faellig->isEmpty() ? 'keine' : $faellig->map->bezeichnung()->implode(', ')));

            return self::SUCCESS;
        }
        $ergebnis = Aufraeumen::ausfuehren();
        $this->info("Entfernt: {$ergebnis['entfernt']} Freizeiten, Fehler: {$ergebnis['fehler']}.");

        return $ergebnis['fehler'] > 0 ? self::FAILURE : self::SUCCESS;
    }
}

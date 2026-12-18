<?php

namespace App\Console\Commands;

use App\Online\AutomatischesAbholen;
use App\Online\Verbindung;
use Illuminate\Console\Command;

/**
 * Holt Anmeldungen, Bestätigungslinks, Newsletterabos und -sperren sowie Rückmeldungen der
 * Gemeindemitarbeiter aus der Onlinekomponente, sobald der eingestellte Abstand erreicht ist.
 * Läuft über den Zeitplan (routes/console.php), falls ein Cron-Eintrag besteht; sonst nach
 * Seitenaufrufen angemeldeter Benutzer. Angeforderte Listen bleiben für das Abholen von Hand.
 */
class Abholen extends Command
{
    protected $signature = 'munus:abholen {--immer : Auch abholen, wenn der Abstand noch nicht erreicht oder das automatische Abholen ausgeschaltet ist}';

    protected $description = 'Holt neue Anmeldungen und Rückmeldungen aus der Onlinekomponente';

    public function handle(): int
    {
        if (! Verbindung::eingerichtet()) {
            $this->info('Die Onlinekomponente ist nicht eingerichtet.');

            return self::SUCCESS;
        }
        if (! $this->option('immer') && ! AutomatischesAbholen::faellig()) {
            $this->info(AutomatischesAbholen::intervall() === 0 ? 'Das automatische Abholen ist ausgeschaltet.' : 'Noch nicht fällig.');

            return self::SUCCESS;
        }
        $ergebnis = AutomatischesAbholen::ausfuehren(null, true);
        if ($ergebnis === null) {
            $this->error('Abholen fehlgeschlagen oder läuft gerade. Einzelheiten stehen im Protokoll der Onlinekomponente.');

            return self::FAILURE;
        }
        $this->info("Abgeholt: {$ergebnis['anmeldungen']} Anmeldung(en), {$ergebnis['rueckmeldungen']} Bestätigungslink(s).");

        return self::SUCCESS;
    }
}

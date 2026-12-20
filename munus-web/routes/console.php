<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// Löschfristen (Führungszeugnisse) täglich prüfen, falls ein Cron-Eintrag besteht; sonst
// erledigen das die Tagesaufgaben beim ersten Seitenaufruf des Tages.
Schedule::command('munus:loeschfristen')->dailyAt('03:17');

// Zentraldatei täglich abgleichen (nur, wenn sie eingerichtet ist).
Schedule::command('munus:zentraldatei')->dailyAt('03:41');

// Anmeldungen aus der Onlinekomponente im eingestellten Abstand abholen (Einstellungen); ohne
// Cron-Eintrag geschieht das nach Seitenaufrufen angemeldeter Benutzer.
Schedule::command('munus:abholen')->everyFiveMinutes()->withoutOverlapping();

// Vergangene Freizeiten nach der eingestellten Frist aus der Onlinekomponente nehmen; ohne
// Cron-Eintrag erledigen das die Tagesaufgaben.
Schedule::command('munus:online-aufraeumen')->dailyAt('04:13');

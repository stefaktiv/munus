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

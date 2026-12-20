<?php

namespace App\Support;

use App\Datenschutz\Loeschung;
use App\Models\Fuehrungszeugnis;
use App\Online\Aufraeumen;
use App\Versand\Serienmail;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Tägliche Aufgaben ohne Cron: Löschfristen der Führungszeugnisse, Krankheiten 90 Tage nach der
 * letzten Freizeit, Papierkorb der Personen nach 30 Tagen, Aufräumen des Versandprotokolls und
 * vergangene Freizeiten aus der Onlinekomponente nehmen. Läuft höchstens einmal am Tag, nach der Antwort auf die erste Anfrage
 * eines angemeldeten Benutzers. Mit Cron-Eintrag erledigt das zusätzlich der Zeitplan.
 */
class Tagesaufgaben
{
    public static function schluessel(): string
    {
        return 'tagesaufgaben:'.now()->toDateString();
    }

    /**
     * Liefert null, wenn die Aufgaben heute schon liefen.
     *
     * @return array{fuehrungszeugnisse: int, krankheiten: int, papierkorb: array{geloescht: int, anonymisiert: int, reduziert: int}, mailversaende: int, online: int}|null
     */
    public static function ausfuehren(): ?array
    {
        if (! Cache::add(self::schluessel(), true, now()->addDays(2))) {
            return null;
        }
        try {
            $faellig = Fuehrungszeugnis::faellige();
            $faellig->each->delete();

            return ['fuehrungszeugnisse' => $faellig->count(), 'krankheiten' => Loeschung::krankheitenLoeschen(),
                'papierkorb' => Loeschung::papierkorbAufraeumen(), 'mailversaende' => Serienmail::aufraeumen(), 'online' => Aufraeumen::ausfuehren()['entfernt']];
        } catch (Throwable $fehler) {
            Cache::forget(self::schluessel());
            Log::error('Tagesaufgaben fehlgeschlagen: '.$fehler->getMessage());

            return null;
        }
    }
}

<?php

namespace App\Online;

use App\Models\Benutzer;
use App\Models\Einstellung;
use App\Models\OnlineAbgleich;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Holt Anmeldungen und Rückmeldungen in einem festen Abstand aus der Onlinekomponente. Mit
 * Cron-Eintrag über den Zeitplan (munus:abholen), sonst nach der Antwort auf die Anfrage eines
 * angemeldeten Benutzers, sobald der Abstand seit dem letzten Abholen erreicht ist. Angeforderte
 * Listen gehen im Namen des Benutzers hinaus; läuft das Abholen über den Zeitplan, bleiben sie für
 * das Abholen von Hand liegen.
 */
class AutomatischesAbholen
{
    public const EINSTELLUNG = 'online.abholintervall';

    /** Abstand in Minuten, 0 = aus */
    public const INTERVALLE = [0 => 'Aus (nur von Hand)', 15 => 'Alle 15 Minuten', 30 => 'Alle 30 Minuten', 60 => 'Jede Stunde'];

    public static function intervall(): int
    {
        $wert = (int) Einstellung::wert(self::EINSTELLUNG);

        return array_key_exists($wert, self::INTERVALLE) ? $wert : 30;
    }

    /** Letzter Versuch, Anmeldungen abzuholen (erfolgreich oder nicht) */
    public static function letzterVersuch(): ?OnlineAbgleich
    {
        return OnlineAbgleich::query()->where('art', 'anmeldungen')->latest('id')->first();
    }

    public static function letzterErfolg(): ?OnlineAbgleich
    {
        return OnlineAbgleich::query()->where('art', 'anmeldungen')->where('erfolgreich', true)->latest('id')->first();
    }

    public static function faellig(): bool
    {
        if (! Verbindung::eingerichtet() || self::intervall() === 0) {
            return false;
        }
        $letzter = self::letzterVersuch();

        return $letzter === null || $letzter->angelegt_am->lte(now()->subMinutes(self::intervall())->addSeconds(30));
    }

    /**
     * Holt ab, wenn es fällig ist (oder immer, mit $immer). Liefert null, wenn nichts lief oder es
     * fehlschlug; Fehler stehen im Protokoll der Onlinekomponente.
     *
     * @return array<string, mixed>|null
     */
    public static function ausfuehren(?Benutzer $benutzer = null, bool $immer = false): ?array
    {
        if (! Verbindung::eingerichtet() || (! $immer && ! self::faellig())) {
            return null;
        }
        $sperre = Cache::lock('online-abholen', 300);
        if (! $sperre->get()) {
            return null;
        }
        try {
            $abholen = app(Abholen::class);
            $abholen->automatisch = true;

            return $abholen->alles($benutzer, ohneBenutzer: $benutzer === null);
        } catch (Throwable $fehler) {
            Log::warning('Automatisches Abholen fehlgeschlagen: '.$fehler->getMessage());

            return null;
        } finally {
            $sperre->release();
        }
    }

    /** Nach der Antwort auf eine Anfrage (ohne Cron-Eintrag) */
    public static function nachAnfrage(mixed $benutzer): void
    {
        if ($benutzer instanceof Benutzer && self::faellig()) {
            self::ausfuehren($benutzer->darf('anmeldungen.uebernehmen') ? $benutzer : null);
        }
    }
}

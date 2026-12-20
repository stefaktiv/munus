<?php

namespace App\Online;

use App\Models\Einstellung;
use App\Models\Freizeit;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Log;

/**
 * Nimmt vergangene Freizeiten automatisch aus der Onlinekomponente, so viele Tage nach ihrem
 * Ende, wie unter „Einstellungen“ gewählt (0 = nur von Hand). Im Internet liegen so nur Daten,
 * die noch gebraucht werden. Läuft täglich über den Zeitplan (munus:online-aufraeumen) oder die
 * Tagesaufgaben; ein Fehler bei einer Freizeit hält die übrigen nicht auf.
 */
class Aufraeumen
{
    public const EINSTELLUNG = 'online.entfernen_tage';

    public const FRISTEN = [0 => 'Nie (nur von Hand)', 7 => '7 Tage nach dem Ende', 14 => '14 Tage nach dem Ende',
        30 => '30 Tage nach dem Ende', 90 => '90 Tage nach dem Ende'];

    public static function tage(): int
    {
        $wert = Einstellung::wert(self::EINSTELLUNG);

        return $wert !== null && array_key_exists((int) $wert, self::FRISTEN) ? (int) $wert : 14;
    }

    /** Online stehende Freizeiten, deren Frist abgelaufen ist @return Collection<int, Freizeit> */
    public static function faellige(): Collection
    {
        if (self::tage() === 0) {
            return collect();
        }

        return Freizeit::query()->where('online', true)->whereNotNull('ende')
            ->whereDate('ende', '<=', today()->subDays(self::tage()))->orderBy('ende')->get();
    }

    /** @return array{entfernt: int, fehler: int} */
    public static function ausfuehren(?Hochladen $hochladen = null): array
    {
        if (! Verbindung::eingerichtet()) {
            return ['entfernt' => 0, 'fehler' => 0];
        }
        $hochladen ??= app(Hochladen::class);
        $ergebnis = ['entfernt' => 0, 'fehler' => 0];
        foreach (self::faellige() as $freizeit) {
            try {
                $hochladen->freizeitEntfernen($freizeit);
                $ergebnis['entfernt']++;
            } catch (OnlineFehler $fehler) {
                Log::warning("Freizeit {$freizeit->id} ließ sich nicht aus der Onlinekomponente entfernen: ".$fehler->getMessage());
                $ergebnis['fehler']++;
            }
        }

        return $ergebnis;
    }
}

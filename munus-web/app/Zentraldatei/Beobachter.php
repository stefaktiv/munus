<?php

namespace App\Zentraldatei;

use App\Models\Fuehrungszeugnis;
use App\Models\Person;
use App\Models\Qualifikation;
use Illuminate\Database\Eloquent\Model;

/**
 * Hält die Zentraldatei aktuell: Führungszeugnisse und Qualifikationen werden beim Speichern
 * gemeldet und beim Löschen entfernt; ändern sich Name oder Geburtsdatum einer Person, werden
 * ihre Einträge neu gemeldet. Was hier nicht erfasst wird (z. B. Löschen per Abfrage), holt der
 * tägliche Abgleich nach (munus:zentraldatei).
 */
class Beobachter
{
    public function saved(Model $datensatz): void
    {
        Zentraldatei::sicher(function () use ($datensatz): void {
            if ($datensatz instanceof Person) {
                if ($datensatz->wasChanged(['nachname', 'vorname', 'geburtsdatum'])) {
                    Zentraldatei::personMelden($datensatz);
                }

                return;
            }
            if ($datensatz instanceof Fuehrungszeugnis || $datensatz instanceof Qualifikation) {
                Zentraldatei::melden($datensatz);
            }
        });
    }

    public function deleted(Model $datensatz): void
    {
        Zentraldatei::sicher(function () use ($datensatz): void {
            if ($datensatz instanceof Person) {
                Zentraldatei::personMelden($datensatz); // im Papierkorb: Einträge verschwinden aus der Zentraldatei
            } elseif ($datensatz instanceof Fuehrungszeugnis || $datensatz instanceof Qualifikation) {
                Zentraldatei::entfernen($datensatz);
            }
        });
    }

    public function restored(Model $datensatz): void
    {
        if ($datensatz instanceof Person) {
            Zentraldatei::sicher(fn () => Zentraldatei::personMelden($datensatz));
        }
    }
}

<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungskategorie;
use App\Models\Buchungskonto;
use App\Models\Buchungsschlagwort;
use Illuminate\Database\Eloquent\Model;

/**
 * Kontenrahmen (Buchungskategorien und -konten), Schlagworte und Buchungsarten:
 * Sehen mit einem der Buchhaltungsrechte, pflegen mit „buchhaltung.buchungskonten“
 * (Munus 1: Benutzer_Buchungskonten_schreiben). Buchungsarten entstehen nur per Migration und
 * werden nie gelöscht. Eine Kategorie mit Konten lässt sich nicht löschen; nicht mehr
 * benötigte Einträge werden auf „nicht mehr aktuell“ gesetzt. Konten und Schlagworte, auf die
 * Buchungen verweisen (auch gelöschte), bleiben ebenfalls.
 */
class KontenrahmenPolicy
{
    public static function darfSehen(Benutzer $benutzer): bool
    {
        return $benutzer->darf('buchhaltung.sehen') || $benutzer->darf('buchhaltung.schreiben')
            || $benutzer->darf('buchhaltung.buchungskonten');
    }

    public function viewAny(Benutzer $benutzer): bool
    {
        return self::darfSehen($benutzer);
    }

    public function view(Benutzer $benutzer, Model $datensatz): bool
    {
        return self::darfSehen($benutzer);
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('buchhaltung.buchungskonten');
    }

    public function update(Benutzer $benutzer, Model $datensatz): bool
    {
        return $benutzer->darf('buchhaltung.buchungskonten');
    }

    public function delete(Benutzer $benutzer, Model $datensatz): bool
    {
        if ($datensatz instanceof Buchungsart) {
            return false;
        }
        if ($datensatz instanceof Buchungskategorie && $datensatz->konten()->exists()) {
            return false;
        }
        $spalte = match (true) {
            $datensatz instanceof Buchungskonto => 'buchungskonto_id',
            $datensatz instanceof Buchungsschlagwort => 'buchungsschlagwort_id',
            default => null,
        };
        if ($spalte !== null && Buchung::withTrashed()->where($spalte, $datensatz->getKey())->exists()) {
            return false;
        }

        return $benutzer->darf('buchhaltung.buchungskonten');
    }

    public function deleteAny(Benutzer $benutzer): bool
    {
        return false;
    }
}

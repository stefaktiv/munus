<?php

namespace App\Policies;

use App\Models\Benutzer;
use Illuminate\Database\Eloquent\Model;

/**
 * Stammdaten (Personen, Gemeinden, Verbände, Jugendringe, Organisationen und ihre
 * Kontaktdaten):
 * Lesen dürfen alle angemeldeten Benutzer wie in Munus 1, ändern mit „daten.aendern“,
 * löschen mit „daten.loeschen“. Gelöschte Datensätze bleiben in der Datenbank
 * (geloescht_am) und lassen sich wiederherstellen.
 */
class StammdatenPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->aktiv;
    }

    public function view(Benutzer $benutzer, Model $datensatz): bool
    {
        return $benutzer->aktiv;
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('daten.aendern');
    }

    public function update(Benutzer $benutzer, Model $datensatz): bool
    {
        return $benutzer->darf('daten.aendern');
    }

    public function delete(Benutzer $benutzer, Model $datensatz): bool
    {
        return $benutzer->darf('daten.loeschen');
    }

    public function deleteAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('daten.loeschen');
    }

    public function restore(Benutzer $benutzer, Model $datensatz): bool
    {
        return $benutzer->darf('daten.loeschen');
    }

    public function restoreAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('daten.loeschen');
    }

    /** Kontaktdaten zuordnen und Zuordnung entfernen gilt als Ändern. */
    public function attach(Benutzer $benutzer): bool
    {
        return $benutzer->darf('daten.aendern');
    }

    public function attachAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('daten.aendern');
    }

    public function detach(Benutzer $benutzer, Model $datensatz): bool
    {
        return $benutzer->darf('daten.aendern');
    }

    public function detachAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('daten.aendern');
    }

    public function forceDelete(Benutzer $benutzer, Model $datensatz): bool
    {
        return false;
    }

    public function forceDeleteAny(Benutzer $benutzer): bool
    {
        return false;
    }
}

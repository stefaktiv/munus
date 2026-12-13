<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Umsatz;

/**
 * Umsätze sehen mit einem Buchhaltungsrecht; einlesen, erfassen, ändern, löschen und verbuchen
 * mit „buchhaltung.schreiben“. Was sich im Einzelnen ändern lässt, prüft das Modell
 * (Jahressperre, Barkasse, eingelesene und verbuchte Umsätze). Endgültig gelöscht wird nie.
 */
class UmsatzPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return KontenrahmenPolicy::darfSehen($benutzer);
    }

    public function view(Benutzer $benutzer, Umsatz $umsatz): bool
    {
        return KontenrahmenPolicy::darfSehen($benutzer);
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('buchhaltung.schreiben');
    }

    public function update(Benutzer $benutzer, Umsatz $umsatz): bool
    {
        return $benutzer->darf('buchhaltung.schreiben') && ! $umsatz->trashed();
    }

    public function delete(Benutzer $benutzer, Umsatz $umsatz): bool
    {
        return $benutzer->darf('buchhaltung.schreiben') && ! $umsatz->trashed() && ! $umsatz->buchungen()->exists();
    }

    public function deleteAny(Benutzer $benutzer): bool
    {
        return false;
    }

    public function restore(Benutzer $benutzer, Umsatz $umsatz): bool
    {
        return false;
    }

    public function forceDelete(Benutzer $benutzer, Umsatz $umsatz): bool
    {
        return false;
    }
}

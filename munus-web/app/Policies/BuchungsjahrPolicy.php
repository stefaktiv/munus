<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Buchungsjahr;

/**
 * Buchungsjahre sehen alle mit einem Buchhaltungsrecht. Abschließen und wieder öffnen nur mit
 * „buchhaltung.jahresabschluss“. Gelöscht wird ein Buchungsjahr nie.
 */
class BuchungsjahrPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return KontenrahmenPolicy::darfSehen($benutzer) || $benutzer->darf('buchhaltung.jahresabschluss');
    }

    public function view(Benutzer $benutzer, Buchungsjahr $buchungsjahr): bool
    {
        return $this->viewAny($benutzer);
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('buchhaltung.jahresabschluss');
    }

    public function update(Benutzer $benutzer, Buchungsjahr $buchungsjahr): bool
    {
        return $benutzer->darf('buchhaltung.jahresabschluss');
    }

    public function delete(Benutzer $benutzer, Buchungsjahr $buchungsjahr): bool
    {
        return false;
    }

    public function deleteAny(Benutzer $benutzer): bool
    {
        return false;
    }
}

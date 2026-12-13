<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Zuwendungsbestaetigung;

/**
 * Register der Zuwendungsbestätigungen: sehen mit einem Buchhaltungsrecht; ausstellen, ersetzen
 * und zurückziehen mit „zuwendungsbestaetigungen.erstellen“. Geändert oder gelöscht wird nie.
 */
class ZuwendungsbestaetigungPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return KontenrahmenPolicy::darfSehen($benutzer);
    }

    public function view(Benutzer $benutzer, Zuwendungsbestaetigung $bestaetigung): bool
    {
        return KontenrahmenPolicy::darfSehen($benutzer);
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('zuwendungsbestaetigungen.erstellen');
    }

    public function ersetzen(Benutzer $benutzer, Zuwendungsbestaetigung $bestaetigung): bool
    {
        return $benutzer->darf('zuwendungsbestaetigungen.erstellen') && $bestaetigung->istGueltig();
    }

    public function zurueckziehen(Benutzer $benutzer, Zuwendungsbestaetigung $bestaetigung): bool
    {
        return $this->ersetzen($benutzer, $bestaetigung);
    }

    public function update(Benutzer $benutzer, Zuwendungsbestaetigung $bestaetigung): bool
    {
        return false;
    }

    public function delete(Benutzer $benutzer, Zuwendungsbestaetigung $bestaetigung): bool
    {
        return false;
    }

    public function deleteAny(Benutzer $benutzer): bool
    {
        return false;
    }
}

<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Rolle;

/** Rollen verteilen Rechte; bearbeiten daher nur mit „benutzer.verwalten“. */
class RollePolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function view(Benutzer $benutzer, Rolle $rolle): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function update(Benutzer $benutzer, Rolle $rolle): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function delete(Benutzer $benutzer, Rolle $rolle): bool
    {
        return $benutzer->darf('benutzer.verwalten') && ! $rolle->nicht_loeschbar;
    }
}

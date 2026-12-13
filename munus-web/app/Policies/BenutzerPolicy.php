<?php

namespace App\Policies;

use App\Models\Benutzer;

/** Benutzer verwalten nur mit „benutzer.verwalten“; gelöscht wird nicht, nur deaktiviert. */
class BenutzerPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function view(Benutzer $benutzer, Benutzer $anderer): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function update(Benutzer $benutzer, Benutzer $anderer): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function delete(Benutzer $benutzer, Benutzer $anderer): bool
    {
        return false;
    }
}

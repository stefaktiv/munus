<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Brieftext;

/** Brieftexte ändert die Verwaltung (Recht „kataloge.verwalten“); angelegt und gelöscht wird nicht. */
class BrieftextPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }

    public function view(Benutzer $benutzer, Brieftext $brieftext): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }

    public function create(Benutzer $benutzer): bool
    {
        return false;
    }

    public function update(Benutzer $benutzer, Brieftext $brieftext): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }

    public function delete(Benutzer $benutzer, Brieftext $brieftext): bool
    {
        return false;
    }
}

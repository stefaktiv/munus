<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Recht;

/** Rechte entstehen nur durch Migrationen; anpassbar sind Bezeichnung und Beschreibung. */
class RechtPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function view(Benutzer $benutzer, Recht $recht): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function create(Benutzer $benutzer): bool
    {
        return false;
    }

    public function update(Benutzer $benutzer, Recht $recht): bool
    {
        return $benutzer->darf('benutzer.verwalten');
    }

    public function delete(Benutzer $benutzer, Recht $recht): bool
    {
        return false;
    }
}

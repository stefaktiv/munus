<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Fuehrungszeugnis;

/**
 * Führungszeugnisse sehen nur Benutzer mit „fuehrungszeugnisse.sehen“; anlegen, ändern und
 * löschen nur mit „fuehrungszeugnisse.schreiben“. Gelöscht wird endgültig.
 */
class FuehrungszeugnisPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('fuehrungszeugnisse.sehen') || $benutzer->darf('fuehrungszeugnisse.schreiben');
    }

    public function view(Benutzer $benutzer, Fuehrungszeugnis $fuehrungszeugnis): bool
    {
        return $this->viewAny($benutzer);
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('fuehrungszeugnisse.schreiben');
    }

    public function update(Benutzer $benutzer, Fuehrungszeugnis $fuehrungszeugnis): bool
    {
        return $benutzer->darf('fuehrungszeugnisse.schreiben');
    }

    public function delete(Benutzer $benutzer, Fuehrungszeugnis $fuehrungszeugnis): bool
    {
        return $benutzer->darf('fuehrungszeugnisse.schreiben');
    }

    public function deleteAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('fuehrungszeugnisse.schreiben');
    }
}

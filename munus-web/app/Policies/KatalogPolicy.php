<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Katalog;

/** Kataloge: Bezeichnung und Beschreibung pflegen; anlegen und löschen nur das Programm. */
class KatalogPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }

    public function view(Benutzer $benutzer, Katalog $katalog): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }

    public function create(Benutzer $benutzer): bool
    {
        return false;
    }

    public function update(Benutzer $benutzer, Katalog $katalog): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }

    public function delete(Benutzer $benutzer, Katalog $katalog): bool
    {
        return false;
    }
}

<?php

namespace App\Policies;

use App\Models\Benutzer;
use Illuminate\Database\Eloquent\Model;

/**
 * Verknüpfungen (Person–Gemeinde, Person–Verband, Beziehungen usw.): Lesen dürfen alle
 * angemeldeten Benutzer. Anlegen, Ändern und Entfernen gilt als Ändern der Stammdaten
 * („daten.aendern“); eine entfernte Verknüpfung ist endgültig weg; was nur nicht mehr gilt,
 * setzt man besser auf „nicht mehr aktuell“.
 */
class VerknuepfungPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->aktiv;
    }

    public function view(Benutzer $benutzer, Model $verknuepfung): bool
    {
        return $benutzer->aktiv;
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('daten.aendern');
    }

    public function update(Benutzer $benutzer, Model $verknuepfung): bool
    {
        return $benutzer->darf('daten.aendern');
    }

    public function delete(Benutzer $benutzer, Model $verknuepfung): bool
    {
        return $benutzer->darf('daten.aendern');
    }

    public function deleteAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('daten.aendern');
    }
}

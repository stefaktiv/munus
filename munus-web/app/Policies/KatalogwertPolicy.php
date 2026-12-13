<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Katalog;
use App\Models\Katalogwert;

/**
 * Werte der Kataloge pflegen mit „kataloge.verwalten“. Die Kataloge 1, 47 und 48 sind
 * ausgenommen (Liste der Kataloge, Rechte und Rollen haben eigene Regeln).
 */
class KatalogwertPolicy
{
    private function erlaubt(Benutzer $benutzer, ?Katalogwert $wert = null): bool
    {
        return $benutzer->darf('kataloge.verwalten')
            && ($wert === null || ! in_array($wert->katalog, Katalog::NICHT_IN_KATALOGVERWALTUNG, true));
    }

    public function viewAny(Benutzer $benutzer): bool
    {
        return $this->erlaubt($benutzer);
    }

    public function view(Benutzer $benutzer, Katalogwert $wert): bool
    {
        return $this->erlaubt($benutzer, $wert);
    }

    public function create(Benutzer $benutzer): bool
    {
        return $this->erlaubt($benutzer);
    }

    public function update(Benutzer $benutzer, Katalogwert $wert): bool
    {
        return $this->erlaubt($benutzer, $wert);
    }

    public function delete(Benutzer $benutzer, Katalogwert $wert): bool
    {
        return $this->erlaubt($benutzer, $wert) && ! $wert->nicht_loeschbar;
    }
}

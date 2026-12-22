<?php

namespace App\Filament\Stammdaten;

/**
 * Listenseiten zeigen keinen Pfad („Personen / Übersicht“) über der Überschrift: Er wiederholt
 * nur die Überschrift und kostet Platz über der Liste.
 */
trait OhnePfad
{
    public function getBreadcrumbs(): array
    {
        return [];
    }
}

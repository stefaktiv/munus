<?php

namespace App\Filament\Kontaktdaten;

/**
 * Formular und Kontaktdaten als Reiter nebeneinander („Person | Adressen | Rufnummern …“)
 * statt untereinander.
 */
trait MitKontaktdatenReitern
{
    public function hasCombinedRelationManagerTabsWithContent(): bool
    {
        return true;
    }

    public function getContentTabLabel(): ?string
    {
        return static::getResource()::getModelLabel();
    }
}

<?php

namespace App\Filament\Concerns;

use App\Support\Aussperrschutz;
use Filament\Notifications\Notification;

/**
 * Für Bearbeitungsseiten: Nach dem Speichern prüfen, ob noch jemand Benutzer verwalten darf;
 * sonst die Änderung zurückrollen (das Panel arbeitet mit Transaktionen).
 */
trait MitAussperrschutz
{
    protected function afterSave(): void
    {
        if (Aussperrschutz::verletzt()) {
            Notification::make()->danger()->title('Nicht gespeichert')->body(Aussperrschutz::MELDUNG)->persistent()->send();
            $this->halt(true);
        }
    }
}

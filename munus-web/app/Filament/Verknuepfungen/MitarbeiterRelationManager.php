<?php

namespace App\Filament\Verknuepfungen;

use App\Models\Freizeit;
use Illuminate\Database\Eloquent\Model;

/**
 * Eigener Reiter „Mitarbeiter“ der Freizeit: dieselben Anmeldungen, aber nur Mitarbeiter, mit
 * Eckdaten zur Mitarbeit (Aufgaben, abweichender Zeitraum, Führungszeugnis, Kinderschutzschulung).
 */
class MitarbeiterRelationManager extends AnmeldungenRelationManager
{
    protected static bool $nurMitarbeiter = true;

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return $ownerRecord instanceof Freizeit && parent::canViewForRecord($ownerRecord, $pageClass);
    }
}

<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Buchung;

/**
 * Buchungen sehen mit einem Buchhaltungsrecht, erfassen, ändern, löschen und stornieren mit
 * „buchhaltung.schreiben“. Gesperrte Buchungen (abgeschlossenes Jahr, Zuwendungsbestätigung)
 * lassen sich nicht löschen, nur stornieren; beim Ändern bleibt nur der Zusatztext offen.
 * Gelöschte Buchungen bleiben mit Löschvermerk sichtbar, lassen sich aber weder ändern noch
 * wiederherstellen. Endgültig gelöscht wird nie.
 */
class BuchungPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return KontenrahmenPolicy::darfSehen($benutzer);
    }

    public function view(Benutzer $benutzer, Buchung $buchung): bool
    {
        return KontenrahmenPolicy::darfSehen($benutzer);
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('buchhaltung.schreiben');
    }

    public function update(Benutzer $benutzer, Buchung $buchung): bool
    {
        return $benutzer->darf('buchhaltung.schreiben') && ! $buchung->trashed();
    }

    public function delete(Benutzer $benutzer, Buchung $buchung): bool
    {
        return $benutzer->darf('buchhaltung.schreiben') && ! $buchung->trashed() && ! $buchung->istGesperrt();
    }

    public function deleteAny(Benutzer $benutzer): bool
    {
        return false;
    }

    /** Stornieren: nur gesperrte, noch nicht stornierte Buchungen, die selbst kein Storno sind. */
    public function stornieren(Benutzer $benutzer, Buchung $buchung): bool
    {
        return $benutzer->darf('buchhaltung.schreiben') && ! $buchung->trashed() && $buchung->istGesperrt()
            && $buchung->storno_von_id === null && ! $buchung->istStorniert();
    }

    public function restore(Benutzer $benutzer, Buchung $buchung): bool
    {
        return false;
    }

    public function restoreAny(Benutzer $benutzer): bool
    {
        return false;
    }

    public function forceDelete(Benutzer $benutzer, Buchung $buchung): bool
    {
        return false;
    }

    public function forceDeleteAny(Benutzer $benutzer): bool
    {
        return false;
    }
}

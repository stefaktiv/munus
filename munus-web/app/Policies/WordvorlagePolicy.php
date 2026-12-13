<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Wordvorlage;

/** Wordvorlagen pflegt die Verwaltung (Recht „kataloge.verwalten“), wie die Brieftexte. */
class WordvorlagePolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }

    public function view(Benutzer $benutzer, Wordvorlage $vorlage): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }

    public function update(Benutzer $benutzer, Wordvorlage $vorlage): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }

    public function delete(Benutzer $benutzer, Wordvorlage $vorlage): bool
    {
        return $benutzer->darf('kataloge.verwalten');
    }
}

<?php

namespace App\Policies;

use App\Models\Benutzer;
use App\Models\Protokolleintrag;

/** Das Protokoll lässt sich nur lesen. */
class ProtokolleintragPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('protokoll.sehen');
    }

    public function view(Benutzer $benutzer, Protokolleintrag $eintrag): bool
    {
        return $benutzer->darf('protokoll.sehen');
    }

    public function create(Benutzer $benutzer): bool
    {
        return false;
    }

    public function update(Benutzer $benutzer, Protokolleintrag $eintrag): bool
    {
        return false;
    }

    public function delete(Benutzer $benutzer, Protokolleintrag $eintrag): bool
    {
        return false;
    }
}

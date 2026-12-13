<?php

namespace App\Policies;

use App\Models\Benutzer;

/** Newsletter und ihre Abos pflegt, wer Newsletter versenden darf (Recht „newsletter.versenden“). */
class NewsletterPolicy
{
    public function viewAny(Benutzer $benutzer): bool
    {
        return $benutzer->darf('newsletter.versenden');
    }

    public function view(Benutzer $benutzer): bool
    {
        return $benutzer->darf('newsletter.versenden');
    }

    public function create(Benutzer $benutzer): bool
    {
        return $benutzer->darf('newsletter.versenden');
    }

    public function update(Benutzer $benutzer): bool
    {
        return $benutzer->darf('newsletter.versenden');
    }

    public function delete(Benutzer $benutzer): bool
    {
        return $benutzer->darf('newsletter.versenden');
    }
}

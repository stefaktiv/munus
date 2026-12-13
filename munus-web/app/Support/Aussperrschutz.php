<?php

namespace App\Support;

use App\Models\Benutzer;
use Illuminate\Validation\ValidationException;

/**
 * Verhindert, dass sich alle aussperren: Mindestens ein aktiver Benutzer muss das Recht
 * „benutzer.verwalten“ behalten. Wird nach jeder Änderung an Benutzern, Rollen und Rechten
 * innerhalb derselben Transaktion geprüft; schlägt die Prüfung fehl, wird zurückgerollt.
 */
class Aussperrschutz
{
    public const RECHT = 'benutzer.verwalten';

    public const MELDUNG = 'Diese Änderung ist nicht möglich: Danach hätte kein aktiver Benutzer mehr das Recht, Benutzer und Berechtigungen zu verwalten.';

    public static function verletzt(): bool
    {
        return ! Benutzer::query()->mitRecht(self::RECHT)->exists();
    }

    /** @throws ValidationException */
    public static function pruefen(): void
    {
        if (self::verletzt()) {
            throw ValidationException::withMessages(['aussperrschutz' => self::MELDUNG]);
        }
    }
}

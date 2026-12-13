<?php

namespace App\Filament\Concerns;

use App\Models\Person;
use Illuminate\Database\Eloquent\Model;

/**
 * Bei einer Person erscheint der Reiter nur, wenn er dort ausgewählt ist (oder schon etwas
 * enthält), siehe Person::zeigtReiter(). Bei anderen Datensätzen ist er immer da.
 * Welcher Reiter gemeint ist, ergibt sich aus der Beziehung (Person::REITER).
 */
trait NachPersonenreiter
{
    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        if ($ownerRecord instanceof Person) {
            $reiter = array_search(static::getRelationshipName(), array_column(Person::REITER, 1, null), true);
            $schluessel = $reiter === false ? null : array_keys(Person::REITER)[$reiter];
            if ($schluessel !== null && ! $ownerRecord->zeigtReiter($schluessel)) {
                return false;
            }
        }

        return parent::canViewForRecord($ownerRecord, $pageClass);
    }
}

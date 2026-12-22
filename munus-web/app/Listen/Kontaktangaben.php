<?php

namespace App\Listen;

use App\Models\Adresse;
use App\Models\Emailadresse;
use App\Models\Person;
use App\Models\Rufnummer;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\MorphToMany;

/**
 * Aktuelle Kontaktdaten für Listen: jeweils die zuletzt zugeordnete aktuelle Adresse,
 * Rufnummer (ohne Fax) und E-Mail-Adresse, wie in den Berichten von Munus 1.
 */
class Kontaktangaben
{
    public static function adresse(Model $inhaber): ?Adresse
    {
        /** @var Person $inhaber */
        return self::aktuell($inhaber->adressen(), 'adressen');
    }

    public static function rufnummer(Model $inhaber): ?Rufnummer
    {
        /** @var Person $inhaber */
        return self::aktuell($inhaber->rufnummern()->where('rufnummern.fax', false), 'rufnummern');
    }

    public static function mail(Model $inhaber): ?Emailadresse
    {
        /** @var Person $inhaber */
        return self::aktuell($inhaber->emailadressen(), 'emailadressen');
    }

    /** @return Adresse|Rufnummer|Emailadresse|null */
    public static function aktuell(MorphToMany $beziehung, string $tabelle): ?Model
    {
        $zuordnung = $beziehung->getTable();

        return $beziehung->wherePivot('inaktuell', false)->where("{$tabelle}.aktuell", true)
            ->reorder()->orderByDesc("{$zuordnung}.geaendert_am")->orderByDesc("{$zuordnung}.id")->first();
    }

    public static function hausnummer(Adresse $adresse): ?string
    {
        if ($adresse->hausnummer_von === null) {
            return null;
        }

        return $adresse->hausnummer_von.($adresse->hausnummer_bis ? '–'.$adresse->hausnummer_bis : '');
    }

    /** z. B. „Musterstraße 1b“ */
    public static function strasseNr(?Adresse $adresse): ?string
    {
        return $adresse ? trim($adresse->strasse.' '.self::hausnummer($adresse).($adresse->hausnummer_zusatz ?? '')) ?: null : null;
    }

    /** z. B. „77777 Musterstadt“ */
    public static function plzOrt(?Adresse $adresse): ?string
    {
        return $adresse ? trim($adresse->plz.' '.$adresse->ort) ?: null : null;
    }

    /** z. B. „(07777) 123456“ */
    public static function telefon(?Rufnummer $rufnummer): ?string
    {
        return $rufnummer ? trim(($rufnummer->vorwahl ? '('.$rufnummer->vorwahl.') ' : '').$rufnummer->rufnummer
            .($rufnummer->durchwahl ? '-'.$rufnummer->durchwahl : '')) : null;
    }
}

<?php

namespace App\Versand;

use App\Models\Adresse;
use Illuminate\Database\Eloquent\Model;

/**
 * Postanschrift eines Inhabers (Person, Gemeinde, Verband …) für Etiketten, Umschläge und
 * Zuwendungsbestätigungen: die zuletzt geänderte aktuelle Adresse mit aktueller Zuordnung.
 * Zeilen nach DIN 5008: Zusatz (z. B. „c/o …“), Straße und Hausnummer, Ort.
 */
class Anschrift
{
    /** @return list<string>|null null ohne gültige Anschrift */
    public static function zeilen(Model $inhaber, bool $newslettersperreBeachten = false): ?array
    {
        $adresse = self::adresse($inhaber, $newslettersperreBeachten);
        if ($adresse === null || blank($adresse->ortszeile())) {
            return null;
        }

        return array_values(array_filter([$adresse->zusatz, $adresse->strasseUndNummer(), $adresse->ortszeile()], fn ($z) => filled($z)));
    }

    public static function adresse(Model $inhaber, bool $newslettersperreBeachten = false): ?Adresse
    {
        if (! method_exists($inhaber, 'adressen')) {
            return null;
        }
        $beziehung = $inhaber->adressen();
        $tabelle = $beziehung->getTable();

        /** @var Adresse|null */
        return $beziehung->wherePivot('inaktuell', false)->where('adressen.aktuell', true)
            ->when($newslettersperreBeachten, fn ($q) => $q->where('adressen.newslettersperre', false))
            ->reorder()->orderByDesc($tabelle.'.geaendert_am')->orderByDesc($tabelle.'.id')->first();
    }

    /** Aktuelle E-Mail-Adresse (zuletzt geändert), wahlweise ohne Newsletter- oder Geburtstagssperre. */
    public static function mailadresse(Model $inhaber, bool $newslettersperreBeachten = false, bool $geburtstagssperreBeachten = false): ?string
    {
        if (! method_exists($inhaber, 'emailadressen')) {
            return null;
        }
        $beziehung = $inhaber->emailadressen();
        $tabelle = $beziehung->getTable();

        return $beziehung->wherePivot('inaktuell', false)->where('emailadressen.aktuell', true)
            ->when($newslettersperreBeachten, fn ($q) => $q->where('emailadressen.newslettersperre', false))
            ->when($geburtstagssperreBeachten, fn ($q) => $q->where('emailadressen.sperre_geburtstagsmails', false))
            ->reorder()->orderByDesc($tabelle.'.geaendert_am')->orderByDesc($tabelle.'.id')->value('emailadressen.adresse');
    }

    /** Einzeilig für die Absenderangabe, z. B. „Musterjugendverband e.V. · Musterstraße 1 · 77777 Musterstadt“ */
    public static function einzeilig(string $name, Model $inhaber): string
    {
        return implode(' · ', [$name, ...(self::zeilen($inhaber) ?? [])]);
    }
}

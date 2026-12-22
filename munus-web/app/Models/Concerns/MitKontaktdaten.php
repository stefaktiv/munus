<?php

namespace App\Models\Concerns;

use App\Models\Adresse;
use App\Models\Emailadresse;
use App\Models\Kontaktdatum;
use App\Models\Konto;
use App\Models\Pivots\AdresseInhaber;
use App\Models\Pivots\EmailadresseInhaber;
use App\Models\Pivots\KontoInhaber;
use App\Models\Pivots\RufnummerInhaber;
use App\Models\Relations\InhaberZuordnung;
use App\Models\Rufnummer;
use Illuminate\Database\Eloquent\Relations\MorphToMany;

/**
 * Adressen, Rufnummern, E-Mail-Adressen und Konten eines Inhabers (Person, Gemeinde, Verband,
 * Jugendring, Organisation).
 */
trait MitKontaktdaten
{
    public static function bootMitKontaktdaten(): void
    {
        // Endgültiges Löschen entfernt auch die Zuordnungen (gibt es in der Oberfläche nicht).
        static::forceDeleted(function (self $inhaber): void {
            foreach (['adressen', 'rufnummern', 'emailadressen', 'konten'] as $art) {
                $inhaber->{$art}()->detach();
            }
        });
    }

    public function adressen(): MorphToMany
    {
        return $this->kontaktdaten(Adresse::class, AdresseInhaber::class, 'adressen');
    }

    public function rufnummern(): MorphToMany
    {
        return $this->kontaktdaten(Rufnummer::class, RufnummerInhaber::class, 'rufnummern');
    }

    public function emailadressen(): MorphToMany
    {
        return $this->kontaktdaten(Emailadresse::class, EmailadresseInhaber::class, 'emailadressen');
    }

    public function konten(): MorphToMany
    {
        return $this->kontaktdaten(Konto::class, KontoInhaber::class, 'konten');
    }

    private function kontaktdaten(string $klasse, string $zuordnung, string $name): MorphToMany
    {
        /** @var Kontaktdatum $kontakt */
        $kontakt = new $klasse;
        $relation = new InhaberZuordnung($kontakt->newQuery(), $this, 'inhaber', $klasse::zuordnungstabelle(),
            'inhaber_id', $klasse::ART.'_id', $this->getKeyName(), $kontakt->getKeyName(), $name);

        return $relation
            ->using($zuordnung)
            ->withPivot(['zuordnung_quelle', 'zuordnung_hinweis', 'inaktuell', 'inaktuell_seit']);
    }
}

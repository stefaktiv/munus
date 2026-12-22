<?php

namespace App\Models;

use App\Models\Pivots\Kontaktzuordnung;
use App\Models\Relations\InhaberZuordnung;
use Illuminate\Database\Eloquent\Relations\MorphToMany;
use Illuminate\Database\Eloquent\Relations\Relation;
use Illuminate\Support\Facades\DB;

/**
 * Gemeinsame Grundlage von Adresse, Rufnummer, E-Mail-Adresse und Konto. Jedes Kontaktdatum ist
 * ein eigener Datensatz und kann mehreren Inhabern zugeordnet sein (Tabelle <ART>_inhaber).
 */
abstract class Kontaktdatum extends Modell
{
    /** Kurzname, z. B. „adresse“; ergibt die Zuordnungstabelle adresse_inhaber. */
    public const ART = '';

    /** Name der Rückbeziehung je Inhabertyp (für „Vorhandene zuordnen“). */
    public const RUECKBEZIEHUNGEN = [
        'person' => 'personen', 'gemeinde' => 'gemeinden', 'verband' => 'verbaende',
        'jugendring' => 'jugendringe', 'organisation' => 'organisationen',
    ];

    public function personen(): MorphToMany
    {
        return $this->inhaber(Person::class, 'personen');
    }

    public function gemeinden(): MorphToMany
    {
        return $this->inhaber(Gemeinde::class, 'gemeinden');
    }

    public function verbaende(): MorphToMany
    {
        return $this->inhaber(Verband::class, 'verbaende');
    }

    public function jugendringe(): MorphToMany
    {
        return $this->inhaber(Jugendring::class, 'jugendringe');
    }

    public function organisationen(): MorphToMany
    {
        return $this->inhaber(Organisation::class, 'organisationen');
    }

    private function inhaber(string $klasse, string $name): MorphToMany
    {
        $inhaber = new $klasse;

        return new InhaberZuordnung($inhaber->newQuery(), $this, 'inhaber', static::zuordnungstabelle(),
            static::ART.'_id', 'inhaber_id', $this->getKeyName(), $inhaber->getKeyName(), $name, true);
    }

    /** @return class-string<Kontaktzuordnung> */
    abstract public static function zuordnungsklasse(): string;

    /**
     * Wie in Munus 1: Besteht ein Kontaktdatum nicht mehr (aktuell = nein), wird es bei allen
     * Inhabern auf „nicht mehr aktuell“ gesetzt.
     */
    protected static function booted(): void
    {
        static::updated(function (Kontaktdatum $kontakt): void {
            if ($kontakt->wasChanged('aktuell') && ! $kontakt->getAttribute('aktuell')) {
                $kontakt::zuordnungsklasse()::query()->where(static::ART.'_id', $kontakt->getKey())
                    ->where('inaktuell', false)->get()
                    ->each(fn (Kontaktzuordnung $z) => $z->update(['inaktuell' => true]));
            }
        });
    }

    /** Kurze, lesbare Form für Listen und Protokoll. */
    abstract public function bezeichnung(): string;

    public static function zuordnungstabelle(): string
    {
        return static::ART.'_inhaber';
    }

    /**
     * Bezeichnungen aller Inhaber, z. B. „Person: Mustermann, Max“; ein Inhaber kann
     * ausgelassen werden (der gerade angezeigte).
     *
     * @return list<string>
     */
    public function inhaberliste(?Modell $ausser = null): array
    {
        return array_map(fn (array $i): string => $i['art'].': '.$i['name'], $this->inhabereintraege($ausser));
    }

    /**
     * Inhaber mit Art (Person, Gemeinde …) und Namen, ohne den angegebenen.
     *
     * @return list<array{typ: string, art: string, name: string}>
     */
    public function inhabereintraege(?Modell $ausser = null): array
    {
        $liste = [];
        $zeilen = DB::table(static::zuordnungstabelle())->where(static::ART.'_id', $this->getKey())
            ->orderBy('inhaber_typ')->orderBy('inhaber_id')->get(['inhaber_typ', 'inhaber_id']);

        foreach ($zeilen as $zeile) {
            $klasse = Relation::getMorphedModel($zeile->inhaber_typ);
            if ($ausser !== null && $ausser->getMorphClass() === $zeile->inhaber_typ && $ausser->getKey() == $zeile->inhaber_id) {
                continue;
            }
            $inhaber = $klasse ? $klasse::query()->withoutGlobalScopes()->find($zeile->inhaber_id) : null;
            $liste[] = ['typ' => $zeile->inhaber_typ, 'art' => config('munus.inhabertypen.'.$zeile->inhaber_typ, $zeile->inhaber_typ),
                'name' => $inhaber?->protokollhinweis() ?? '(nicht mehr vorhanden)'];
        }

        return $liste;
    }

    public function protokollhinweis(): string
    {
        return $this->bezeichnung();
    }

    /** Ohne Inhaber hat ein Kontaktdatum keinen Sinn mehr und wird gelöscht. */
    public function loeschenWennOhneInhaber(): void
    {
        if (! DB::table(static::zuordnungstabelle())->where(static::ART.'_id', $this->getKey())->exists()) {
            $this->delete();
        }
    }
}

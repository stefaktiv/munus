<?php

namespace App\Models\Pivots;

use App\Models\Concerns\MitBearbeiter;
use App\Models\Concerns\MitZuordnungsprotokoll;
use App\Models\Kontaktdatum;
use Illuminate\Database\Eloquent\Relations\MorphPivot;
use Illuminate\Database\Eloquent\Relations\Relation;

/**
 * Zuordnung einer Adresse, Rufnummer, E-Mail-Adresse oder eines Kontos zu einem Inhaber
 * (Person, Gemeinde, Verband, Jugendring, Organisation). Munus 1: PersAdr, PersTel,
 * PersEmail, PersKto.
 *
 * @property string $inhaber_typ
 * @property int $inhaber_id
 * @property bool $inaktuell
 * @property string|null $zuordnung_hinweis
 */
abstract class Kontaktzuordnung extends MorphPivot
{
    use MitBearbeiter, MitZuordnungsprotokoll;

    public const CREATED_AT = 'angelegt_am';

    public const UPDATED_AT = 'geaendert_am';

    public $incrementing = true;

    public $timestamps = false;

    /** @return class-string<Kontaktdatum> */
    abstract protected function kontaktklasse(): string;

    protected function casts(): array
    {
        return ['inaktuell' => 'boolean', 'inaktuell_seit' => 'datetime'];
    }

    protected static function booted(): void
    {
        static::deleting(fn (Kontaktzuordnung $z) => $z->zuordnungsIdErgaenzen());

        // „inaktuell seit“ wird beim Umschalten automatisch gesetzt bzw. geleert.
        static::saving(function (Kontaktzuordnung $z): void {
            // Zeitstempel selbst setzen: Laravel tut es bei Zuordnungen nur mit withTimestamps(),
            // das aber gleichnamige Spalten des Kontaktdatums im Formular überdecken würde.
            $z->angelegt_am ??= now();
            $z->geaendert_am = now();
            $z->zuordnungsIdErgaenzen();
            if ($z->isDirty('inaktuell')) {
                $z->inaktuell_seit = $z->inaktuell ? now() : null;
            }
        });
    }

    /**
     * Filament und Laravel laden Zuordnungen ohne eigene ID; für Protokoll und Änderungen wird
     * sie nachgeschlagen.
     */
    protected function zuordnungsIdErgaenzen(): void
    {
        if ($this->getKey() !== null || ! $this->exists) {
            return;
        }
        $klasse = $this->kontaktklasse();
        $this->setAttribute('id', static::query()->where($klasse::ART.'_id', $this->getAttribute($klasse::ART.'_id'))
            ->where('inhaber_typ', $this->inhaber_typ)->where('inhaber_id', $this->inhaber_id)->value('id'));
        $this->syncOriginalAttribute('id');
    }

    protected function hinweis(): string
    {
        $klasse = Relation::getMorphedModel($this->inhaber_typ);
        $inhaber = $klasse ? $klasse::query()->withoutGlobalScopes()->find($this->inhaber_id) : null;
        $klasse = $this->kontaktklasse();
        $kontakt = $klasse::query()->find($this->getAttribute($klasse::ART.'_id'));

        return ($inhaber?->protokollhinweis() ?? '?').': '.($kontakt?->bezeichnung() ?? '?');
    }
}

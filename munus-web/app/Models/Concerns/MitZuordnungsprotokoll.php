<?php

namespace App\Models\Concerns;

use App\Models\Protokolleintrag;
use Illuminate\Support\Facades\Auth;

/**
 * Protokolliert Zuordnungen (Zeilen in Zuordnungstabellen): Zuordnen, Ändern und Entfernen.
 * Die Klasse liefert mit hinweis() eine lesbare Beschreibung, z. B. „Admin Munus: Verwaltung“.
 */
trait MitZuordnungsprotokoll
{
    public static function bootMitZuordnungsprotokoll(): void
    {
        static::created(fn (self $z) => $z->zuordnungProtokollieren(Protokolleintrag::ZUGEORDNET, $z->getAttributes()));
        static::updated(fn (self $z) => $z->zuordnungProtokollieren(Protokolleintrag::GEAENDERT, $z->getChanges(), $z->getPrevious()));
        static::deleted(fn (self $z) => $z->zuordnungProtokollieren(Protokolleintrag::ENTFERNT, $z->getAttributes()));
    }

    /**
     * @param  array<string, mixed>  $neu
     * @param  array<string, mixed>  $alt
     */
    protected function zuordnungProtokollieren(string $aktion, array $neu, array $alt = []): void
    {
        $ausgelassen = ['id', 'angelegt_am', 'geaendert_am', 'angelegt_von', 'geaendert_von'];
        $werte = array_diff_key($neu, array_flip($ausgelassen));

        if ($aktion === Protokolleintrag::GEAENDERT) {
            if ($werte === []) {
                return;
            }
            foreach ($werte as $feld => $wert) {
                $werte[$feld] = ['alt' => $alt[$feld] ?? null, 'neu' => $wert];
            }
        }

        Protokolleintrag::query()->create([
            'zeitpunkt' => now(),
            'benutzer_id' => Auth::id(),
            'aktion' => $aktion,
            'tabelle' => $this->getTable(),
            'datensatz_id' => $this->getKey(),
            'aenderungen' => $werte,
            'hinweis' => $this->hinweis(),
        ]);
    }

    /** Lesbare Beschreibung der Zuordnung für das Protokoll. */
    abstract protected function hinweis(): string;
}

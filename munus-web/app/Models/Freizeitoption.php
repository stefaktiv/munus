<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * Option einer Freizeit (Munus 1: Freizeitoptionen), z. B. „Zimmerwunsch“ oder „T-Shirt-Größe“.
 * Die Auswahlmöglichkeiten sind Ressourcen der Kategorie 200; jede Person wählt je Option genau
 * eine davon (wie in Munus 1, anzahl_pro_person ist immer 1). Plätze, Geschlecht, Zielgruppe und
 * Aufpreis stehen an der Auswahlmöglichkeit. Eine Vorlage lässt sich in andere Freizeiten
 * übernehmen.
 *
 * @property int $id
 * @property int $freizeit_id
 * @property string $titel
 * @property int $anzahl_pro_person
 * @property bool $vorlage
 * @property bool $aktuell
 */
class Freizeitoption extends Modell
{
    protected $table = 'freizeitoptionen';

    protected $fillable = ['freizeit_id', 'titel', 'beschreibung', 'anzahl_pro_person', 'vorlage', 'aktuell',
        'online', 'oberste_auswahl_standard'];

    protected $attributes = ['anzahl_pro_person' => 1, 'aktuell' => true, 'online' => true];

    protected function casts(): array
    {
        return ['anzahl_pro_person' => 'integer', 'vorlage' => 'boolean', 'aktuell' => 'boolean', 'online' => 'boolean',
            'oberste_auswahl_standard' => 'boolean'];
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class)->withTrashed();
    }

    public function ressourcen(): HasMany
    {
        return $this->hasMany(Ressource::class)->orderBy('sortierung')->orderBy('titel');
    }

    /** Anmeldungen der Freizeit, zu der die Option gehört (Reiter „Personen“ der Option). */
    public function anmeldungen(): HasMany
    {
        return $this->hasMany(Anmeldung::class, 'freizeit_id', 'freizeit_id');
    }

    /** Übernimmt die Option mit ihren Auswahlmöglichkeiten in eine andere Freizeit. */
    public function kopierenNach(Freizeit $freizeit): self
    {
        $kopie = $freizeit->optionen()->create([...$this->only(['titel', 'beschreibung', 'online', 'oberste_auswahl_standard']), 'vorlage' => false]);
        foreach ($this->ressourcen as $ressource) {
            $kopie->ressourcen()->create([
                ...$ressource->only(['kategorie', 'titel', 'beschreibung', 'sortierung', 'zielgruppe', 'max_gesamt',
                    'geschlecht_egal', 'max_maennlich', 'max_weiblich', 'nur_maennlich', 'nur_weiblich', 'aufpreis', 'aktuell', 'online_gesperrt']),
                'freizeit_id' => $freizeit->id,
            ]);
        }

        return $kopie;
    }

    /** Die gewählte Auswahlmöglichkeit einer Anmeldung (aktuelle Zuordnung) */
    public function auswahlVon(Anmeldung $anmeldung): ?Ressource
    {
        return $this->ressourcen->first(fn (Ressource $r): bool => $anmeldung->zuordnungen
            ->where('inaktuell', false)->contains('ressource_id', $r->id));
    }

    public function protokollhinweis(): string
    {
        return ($this->freizeit?->protokollhinweis() ?? '?').': '.$this->titel;
    }
}

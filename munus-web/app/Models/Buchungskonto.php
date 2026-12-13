<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Buchungskonto (Munus 1: Buchungskonten). Die Kontonummer ist vierstellig aus der Nummer
 * der Kategorie und der eigenen Nummer, z. B. 4121.
 *
 * @property int $id
 * @property int $buchungskategorie_id
 * @property int $nummer
 * @property string $titel
 * @property string|null $zusatztext
 * @property bool $ausserhalb_euer
 * @property bool $aktuell
 */
class Buchungskonto extends Modell
{
    protected $table = 'buchungskonten';

    protected $fillable = ['buchungskategorie_id', 'nummer', 'titel', 'zusatztext', 'ausserhalb_euer', 'aktuell'];

    protected $attributes = ['ausserhalb_euer' => false, 'aktuell' => true];

    protected function casts(): array
    {
        return ['nummer' => 'integer', 'ausserhalb_euer' => 'boolean', 'aktuell' => 'boolean'];
    }

    public function kategorie(): BelongsTo
    {
        return $this->belongsTo(Buchungskategorie::class, 'buchungskategorie_id');
    }

    /** Liegt das Konto selbst oder seine ganze Kategorie außerhalb der EÜR? */
    public function ausserhalbEuer(): bool
    {
        return $this->ausserhalb_euer || $this->kategorie->ausserhalb_euer;
    }

    /** Bedingung für Konten innerhalb der EÜR (z. B. für whereHas). */
    public static function inEuer(Builder $query): void
    {
        $query->where('ausserhalb_euer', false)->whereHas('kategorie', fn (Builder $k) => $k->where('ausserhalb_euer', false));
    }

    /** Vierstellige Kontonummer, z. B. „4121“ */
    public function kontonummer(): string
    {
        return sprintf('%02d%02d', $this->kategorie->nummer, $this->nummer);
    }

    /** z. B. „4121 Portokosten“ */
    public function bezeichnung(): string
    {
        return $this->kontonummer().' '.$this->titel;
    }

    public function protokollhinweis(): string
    {
        return 'Buchungskonto '.$this->bezeichnung();
    }
}

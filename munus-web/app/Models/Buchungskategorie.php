<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * Kategorie des Kontenrahmens (Munus 1: Buchungskategorien), zweistellig nummeriert. In
 * Kategorien mit „freizeiten“ wirken die Freizeiten als Unterkonten. Kategorien
 * „außerhalb der EÜR“ nehmen Umbuchungen auf, die nicht in die Einnahmen-Überschuss-Rechnung
 * eingehen.
 *
 * @property int $id
 * @property int $nummer
 * @property string $titel
 * @property string|null $zusatztext
 * @property bool $freizeiten
 * @property bool $ausserhalb_euer
 * @property bool $aktuell
 */
class Buchungskategorie extends Modell
{
    protected $table = 'buchungskategorien';

    protected $fillable = ['nummer', 'titel', 'zusatztext', 'freizeiten', 'ausserhalb_euer', 'aktuell'];

    protected $attributes = ['freizeiten' => false, 'ausserhalb_euer' => false, 'aktuell' => true];

    protected function casts(): array
    {
        return ['nummer' => 'integer', 'freizeiten' => 'boolean', 'ausserhalb_euer' => 'boolean', 'aktuell' => 'boolean'];
    }

    public function konten(): HasMany
    {
        return $this->hasMany(Buchungskonto::class)->orderBy('nummer');
    }

    /** z. B. „41 Verwaltung, Organisation“ */
    public function bezeichnung(): string
    {
        return sprintf('%02d %s', $this->nummer, $this->titel);
    }

    public function protokollhinweis(): string
    {
        return 'Buchungskategorie '.$this->bezeichnung();
    }
}

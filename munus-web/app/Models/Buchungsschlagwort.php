<?php

namespace App\Models;

/**
 * Schlagwort für Buchungen (Munus 1: Buchungsschlagworte), z. B. „Sozialfonds“. Fasst
 * Buchungen über Konten und Freizeiten hinweg zusammen.
 *
 * @property int $id
 * @property string $titel
 * @property string|null $beschreibung
 * @property bool $aktuell
 */
class Buchungsschlagwort extends Modell
{
    protected $table = 'buchungsschlagworte';

    protected $fillable = ['titel', 'beschreibung', 'aktuell'];

    protected $attributes = ['aktuell' => true];

    protected function casts(): array
    {
        return ['aktuell' => 'boolean'];
    }

    public function protokollhinweis(): string
    {
        return 'Buchungsschlagwort '.$this->titel;
    }
}

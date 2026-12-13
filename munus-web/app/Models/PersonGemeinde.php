<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * Person in einer Gemeinde (Munus 1: PersGmd): Mitglied, Freundesliste, Besucher und die
 * Aufgaben in der Gemeinde (Munus 1: PersGmd_Mitarbeiter).
 */
class PersonGemeinde extends Verknuepfung
{
    public const SEITEN = ['person_id' => [Person::class, 'person'], 'gemeinde_id' => [Gemeinde::class, 'gemeinde']];

    protected $table = 'person_gemeinde';

    protected $fillable = ['person_id', 'gemeinde_id', 'mitglied', 'mitglied_seit', 'freundesliste',
        'freundesliste_seit', 'dauerbesuch', 'sonstige_aufgabe', 'quelle', 'hinweistext', 'inaktuell', 'inaktuell_seit',
        'rueckmeldecode', 'aktualisierung_angefragt_am', 'aktualisierung_bestaetigt_am'];

    protected $hidden = ['rueckmeldecode'];

    protected function casts(): array
    {
        return [
            'mitglied' => 'boolean', 'mitglied_seit' => 'date', 'freundesliste' => 'boolean',
            'freundesliste_seit' => 'date', 'dauerbesuch' => 'boolean', 'inaktuell' => 'boolean', 'inaktuell_seit' => 'date',
            'aktualisierung_angefragt_am' => 'datetime', 'aktualisierung_bestaetigt_am' => 'date',
        ];
    }

    public function person(): BelongsTo
    {
        return $this->belongsTo(Person::class)->withTrashed();
    }

    public function gemeinde(): BelongsTo
    {
        return $this->belongsTo(Gemeinde::class)->withTrashed();
    }

    public function aufgaben(): HasMany
    {
        return $this->hasMany(PersonGemeindeAufgabe::class, 'person_gemeinde_id');
    }

    public function rueckmeldungen(): HasMany
    {
        return $this->hasMany(Mitarbeiterrueckmeldung::class, 'person_gemeinde_id');
    }

    /** z. B. ['Mitglied', 'Freundesliste'] */
    public function arten(): array
    {
        return array_keys(array_filter(['Mitglied' => $this->mitglied, 'Freundesliste' => $this->freundesliste,
            'besucht die Gemeinde' => $this->dauerbesuch]));
    }
}

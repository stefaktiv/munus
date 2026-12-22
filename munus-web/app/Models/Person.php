<?php

namespace App\Models;

use App\Models\Concerns\MitKontaktdaten;
use App\Models\Pivots\KalendereintragPerson;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;

/**
 * Person (Munus 1: Personen). Religion und Krankheiten werden verschlüsselt gespeichert;
 * in ihnen kann nicht gesucht oder sortiert werden.
 *
 * @property int $id
 * @property string $nachname
 * @property string|null $vorname
 * @property string|null $rufname
 * @property Carbon|null $geburtsdatum
 * @property bool $anonymisiert
 * @property Carbon|null $daten_reduziert_am
 * @property Carbon|null $anonymisiert_am
 * @property Carbon|null $geloescht_am
 */
class Person extends Modell
{
    use MitKontaktdaten, SoftDeletes;

    public const KATALOG_LAND = 10;

    public const KATALOG_RELIGION = 11;

    public const KATALOG_GESCHLECHT = 23;

    /** Katalog 23 */
    public const GESCHLECHT_MAENNLICH = 10;

    public const GESCHLECHT_WEIBLICH = 20;

    /**
     * Reiter, die bei einer Person ein- und ausgeblendet werden können: Schlüssel => [Bezeichnung,
     * Beziehung]. Der Reiter „Person“ (das Formular) ist immer da.
     */
    public const REITER = [
        'adressen' => ['Adressen', 'adressen'],
        'rufnummern' => ['Rufnummern', 'rufnummern'],
        'emailadressen' => ['E-Mail-Adressen', 'emailadressen'],
        'konten' => ['Konten', 'konten'],
        'gemeinden' => ['Gemeinden', 'personGemeinde'],
        'verbaende' => ['Verbände', 'personVerband'],
        'jugendringe' => ['Jugendringe', 'personJugendring'],
        'organisationen' => ['Organisationen', 'personOrganisation'],
        'beziehungen' => ['Beziehungen', 'beziehungen'],
        'freizeiten' => ['Freizeiten', 'anmeldungen'],
        'qualifikationen' => ['Qualifikationen', 'qualifikationen'],
        'termine' => ['Termine', 'kalendereintraege'],
    ];

    protected $table = 'personen';

    protected $fillable = ['nachname', 'vorname', 'weitere_vornamen', 'rufname', 'geburtsname', 'geburtsdatum',
        'geburtsort', 'geburtsland', 'geschlecht', 'religion', 'krankheiten', 'hinweistext',
        'freizeitsperre', 'zwilling', 'geburtstag_im_kalender', 'reiter'];

    protected function casts(): array
    {
        return [
            'geburtsdatum' => 'date', 'geburtsland' => 'integer', 'geschlecht' => 'integer',
            'religion' => 'encrypted', 'krankheiten' => 'encrypted',
            'freizeitsperre' => 'boolean', 'zwilling' => 'boolean', 'geburtstag_im_kalender' => 'boolean',
            'anonymisiert' => 'boolean', 'reiter' => 'array',
            'daten_reduziert_am' => 'datetime', 'anonymisiert_am' => 'datetime',
        ];
    }

    public function buchungen(): HasMany
    {
        return $this->hasMany(Buchung::class);
    }

    /** Mit Buchungen, die in die EÜR eingehen, lässt sich der Datensatz nicht löschen. */
    protected static function booted(): void
    {
        static::deleting(function (self $datensatz): void {
            if (! $datensatz->isForceDeleting() && ($grund = Buchung::loeschsperre($datensatz)) !== null) {
                throw ValidationException::withMessages(['loeschen' => $grund]);
            }
        });
    }

    /** z. B. „Mustermann, Max“ */
    public function name(): string
    {
        return $this->nachname.($this->vorname ? ', '.$this->vorname : '');
    }

    /** Auswahl für Formulare: Schlüssel => Bezeichnung @return array<string, string> */
    public static function reiterauswahl(): array
    {
        return array_map(fn (array $reiter): string => $reiter[0], self::REITER);
    }

    /** Standardreiter aus den Einstellungen, in der Reihenfolge von REITER. @return list<string> */
    public static function standardreiter(): array
    {
        $standard = (array) Einstellung::wert(Einstellung::STANDARDREITER);

        return array_values(array_filter(array_keys(self::REITER), fn (string $r): bool => in_array($r, $standard, true)));
    }

    /** Ausgewählte Reiter dieser Person; ohne eigene Auswahl der Standard. @return list<string> */
    public function ausgewaehlteReiter(): array
    {
        return $this->reiter === null ? self::standardreiter() : array_values($this->reiter);
    }

    /**
     * Wird der Reiter angezeigt? Ja, wenn er ausgewählt ist oder schon etwas enthält, damit nie
     * etwas unbemerkt verschwindet. Bei einer neuen Person gibt es noch keine Reiter.
     */
    public function zeigtReiter(string $reiter): bool
    {
        if (in_array($reiter, $this->ausgewaehlteReiter(), true)) {
            return true;
        }
        $beziehung = self::REITER[$reiter][1] ?? null;

        return $beziehung !== null && $this->exists && $this->{$beziehung}()->exists();
    }

    /** Für Auswahllisten, z. B. „Mustermann, Max (01.02.2003)“ */
    public function auswahltext(): string
    {
        return $this->name().($this->geburtsdatum ? ' ('.$this->geburtsdatum->format('d.m.Y').')' : '');
    }

    public function alter(): ?int
    {
        return $this->geburtsdatum?->age;
    }

    /** @param  Builder<static>  $query */
    public function scopeNichtAnonymisiert(Builder $query): void
    {
        $query->where('anonymisiert', false);
    }

    // Verknüpfungen

    public function personGemeinde(): HasMany
    {
        return $this->hasMany(PersonGemeinde::class, 'person_id');
    }

    public function personVerband(): HasMany
    {
        return $this->hasMany(PersonVerband::class, 'person_id');
    }

    public function personJugendring(): HasMany
    {
        return $this->hasMany(PersonJugendring::class, 'person_id');
    }

    public function personOrganisation(): HasMany
    {
        return $this->hasMany(PersonOrganisation::class, 'person_id');
    }

    public function beziehungen(): HasMany
    {
        return $this->hasMany(PersonBeziehung::class, 'person_id');
    }

    public function anmeldungen(): HasMany
    {
        return $this->hasMany(Anmeldung::class);
    }

    public function fuehrungszeugnisse(): HasMany
    {
        return $this->hasMany(Fuehrungszeugnis::class)->orderByDesc('ausgestellt_am');
    }

    public function qualifikationen(): HasMany
    {
        return $this->hasMany(Qualifikation::class)->orderBy('art');
    }

    /** Einträge im Kalender, mit denen die Person verknüpft ist (Munus 1: KalVerknüpfung) */
    public function kalendereintraege(): BelongsToMany
    {
        return $this->belongsToMany(Kalendereintrag::class, 'kalendereintrag_person', 'person_id', 'kalendereintrag_id')
            ->using(KalendereintragPerson::class)->withPivot('id');
    }

    public function protokollhinweis(): string
    {
        return $this->name();
    }
}

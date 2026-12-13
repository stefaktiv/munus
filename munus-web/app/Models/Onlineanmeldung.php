<?php

namespace App\Models;

use App\Models\Concerns\MitBearbeiter;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Abgeholte Onlineanmeldung im Eingangskorb (Stufe A3, Munus 1: Tabelle XML). Sie bleibt nur
 * bis zur Übernahme oder bis sie verworfen wird. Kein Änderungsprotokoll, damit keine
 * Personendaten im Protokoll zurückbleiben; die Religion wird verschlüsselt gespeichert.
 *
 * @property int $id
 * @property int $online_id
 * @property int|null $freizeit_id
 * @property int $status
 * @property string $nachname
 * @property string|null $vorname
 * @property Carbon|null $geburtsdatum
 * @property int|null $geschlecht
 * @property array<int, array{option_id: int, option: string, ressource_id: int, ressource: string}>|null $optionen
 * @property array<int, array{beschreibung: string, wert: string}>|null $optionsfelder
 */
class Onlineanmeldung extends Model
{
    use MitBearbeiter;

    public const CREATED_AT = 'angelegt_am';

    public const UPDATED_AT = 'geaendert_am';

    /** Vorschläge zur Person */
    public const VORSCHLAEGE = [
        'vorhanden' => ['Person vorhanden', 'success'],
        'neu' => ['neue Person', 'info'],
        'aehnlich' => ['ähnliche Personen', 'warning'],
        'mehrere' => ['mehrere Treffer', 'danger'],
    ];

    protected $table = 'onlineanmeldungen';

    protected $guarded = ['id'];

    protected function casts(): array
    {
        return [
            'geburtsdatum' => 'date', 'angemeldet_am' => 'datetime', 'religion' => 'encrypted',
            'status' => 'integer', 'geschlecht' => 'integer', 'aufmerksam' => 'integer',
            'gruppenleiter' => 'boolean', 'geschwisterrabatt' => 'boolean',
            'optionen' => 'array', 'optionsfelder' => 'array',
        ];
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class);
    }

    public function name(): string
    {
        return trim($this->vorname.' '.$this->nachname);
    }

    public function istMitarbeiter(): bool
    {
        return $this->status >= Anmeldung::STATUS_MITARBEITER;
    }

    /**
     * Personen mit gleichem Nachnamen, Vornamen, Geburtsdatum und Geschlecht (Munus 1:
     * Prod_Insert_Anmeldung_IDs_ergänzen). Anonymisierte und gelöschte Personen zählen nicht.
     *
     * @return Collection<int, Person>
     */
    public function gleichePersonen(): Collection
    {
        if (blank($this->nachname) || blank($this->vorname) || $this->geburtsdatum === null || $this->geschlecht === null) {
            return new Collection;
        }

        return Person::query()->nichtAnonymisiert()
            ->where('nachname', $this->nachname)->where('vorname', $this->vorname)
            ->whereDate('geburtsdatum', $this->geburtsdatum)->where('geschlecht', $this->geschlecht)
            ->orderBy('id')->limit(10)->get();
    }

    /**
     * Ähnliche Personen als Hinweis: gleiches Geburtsdatum und gleicher Nach- oder Vorname, oder
     * gleicher Nach- und Vorname bei anderem oder fehlendem Geburtsdatum.
     *
     * @return Collection<int, Person>
     */
    public function aehnlichePersonen(): Collection
    {
        $gleiche = $this->gleichePersonen()->modelKeys();

        return Person::query()->nichtAnonymisiert()->whereKeyNot($gleiche)
            ->where(function (Builder $q): void {
                $q->where(fn (Builder $w) => $w->where('nachname', $this->nachname)->where('vorname', (string) $this->vorname));
                if ($this->geburtsdatum !== null) {
                    $q->orWhere(fn (Builder $w) => $w->whereDate('geburtsdatum', $this->geburtsdatum)
                        ->where(fn (Builder $n) => $n->where('nachname', $this->nachname)->orWhere('vorname', (string) $this->vorname)));
                }
            })
            ->orderBy('nachname')->orderBy('vorname')->limit(10)->get();
    }

    /** Schlüssel aus VORSCHLAEGE */
    public function vorschlag(): string
    {
        $gleiche = $this->gleichePersonen()->count();

        return match (true) {
            $gleiche === 1 => 'vorhanden',
            $gleiche > 1 => 'mehrere',
            $this->aehnlichePersonen()->isNotEmpty() => 'aehnlich',
            default => 'neu',
        };
    }

    /** Die vorgeschlagene Person, wenn es genau eine gleiche gibt */
    public function vorgeschlagenePerson(): ?Person
    {
        $gleiche = $this->gleichePersonen();

        return $gleiche->count() === 1 ? $gleiche->first() : null;
    }

    /**
     * Hinweise zur Übernahme für die gewählte Person (null = neue Person). Jede Zeile ist
     * [Text, Stufe]; Stufe „warnung“ verlangt eine Entscheidung, „info“ nur Beachtung.
     *
     * @return list<array{0: string, 1: string}>
     */
    public function hinweise(?Person $person = null): array
    {
        $h = [];
        $freizeit = $this->freizeit;
        if ($freizeit === null) {
            $h[] = ['Die Freizeit (Nummer '.$this->online_freizeit_id.') gibt es in Munus nicht (mehr).', 'warnung'];
        }
        if ($person?->freizeitsperre) {
            $h[] = ['Für '.$person->name().' ist eine Freizeitsperre eingetragen.', 'warnung'];
        }
        if ($person !== null && $freizeit !== null
            && $freizeit->anmeldungen()->where('person_id', $person->id)->gueltig()->exists()) {
            $h[] = [$person->name().' ist bei dieser Freizeit schon angemeldet.', 'warnung'];
        }
        if ($freizeit !== null && ! $this->istMitarbeiter()) {
            $probe = $person ?? new Person(['geburtsdatum' => $this->geburtsdatum, 'geschlecht' => $this->geschlecht]);
            if ($freizeit->passtAlter($probe) === false) {
                $h[] = ['Das Alter passt nicht zur Freizeit: zu Beginn '.$freizeit->alterBeiBeginn($probe).' Jahre (Freizeit: '.$freizeit->alter().').', 'warnung'];
            }
            if (! $freizeit->hatPlatzFuer($probe->geschlecht ?? $this->geschlecht)) {
                $h[] = ['Die Freizeit ist voll. Die Anmeldung kommt auf die Warteliste.', 'warnung'];
            }
        }
        if ($freizeit !== null && $this->istMitarbeiter() && $freizeit->fuehrungszeugnis_erforderlich
            && auth()->user()?->can('viewAny', Fuehrungszeugnis::class)) {
            $stand = $person?->fuehrungszeugnisse()->first()?->stand($freizeit->beginn && $freizeit->beginn->isFuture() ? $freizeit->beginn->copy()->startOfDay() : today()) ?? 'fehlt';
            if ($stand !== 'gueltig') {
                $h[] = ['Für diese Freizeit ist ein Führungszeugnis nötig ('.(Fuehrungszeugnis::STAENDE[$stand][0] ?? $stand).'). Die Anforderung geht über „Führungszeugnis anfordern“ bei der Person.', 'info'];
            }
        }
        if ($this->gruppenleiter) {
            $h[] = ['Anmeldung als Gruppenleiter der Gruppe „'.$this->gruppe.'“.', 'info'];
        } elseif (filled($this->gruppe)) {
            $h[] = ['Gruppe: „'.$this->gruppe.'“.', 'info'];
        }
        if ($this->geschwisterrabatt) {
            $h[] = ['Geschwisterrabatt beantragt; bitte prüfen und im Teilnehmerkonto eintragen.', 'info'];
        }
        foreach ($this->optionsfelder ?? [] as $feld) {
            $h[] = [$feld['beschreibung'].': '.$feld['wert'], 'info'];
        }
        if (filled($this->hinweis)) {
            $h[] = ['Hinweis: '.$this->hinweis, 'info'];
        }

        return $h;
    }

    /** Ohne Rückfrage übernehmbar: genau eine gleiche Person oder sicher neu, und keine Warnung. */
    public function eindeutig(): bool
    {
        $vorschlag = $this->vorschlag();
        if (! in_array($vorschlag, ['vorhanden', 'neu'], true)) {
            return false;
        }

        return collect($this->hinweise($this->vorgeschlagenePerson()))->every(fn (array $h): bool => $h[1] !== 'warnung');
    }
}

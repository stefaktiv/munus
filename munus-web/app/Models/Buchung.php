<?php

namespace App\Models;

use Closure;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;

/**
 * Buchung (Munus 1: Buchungen). Einnahmen sind positiv, Ausgaben negativ. Eine Buchung gehört
 * entweder zu einem Buchungskonto oder zu einer Freizeit, die als Unterkonto wirkt.
 *
 * Die Regeln gelten beim Speichern, nicht nur in der Oberfläche:
 * - In einem abgeschlossenen Buchungsjahr und bei gesperrten Buchungen lässt sich nur der
 *   Zusatztext ändern; anlegen, löschen und in ein solches Jahr verschieben geht nicht.
 *   Korrigiert wird mit stornieren().
 * - Gelöscht wird nur mit Löschvermerk; jede Änderung steht mit alten und neuen Werten im
 *   Protokoll.
 * - Mit Anmeldung werden Freizeit und Person aus der Anmeldung übernommen.
 *
 * @property int $id
 * @property Carbon $datum
 * @property string $betrag
 * @property int $buchungsart_id
 * @property int|null $buchungskonto_id
 * @property int|null $freizeit_id
 * @property int|null $anmeldung_id
 * @property int|null $person_id
 * @property string|null $text
 * @property string|null $belegnummer
 * @property bool $beleg_fehlt
 * @property string|null $zusatztext
 * @property bool $gesperrt
 * @property int|null $storno_von_id
 * @property int|null $umsatz_id
 */
class Buchung extends Modell
{
    use SoftDeletes;

    /** Diese Felder lassen sich auch in einem abgeschlossenen Jahr ändern. */
    public const IMMER_AENDERBAR = ['zusatztext'];

    protected $table = 'buchungen';

    protected $fillable = ['umsatz_id', 'datum', 'betrag', 'buchungsart_id', 'buchungskonto_id', 'freizeit_id', 'anmeldung_id',
        'person_id', 'gemeinde_id', 'verband_id', 'jugendring_id', 'organisation_id', 'ressource_id',
        'buchungsschlagwort_id', 'text', 'belegnummer', 'beleg_fehlt', 'zusatztext'];

    protected $attributes = ['beleg_fehlt' => false, 'gesperrt' => false];

    /** Erlaubt dem Programm, eine Sperre aufzuheben (Zurückziehen einer Zuwendungsbestätigung). */
    private static bool $entsperrenErlaubt = false;

    protected function casts(): array
    {
        return ['datum' => 'date', 'betrag' => 'decimal:2', 'beleg_fehlt' => 'boolean', 'gesperrt' => 'boolean'];
    }

    protected static function booted(): void
    {
        static::saving(function (self $buchung): void {
            $buchung->sperreBeimSpeichernPruefen();
            $buchung->ergaenzen();
            $buchung->pruefen();
        });
        static::deleting(function (self $buchung): void {
            if ($buchung->isForceDeleting()) {
                throw ValidationException::withMessages(['buchung' => 'Buchungen werden nicht endgültig gelöscht.']);
            }
            if ($grund = $buchung->sperrgrund()) {
                throw ValidationException::withMessages(['buchung' => "Die Buchung lässt sich nicht löschen: {$grund}. Bitte stornieren."]);
            }
        });
        static::restoring(function (): void {
            throw ValidationException::withMessages(['buchung' => 'Gelöschte Buchungen lassen sich nicht wiederherstellen. Bitte neu buchen.']);
        });
    }

    public function umsatz(): BelongsTo
    {
        return $this->belongsTo(Umsatz::class)->withTrashed();
    }

    public function buchungsart(): BelongsTo
    {
        return $this->belongsTo(Buchungsart::class);
    }

    public function buchungskonto(): BelongsTo
    {
        return $this->belongsTo(Buchungskonto::class);
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class)->withTrashed();
    }

    public function anmeldung(): BelongsTo
    {
        return $this->belongsTo(Anmeldung::class);
    }

    public function person(): BelongsTo
    {
        return $this->belongsTo(Person::class)->withTrashed();
    }

    public function gemeinde(): BelongsTo
    {
        return $this->belongsTo(Gemeinde::class)->withTrashed();
    }

    public function verband(): BelongsTo
    {
        return $this->belongsTo(Verband::class)->withTrashed();
    }

    public function jugendring(): BelongsTo
    {
        return $this->belongsTo(Jugendring::class)->withTrashed();
    }

    public function organisation(): BelongsTo
    {
        return $this->belongsTo(Organisation::class)->withTrashed();
    }

    public function ressource(): BelongsTo
    {
        return $this->belongsTo(Ressource::class);
    }

    public function buchungsschlagwort(): BelongsTo
    {
        return $this->belongsTo(Buchungsschlagwort::class);
    }

    /** Die Buchung, die diese storniert. */
    public function storno(): HasOne
    {
        return $this->hasOne(self::class, 'storno_von_id');
    }

    /** Die Buchung, die von dieser storniert wird. */
    public function stornoVon(): BelongsTo
    {
        return $this->belongsTo(self::class, 'storno_von_id')->withTrashed();
    }

    /** Buchungen, die in die Einnahmen-Überschuss-Rechnung eingehen. */
    public function scopeEuer(Builder $query): void
    {
        $query->whereHas('buchungsart', fn (Builder $art) => $art->where('euer', true));
    }

    public function scopeImJahr(Builder $query, int $jahr): void
    {
        $query->whereYear('datum', $jahr);
    }

    /**
     * Warum die Buchung nicht mehr geändert werden darf, oder null. Maßgeblich ist der
     * gespeicherte Stand.
     */
    public function sperrgrund(): ?string
    {
        if (! $this->exists) {
            return null;
        }
        if ((bool) $this->getOriginal('gesperrt')) {
            return 'sie ist gesperrt';
        }
        $datum = $this->getOriginal('datum');
        $jahr = $datum ? Carbon::parse($datum)->year : null;

        return $jahr !== null && Buchungsjahr::istGesperrt($jahr) ? "das Buchungsjahr {$jahr} ist abgeschlossen" : null;
    }

    public function istGesperrt(): bool
    {
        return $this->sperrgrund() !== null;
    }

    public function istStorniert(): bool
    {
        return $this->storno()->exists();
    }

    /**
     * Storniert die Buchung mit einer Gegenbuchung: gleiche Zuordnung, negativer Betrag, Datum
     * heute (oder das angegebene, das in einem offenen Jahr liegen muss).
     */
    public function stornieren(?string $hinweis = null, ?Carbon $datum = null): self
    {
        if ($this->storno_von_id !== null) {
            throw ValidationException::withMessages(['buchung' => 'Eine Stornobuchung lässt sich nicht stornieren.']);
        }
        if ($this->trashed()) {
            throw ValidationException::withMessages(['buchung' => 'Eine gelöschte Buchung lässt sich nicht stornieren.']);
        }
        if ($this->istStorniert()) {
            throw ValidationException::withMessages(['buchung' => 'Die Buchung ist bereits storniert.']);
        }
        if ($bestaetigung = $this->gueltigeZuwendungsbestaetigung()) {
            throw ValidationException::withMessages(['buchung' => "Die Buchung ist in der Zuwendungsbestätigung {$bestaetigung->nummer} bestätigt. Bitte die Bestätigung zuerst zurückziehen."]);
        }

        $storno = $this->replicate(['gesperrt', 'angelegt_am', 'geaendert_am', 'angelegt_von', 'geaendert_von', 'geloescht_am']);
        $storno->fill([
            'datum' => $datum ?? today(),
            'betrag' => -1 * (float) $this->betrag,
            'text' => mb_substr('Storno: '.($this->text ?? $this->buchungsart->titel), 0, 250),
            'beleg_fehlt' => false,
            'zusatztext' => $hinweis,
        ]);
        $storno->storno_von_id = $this->id;
        $storno->save();

        return $storno;
    }

    /** Sperrt die Buchung (nur durch das Programm, z. B. bei einer Zuwendungsbestätigung). */
    public function sperren(): void
    {
        $this->gesperrt = true;
        $this->save();
    }

    /**
     * Hebt die Sperre auf (nur durch das Programm beim Zurückziehen einer
     * Zuwendungsbestätigung, und nur in einem offenen Jahr).
     */
    public function entsperren(): void
    {
        if (Buchungsjahr::istGesperrt($this->datum->year)) {
            return;
        }
        self::$entsperrenErlaubt = true;
        try {
            $this->gesperrt = false;
            $this->save();
        } finally {
            self::$entsperrenErlaubt = false;
        }
    }

    /** @return BelongsToMany<Zuwendungsbestaetigung, $this> */
    public function zuwendungsbestaetigungen(): BelongsToMany
    {
        return $this->belongsToMany(Zuwendungsbestaetigung::class, 'zuwendungsbestaetigung_buchung');
    }

    public function gueltigeZuwendungsbestaetigung(): ?Zuwendungsbestaetigung
    {
        return $this->exists ? $this->zuwendungsbestaetigungen()->where('stand', Zuwendungsbestaetigung::GUELTIG)->first() : null;
    }

    private function sperreBeimSpeichernPruefen(): void
    {
        $neuesJahr = $this->datum?->year;
        if ($neuesJahr !== null && Buchungsjahr::istGesperrt($neuesJahr)
            && (! $this->exists || $this->isDirty('datum') || $this->isDirty('betrag'))) {
            throw ValidationException::withMessages(['datum' => "Das Buchungsjahr {$neuesJahr} ist abgeschlossen."]);
        }

        if (($grund = $this->sperrgrund()) === null) {
            return;
        }
        $geaendert = array_diff(array_keys($this->getDirty()), [...self::IMMER_AENDERBAR, 'gesperrt', 'geaendert_am', 'geaendert_von']);
        if ($geaendert !== [] || ($this->isDirty('gesperrt') && ! $this->gesperrt && ! self::$entsperrenErlaubt)) {
            throw ValidationException::withMessages(['buchung' => "Die Buchung lässt sich nicht mehr ändern: {$grund}. Bitte stornieren."]);
        }
    }

    private function ergaenzen(): void
    {
        if ($this->anmeldung_id !== null && $this->isDirty('anmeldung_id')) {
            $anmeldung = Anmeldung::query()->find($this->anmeldung_id);
            if ($anmeldung !== null) {
                $this->freizeit_id = $anmeldung->freizeit_id;
                $this->person_id = $anmeldung->person_id;
                $this->buchungskonto_id = null;
            }
        }
        if (blank($this->text) && $this->buchungsart?->titel_uebernehmen) {
            $this->text = $this->buchungsart->titel;
        }
    }

    /** Buchungen des Teilnehmerkontos: ohne Prüfung von Vorzeichen und Anmeldung. */
    private static bool $automatisch = false;

    /**
     * Führt die Buchungen der Funktion als automatische Buchungen aus (z. B. Preisänderung mit
     * negativem Unterschied auf Art 51).
     *
     * @template T
     *
     * @param  Closure(): T  $funktion
     * @return T
     */
    public static function automatisch(Closure $funktion): mixed
    {
        $vorher = self::$automatisch;
        self::$automatisch = true;
        try {
            return $funktion();
        } finally {
            self::$automatisch = $vorher;
        }
    }

    private function pruefen(): void
    {
        $art = $this->buchungsart;
        $fehler = [];

        if ($art === null) {
            $fehler['buchungsart_id'] = 'Bitte eine Buchungsart wählen.';
        }
        if ((float) $this->betrag === 0.0) {
            $fehler['betrag'] = 'Der Betrag darf nicht 0 sein.';
        }
        if ($this->buchungskonto_id === null && $this->freizeit_id === null) {
            $fehler['buchungskonto_id'] = 'Bitte ein Buchungskonto oder eine Freizeit wählen.';
        } elseif ($this->buchungskonto_id !== null && $this->freizeit_id !== null) {
            $fehler['buchungskonto_id'] = 'Eine Buchung gehört entweder zu einem Buchungskonto oder zu einer Freizeit, nicht zu beiden.';
        }
        if ($art?->bei_anmeldung && $this->anmeldung_id === null && $this->storno_von_id === null) {
            $fehler['anmeldung_id'] = "Die Buchungsart „{$art->titel}“ gehört zu einer Anmeldung. Bitte die Anmeldung wählen.";
        }
        if ($art?->person_pflicht && $this->person_id === null) {
            $fehler['person_id'] = "Bei der Buchungsart „{$art->titel}“ muss eine Person angegeben sein.";
        }

        if ($art !== null && ! self::$automatisch && $this->storno_von_id === null) {
            $fehler = [...$fehler, ...$this->artPruefen($art)];
        }

        if ($fehler === [] && $this->umsatz_id !== null && $this->storno_von_id === null && $this->isDirty(['umsatz_id', 'betrag'])) {
            $fehler = $this->umsatzPruefen();
        }

        if ($fehler !== []) {
            throw ValidationException::withMessages($fehler);
        }
    }

    /**
     * Passt die Buchungsart (Munus 1: Merkmale der Buchungsart)? Vorzeichen, nur bei Freizeiten
     * und zur Anmeldung passend. Geprüft wird nur, was sich geändert hat, damit sich alte
     * Buchungen weiter bearbeiten lassen.
     *
     * @return array<string, string>
     */
    private function artPruefen(Buchungsart $art): array
    {
        $fehler = [];
        $betrag = (float) $this->betrag;
        if ($this->isDirty(['buchungsart_id', 'betrag']) && $betrag !== 0.0) {
            if ($art->vorzeichen() > 0 && $betrag < 0) {
                $fehler['betrag'] = "Bei der Buchungsart „{$art->titel}“ ist der Betrag positiv (Einnahme oder Forderung).";
            } elseif ($art->vorzeichen() < 0 && $betrag > 0) {
                $fehler['betrag'] = "Bei der Buchungsart „{$art->titel}“ ist der Betrag negativ (Ausgabe oder Minderung), z. B. -25.50.";
            }
        }
        if ($art->je_anmeldung && $this->buchungskonto_id !== null && $this->isDirty(['buchungsart_id', 'buchungskonto_id'])) {
            $fehler['buchungsart_id'] = "Die Buchungsart „{$art->titel}“ gibt es nur bei einer Freizeit.";
        }
        if ($this->anmeldung_id !== null && $this->isDirty(['buchungsart_id', 'anmeldung_id'])
            && ($anmeldung = Anmeldung::query()->find($this->anmeldung_id)) !== null && ! $art->passtZuAnmeldung($anmeldung)) {
            $fehler['anmeldung_id'] = "Die Buchungsart „{$art->titel}“ passt nicht zu dieser Anmeldung (Teilnehmer, Begleitperson oder Mitarbeiter; storniert oder nicht).";
        }

        return $fehler;
    }

    /**
     * Zum Umsatz passend: gleiches Vorzeichen, zusammen mit den übrigen Buchungen nicht mehr als
     * der Umsatz.
     *
     * @return array<string, string>
     */
    private function umsatzPruefen(): array
    {
        $umsatz = Umsatz::query()->find($this->umsatz_id);
        if ($umsatz === null) {
            return ['umsatz_id' => 'Der Umsatz ist gelöscht.'];
        }
        if ($umsatz->anfangsbestand) {
            return ['umsatz_id' => 'Ein Anfangsbestand wird nicht verbucht.'];
        }
        $betrag = (float) $this->betrag;
        if ($betrag * (float) $umsatz->betrag < 0) {
            return ['betrag' => 'Der Betrag muss dasselbe Vorzeichen haben wie der Umsatz ('.self::euro($umsatz->betrag).').'];
        }
        $andere = (float) $umsatz->buchungen()->when($this->exists, fn (Builder $q) => $q->whereKeyNot($this->id))->sum('betrag');
        if (abs($andere + $betrag) > abs((float) $umsatz->betrag) + 0.004) {
            return ['betrag' => 'Der Betrag übersteigt den Restbetrag des Umsatzes ('.self::euro((float) $umsatz->betrag - $andere).').'];
        }

        return [];
    }

    /**
     * Warum ein Datensatz wegen seiner Buchungen nicht gelöscht werden darf, oder null. Gilt für
     * Freizeiten, Personen und Anmeldungen mit Buchungen, die in die EÜR eingehen, bei
     * Anmeldungen auch für gesperrte Buchungen.
     */
    public static function loeschsperre(Model $datensatz): ?string
    {
        $spalte = match (true) {
            $datensatz instanceof Freizeit => 'freizeit_id',
            $datensatz instanceof Person => 'person_id',
            $datensatz instanceof Anmeldung => 'anmeldung_id',
            default => null,
        };
        if ($spalte === null) {
            return null;
        }
        $anzahl = static::query()->euer()->where($spalte, $datensatz->getKey())->count();
        if ($anzahl === 0) {
            $gesperrt = $datensatz instanceof Anmeldung
                && static::query()->where($spalte, $datensatz->getKey())->get()->contains(fn (self $b): bool => $b->istGesperrt());

            return $gesperrt ? 'Die Anmeldung hat Buchungen in einem abgeschlossenen Buchungsjahr und lässt sich deshalb nicht löschen.' : null;
        }
        $wer = match ($spalte) {
            'freizeit_id' => 'Die Freizeit',
            'person_id' => 'Die Person',
            default => 'Die Anmeldung',
        };

        return "{$wer} hat {$anzahl} ".($anzahl === 1 ? 'Buchung, die' : 'Buchungen, die')
            .' in die Einnahmen-Überschuss-Rechnung '.($anzahl === 1 ? 'eingeht' : 'eingehen').', und lässt sich deshalb nicht löschen.';
    }

    /** z. B. „11.03.2026, 290,00 €, Teilnehmergebühr“ */
    public function bezeichnung(): string
    {
        return $this->datum?->format('d.m.Y').', '.self::euro($this->betrag).($this->text ? ', '.$this->text : '');
    }

    public static function euro(string|float|int|null $betrag): string
    {
        return number_format((float) $betrag, 2, ',', '.').' €';
    }

    public function protokollhinweis(): string
    {
        return 'Buchung '.$this->bezeichnung();
    }
}

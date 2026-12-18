<?php

namespace App\Models;

use App\Models\Pivots\FreizeitVerband;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;

/**
 * Freizeit, Event oder Schulung (Munus 1: Freizeiten, Präfix FZ). Art aus Katalog 2, Status
 * aus Katalog 25. Veranstalter ist ein Verband, weitere Veranstalter stehen in
 * freizeit_verband (Munus 1: FZVER).
 *
 * @property int $id
 * @property string $titel
 * @property string|null $titel_zusatz
 * @property Carbon|null $beginn
 * @property Carbon|null $ende
 * @property int|null $buchungskategorie_einnahmen_id
 * @property int|null $buchungskategorie_ausgaben_id
 */
class Freizeit extends Modell
{
    use SoftDeletes;

    public const KATALOG_ART = 2;

    /** Art „Schulung“ (Katalog 2); Munus 1 sucht die besuchten Schulungen ebenso über diesen Wert. */
    public const ART_SCHULUNG = 3000;

    /** Art „Event“ (Katalog 2) */
    public const ART_EVENT = 2000;

    public const KATALOG_BESTAETIGUNGSART = 5;

    public const KATALOG_LAND = 10;

    public const KATALOG_STATUS = 25;

    public const KATALOG_LOGO = 26;

    public const KATALOG_VEROEFFENTLICHUNG = 27;

    /** Ab diesem Wert (Katalog 27) erscheint die Freizeit im gedruckten Jahresprogramm. */
    public const VEROEFFENTLICHUNG_JAHRESPROGRAMM = 40;

    /** Katalog 25: abgesagt */
    public const STATUS_ABGESAGT = 5;

    protected $table = 'freizeiten';

    protected $fillable = ['titel', 'titel_zusatz', 'titel_geschlecht', 'art', 'status', 'verband_id',
        'beginn', 'ende', 'anmeldeschluss', 'ort', 'land', 'abfahrtsort', 'anreise',
        'altersgruppe', 'alter_min', 'alter_max', 'teilnehmer_min', 'teilnehmer_max', 'geschlecht_egal',
        'teilnehmer_max_maennlich', 'teilnehmer_max_weiblich',
        'preis', 'anzahlung', 'mitarbeiterpreis', 'fruehbucherrabatt', 'fruehbucherrabatt_bis', 'fruehbucherpreis',
        'gruppenrabatt', 'gruppenpreis', 'preis_hinweis', 'konto_id', 'buchungskategorie_einnahmen_id', 'buchungskategorie_ausgaben_id',
        'leitung', 'beschreibung', 'leistungen', 'leistungen_extern',
        'bestaetigungsart', 'logo', 'veroeffentlichung', 'gruppen', 'schwimmbadbesuch', 'fuehrungszeugnis_erforderlich',
        ...self::ONLINEFELDER];

    /** Einstellungen für die Onlinekomponente (nur für die Anmeldung über das Internet) */
    public const ONLINEFELDER = ['online_einzelanmeldung', 'online_gruppenanmeldung', 'online_gruppe', 'online_begleitpersonen',
        'online_pflichtfelder_reduziert', 'online_geschwisterrabatt', 'online_fahrgemeinschaften', 'online_mail_verband',
        'online_mail_teilnehmer', 'online_optionsfeld_1', 'online_optionsfeld_2', 'online_optionsfeld_3',
        'online_hinweis_1', 'online_hinweis_2', 'online_hinweis_3', 'online_hinweis_4', 'online_hinweis_5', 'online_hinweis_6',
        'online_mitarbeitercode', 'online_adresse_extern'];

    /** Vorgaben wie in der Datenbank, damit sie auch an neu angelegten Freizeiten gelten */
    protected $attributes = ['online' => false, 'online_einzelanmeldung' => true, 'online_mail_verband' => true, 'online_mail_teilnehmer' => true];

    protected function casts(): array
    {
        return [
            'art' => 'integer', 'status' => 'integer', 'land' => 'integer', 'bestaetigungsart' => 'integer',
            'logo' => 'integer', 'veroeffentlichung' => 'integer',
            'beginn' => 'datetime', 'ende' => 'datetime', 'anmeldeschluss' => 'date', 'fruehbucherrabatt_bis' => 'date',
            'alter_min' => 'integer', 'alter_max' => 'integer', 'teilnehmer_min' => 'integer', 'teilnehmer_max' => 'integer',
            'teilnehmer_max_maennlich' => 'integer', 'teilnehmer_max_weiblich' => 'integer',
            'buchungskategorie_einnahmen_id' => 'integer', 'buchungskategorie_ausgaben_id' => 'integer',
            'preis' => 'decimal:2', 'anzahlung' => 'decimal:2', 'mitarbeiterpreis' => 'decimal:2',
            'fruehbucherpreis' => 'decimal:2', 'gruppenpreis' => 'decimal:2',
            'geschlecht_egal' => 'boolean', 'fruehbucherrabatt' => 'boolean', 'gruppenrabatt' => 'boolean',
            'gruppen' => 'boolean', 'schwimmbadbesuch' => 'boolean', 'fuehrungszeugnis_erforderlich' => 'boolean',
            'online' => 'boolean', 'online_am' => 'datetime', 'online_einzelanmeldung' => 'boolean',
            'online_gruppenanmeldung' => 'boolean', 'online_gruppe' => 'boolean', 'online_begleitpersonen' => 'boolean',
            'online_pflichtfelder_reduziert' => 'boolean', 'online_geschwisterrabatt' => 'boolean',
            'online_fahrgemeinschaften' => 'boolean', 'online_mail_verband' => 'boolean', 'online_mail_teilnehmer' => 'boolean',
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

    /** Eigenes Konto der Freizeit (Munus 1: separates Konto) */
    public function konto(): BelongsTo
    {
        return $this->belongsTo(Konto::class);
    }

    /** Buchungskategorie der Einnahmen (Munus 1: BUK_ID_Einnahmen); die Freizeit ist darin ein Unterkonto. */
    public function kategorieEinnahmen(): BelongsTo
    {
        return $this->belongsTo(Buchungskategorie::class, 'buchungskategorie_einnahmen_id');
    }

    /** Buchungskategorie der Ausgaben (Munus 1: BUK_ID_Ausgaben) */
    public function kategorieAusgaben(): BelongsTo
    {
        return $this->belongsTo(Buchungskategorie::class, 'buchungskategorie_ausgaben_id');
    }

    /**
     * Buchungskonto der Freizeit für Einnahmen oder Ausgaben wie in Munus 1: Kategorie, „00“ und
     * die ID der Freizeit, z. B. „80 00-17“. Ohne Kategorie null.
     */
    public function kontonummer(bool $einnahmen): ?string
    {
        $kategorie = $einnahmen ? $this->kategorieEinnahmen : $this->kategorieAusgaben;

        return $kategorie !== null ? sprintf('%02d 00-%d', $kategorie->nummer, $this->id) : null;
    }

    /** Fehlt eine der beiden Kategorien, gehen die Buchungen nicht richtig in die EÜR ein. */
    public function kategorienFehlen(): bool
    {
        return $this->buchungskategorie_einnahmen_id === null || $this->buchungskategorie_ausgaben_id === null;
    }

    /**
     * Vorgabe für eine neue Freizeit: die Kategorien der zuletzt angelegten Freizeit, sonst bei
     * genau zwei Kategorien für Freizeiten die kleinere Nummer für Ausgaben, die größere für
     * Einnahmen (wie in der Vorlage des Kontenrahmens 30 und 80).
     *
     * @return array{buchungskategorie_einnahmen_id: ?int, buchungskategorie_ausgaben_id: ?int}
     */
    public static function vorgabeKategorien(): array
    {
        $erlaubt = array_keys(Buchungskategorie::fuerFreizeiten());
        $letzte = static::withTrashed()->whereNotNull('buchungskategorie_einnahmen_id')->whereNotNull('buchungskategorie_ausgaben_id')
            ->latest('id')->first();
        if ($letzte !== null && in_array($letzte->buchungskategorie_einnahmen_id, $erlaubt, true)
            && in_array($letzte->buchungskategorie_ausgaben_id, $erlaubt, true)) {
            return ['buchungskategorie_einnahmen_id' => $letzte->buchungskategorie_einnahmen_id,
                'buchungskategorie_ausgaben_id' => $letzte->buchungskategorie_ausgaben_id];
        }

        return count($erlaubt) === 2
            ? ['buchungskategorie_einnahmen_id' => $erlaubt[1], 'buchungskategorie_ausgaben_id' => $erlaubt[0]]
            : ['buchungskategorie_einnahmen_id' => null, 'buchungskategorie_ausgaben_id' => null];
    }

    /** Konto für Zahlungen: das Konto der Freizeit, wenn es gesetzt ist, sonst das Standardkonto des Verbands */
    public function zahlungskonto(): ?Konto
    {
        $konto = $this->konto;

        return $konto !== null && $konto->aktuell && filled($konto->iban) ? $konto : Konto::standardkonto();
    }

    public function verband(): BelongsTo
    {
        return $this->belongsTo(Verband::class)->withTrashed();
    }

    public function weitereVeranstalter(): BelongsToMany
    {
        return $this->belongsToMany(Verband::class, 'freizeit_verband', 'freizeit_id', 'verband_id')
            ->using(FreizeitVerband::class);
    }

    /** Mails an die Freizeitleitung (Versandprotokoll) */
    public function dokumente(): HasMany
    {
        return $this->hasMany(Freizeitdokument::class)->orderBy('zweck')->orderBy('id');
    }

    public function onlineAbgleiche(): HasMany
    {
        return $this->hasMany(OnlineAbgleich::class);
    }

    public function mailversaende(): HasMany
    {
        return $this->hasMany(Mailversand::class);
    }

    public function anmeldungen(): HasMany
    {
        return $this->hasMany(Anmeldung::class);
    }

    public function optionen(): HasMany
    {
        return $this->hasMany(Freizeitoption::class)->orderBy('id');
    }

    public function ressourcen(): HasMany
    {
        return $this->hasMany(Ressource::class);
    }

    /** Gruppen der Freizeit (Ressourcen der Kategorie 100). */
    public function gruppenliste(): HasMany
    {
        return $this->ressourcen()->gruppen()->orderBy('sortierung')->orderBy('titel');
    }

    /**
     * Belegung: Teilnehmer auf festen Plätzen (gesamt und nach Geschlecht), Warteliste,
     * Mitarbeiter und freie Plätze (null = unbegrenzt).
     *
     * @return array{teilnehmer: int, maennlich: int, weiblich: int, warteliste: int, mitarbeiter: int, frei: int|null}
     */
    public function belegung(): array
    {
        $zeilen = $this->anmeldungen()->gueltig()
            ->join('personen', 'personen.id', '=', 'anmeldungen.person_id')
            ->selectRaw('anmeldungen.status >= ? as mitarbeiter, anmeldungen.warteliste, personen.geschlecht, count(*) as anzahl', [Anmeldung::STATUS_MITARBEITER])
            ->groupBy('mitarbeiter', 'anmeldungen.warteliste', 'personen.geschlecht')
            ->toBase()->get();

        $b = ['teilnehmer' => 0, 'maennlich' => 0, 'weiblich' => 0, 'warteliste' => 0, 'mitarbeiter' => 0];
        foreach ($zeilen as $z) {
            $anzahl = (int) $z->anzahl;
            if ($z->mitarbeiter) {
                $b['mitarbeiter'] += $anzahl;
            } elseif ($z->warteliste) {
                $b['warteliste'] += $anzahl;
            } else {
                $b['teilnehmer'] += $anzahl;
                $b['maennlich'] += (int) $z->geschlecht === Person::GESCHLECHT_MAENNLICH ? $anzahl : 0;
                $b['weiblich'] += (int) $z->geschlecht === Person::GESCHLECHT_WEIBLICH ? $anzahl : 0;
            }
        }
        $b['frei'] = $this->teilnehmer_max ? max(0, $this->teilnehmer_max - $b['teilnehmer']) : null;

        return $b;
    }

    /** Ist noch ein Teilnehmerplatz frei, bei getrennten Plätzen für dieses Geschlecht? */
    public function hatPlatzFuer(?int $geschlecht): bool
    {
        $b = $this->belegung();
        if ($b['frei'] === 0) {
            return false;
        }
        if ($this->geschlecht_egal) {
            return true;
        }

        return match ($geschlecht) {
            Person::GESCHLECHT_MAENNLICH => ! $this->teilnehmer_max_maennlich || $b['maennlich'] < $this->teilnehmer_max_maennlich,
            Person::GESCHLECHT_WEIBLICH => ! $this->teilnehmer_max_weiblich || $b['weiblich'] < $this->teilnehmer_max_weiblich,
            default => true,
        };
    }

    /** Passt das Alter der Person zur Freizeit? null, wenn sich das nicht prüfen lässt. */
    public function passtAlter(Person $person): ?bool
    {
        $alter = $this->alterBeiBeginn($person);
        if ($alter === null) {
            return null;
        }

        return (! $this->alter_min || $alter >= $this->alter_min) && ($this->alter_max === null || $alter <= $this->alter_max);
    }

    /** z. B. „Sommerfreizeit (für Jungen)“ */
    public function bezeichnung(): string
    {
        return $this->titel.($this->titel_zusatz ? ' – '.$this->titel_zusatz : '');
    }

    /** z. B. „01.08.–14.08.2027“ oder „03.05.2027“ */
    public function zeitraum(): ?string
    {
        if ($this->beginn === null) {
            return null;
        }
        if ($this->ende === null || $this->ende->isSameDay($this->beginn)) {
            return $this->beginn->format('d.m.Y');
        }

        return $this->beginn->format($this->beginn->year === $this->ende->year ? 'd.m.' : 'd.m.Y').'–'.$this->ende->format('d.m.Y');
    }

    /** z. B. „8–12 Jahre“, „ab 16 Jahren“ */
    public function alter(): ?string
    {
        $min = $this->alter_min ?: null;
        $max = $this->alter_max !== null && $this->alter_max < 99 ? $this->alter_max : null;

        return match (true) {
            $min !== null && $max !== null => "{$min}–{$max} Jahre",
            $min !== null => "ab {$min} Jahren",
            $max !== null => "bis {$max} Jahre",
            default => $this->altersgruppe,
        };
    }

    /** Alter einer Person zu Beginn der Freizeit (für Teilnehmerlisten und Altersprüfung). */
    public function alterBeiBeginn(Person $person): ?int
    {
        return $person->geburtsdatum && $this->beginn ? (int) $person->geburtsdatum->diffInYears($this->beginn) : null;
    }

    /** @param  Builder<static>  $query */
    public function scopeImJahr(Builder $query, int $jahr): void
    {
        $query->whereYear('beginn', $jahr);
    }

    public function protokollhinweis(): string
    {
        return $this->bezeichnung().($this->beginn ? ' ('.$this->beginn->format('d.m.Y').')' : '');
    }
}

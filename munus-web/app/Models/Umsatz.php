<?php

namespace App\Models;

use App\Buchhaltung\Teilnehmerkonto;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;

/**
 * Umsatz eines Finanzkontos (Munus 1: Umsätze): eine echte Geldbewegung auf dem Bankkonto oder
 * in der Barkasse. Buchungen ordnen ihn ganz oder aufgeteilt zu; der Restbetrag zeigt, was
 * noch offen ist.
 *
 * Regeln beim Speichern:
 * - In einem abgeschlossenen Jahr wird nichts angelegt, geändert oder gelöscht.
 * - Mit Buchungen und bei eingelesenen Umsätzen sind Betrag, Datum und Konto fest; änderbar
 *   bleibt die Notiz.
 * - Barkasse: Ändern und Löschen nur beim jüngsten Kassenumsatz, sonst Korrekturumsatz; der
 *   Kassenstand darf nie negativ werden.
 *
 * @property int $id
 * @property int $konto_id
 * @property Carbon $buchungstag
 * @property Carbon|null $valuta
 * @property string $betrag
 * @property string|null $gegenkonto_name
 * @property string|null $gegenkonto_iban
 * @property string|null $verwendungszweck
 * @property bool $importiert
 */
class Umsatz extends Modell
{
    use SoftDeletes;

    /** Diese Felder bestimmen Geldbewegung und Kassenstand. */
    private const FEST = ['konto_id', 'buchungstag', 'betrag'];

    protected $table = 'umsaetze';

    protected $fillable = ['konto_id', 'buchungstag', 'valuta', 'betrag', 'waehrung', 'gegenkonto_name', 'gegenkonto_iban',
        'gegenkonto_bic', 'verwendungszweck', 'kontostand', 'referenz', 'notiz'];

    protected $attributes = ['waehrung' => 'EUR', 'importiert' => false, 'anfangsbestand' => false];

    protected function casts(): array
    {
        return ['buchungstag' => 'date', 'valuta' => 'date', 'betrag' => 'decimal:2', 'kontostand' => 'decimal:2', 'importiert' => 'boolean', 'anfangsbestand' => 'boolean'];
    }

    protected static function booted(): void
    {
        static::saving(fn (self $umsatz) => $umsatz->pruefen());
        static::deleting(function (self $umsatz): void {
            if ($umsatz->isForceDeleting()) {
                throw ValidationException::withMessages(['umsatz' => 'Umsätze werden nicht endgültig gelöscht.']);
            }
            $umsatz->loeschenPruefen();
        });
        static::restoring(function (): void {
            throw ValidationException::withMessages(['umsatz' => 'Gelöschte Umsätze lassen sich nicht wiederherstellen.']);
        });
    }

    public function konto(): BelongsTo
    {
        return $this->belongsTo(Konto::class);
    }

    public function buchungen(): HasMany
    {
        return $this->hasMany(Buchung::class);
    }

    /** Finanzkonten: Bankverbindungen mit Onlinebanking und Barkassen (wie Munus 1). */
    public static function finanzkonten(): Builder
    {
        return Konto::query()->where(fn (Builder $q) => $q->where('onlinebanking', true)->orWhere('barkonto', true));
    }

    public static function kontobezeichnung(Konto $konto): string
    {
        $art = $konto->barkonto ? 'Barkasse' : (Konto::ibanFormatiert($konto->iban) ?? $konto->kontonummer ?? 'Konto');

        return trim(($konto->zusatz ?: $konto->inhaber ?: $konto->bank ?: '').' ('.$art.')');
    }

    /** Summe der zugeordneten Buchungen (ohne gelöschte). */
    public function verbucht(): float
    {
        return round((float) $this->buchungen()->sum('betrag'), 2);
    }

    public function restbetrag(): float
    {
        if ($this->anfangsbestand) {
            return 0.0;
        }

        return round((float) $this->betrag - $this->verbucht(), 2);
    }

    /** offen, teilweise, verbucht oder anfangsbestand */
    public function stand(): string
    {
        if ($this->anfangsbestand) {
            return 'anfangsbestand';
        }
        $verbucht = $this->verbucht();

        return match (true) {
            $verbucht === 0.0 => 'offen',
            round((float) $this->betrag - $verbucht, 2) === 0.0 => 'verbucht',
            default => 'teilweise',
        };
    }

    /** Ausdruck für den verbuchten Betrag, z. B. für Filter. */
    public static function verbuchtSql(): string
    {
        return '(select coalesce(sum(b.betrag), 0) from buchungen b where b.umsatz_id = umsaetze.id and b.geloescht_am is null)';
    }

    /** Ausdruck für den laufenden Stand des Kontos nach diesem Umsatz. */
    public static function standSql(): string
    {
        return '(select sum(u2.betrag) from umsaetze u2 where u2.konto_id = umsaetze.konto_id and u2.geloescht_am is null'
            .' and (u2.buchungstag < umsaetze.buchungstag or (u2.buchungstag = umsaetze.buchungstag and u2.id <= umsaetze.id)))';
    }

    /** Kassenstand eines Kontos (bis einschließlich Datum). */
    public static function kassenstand(Konto $konto, ?Carbon $bis = null): float
    {
        return round((float) static::query()->where('konto_id', $konto->id)
            ->when($bis, fn (Builder $q) => $q->whereDate('buchungstag', '<=', $bis))->sum('betrag'), 2);
    }

    public function istKasse(): bool
    {
        return (bool) $this->konto?->barkonto;
    }

    /** Ist das der jüngste Kassenumsatz seines Kontos (nach Datum, dann Reihenfolge)? */
    public function istJuengster(): bool
    {
        $juengster = static::query()->where('konto_id', $this->getOriginal('konto_id') ?? $this->konto_id)
            ->orderByDesc('buchungstag')->orderByDesc('id')->first();

        return $juengster === null || $juengster->id === $this->id;
    }

    /**
     * Vorschlag für die nächste Buchung zu diesem Umsatz (Formulardaten): Restbetrag, Datum und
     * Text; bei Eingängen mit der Nummer einer Anmeldung mit offenem Betrag im
     * Verwendungszweck ein Geldeingang auf diese Anmeldung (wie Munus 1).
     *
     * @return array<string, mixed>
     */
    public function vorschlag(): array
    {
        $rest = $this->restbetrag();
        $daten = [
            'datum' => $this->buchungstag->toDateString(),
            'betrag' => $rest,
            'text' => mb_substr(trim(implode(': ', array_filter([$this->gegenkonto_name, $this->verwendungszweck]))), 0, 250) ?: null,
            'zuordnung' => 'konto',
            'buchungsart_id' => $rest < 0 ? Buchungsart::AUSGABE : Buchungsart::EINNAHME,
        ];

        if ($rest > 0 && ($anmeldung = $this->erkannteAnmeldung()) !== null) {
            $storno = $anmeldung->stornierung || $anmeldung->absage;
            $daten = [...$daten, 'zuordnung' => 'anmeldung', 'freizeit_id' => $anmeldung->freizeit_id, 'anmeldung_id' => $anmeldung->id,
                'buchungsart_id' => $storno ? Buchungsart::STORNOGEBUEHREN_GELDEINGANG : Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG];
        }

        return $daten;
    }

    /**
     * Die Anmeldung, deren Nummer im Verwendungszweck steht und bei der noch etwas offen ist;
     * nur wenn genau eine passt.
     */
    public function erkannteAnmeldung(): ?Anmeldung
    {
        preg_match_all('/(?<![\d,.])\d{1,8}(?![\d,.])/', (string) $this->verwendungszweck, $treffer);
        $nummern = array_values(array_unique(array_map('intval', $treffer[0])));
        if ($nummern === []) {
            return null;
        }

        $passend = Anmeldung::query()->whereIn('id', $nummern)->get()
            ->filter(fn (Anmeldung $a): bool => Teilnehmerkonto::offen($a) > 0);

        return $passend->count() === 1 ? $passend->first() : null;
    }

    private function pruefen(): void
    {
        $neuesJahr = $this->buchungstag?->year;
        $altesDatum = $this->getOriginal('buchungstag');
        $altesJahr = $altesDatum ? Carbon::parse($altesDatum)->year : null;
        $festGeaendert = ! $this->exists || $this->isDirty(self::FEST);

        foreach (array_unique(array_filter([$festGeaendert ? $neuesJahr : null, $this->exists && $this->isDirty() ? $altesJahr : null])) as $jahr) {
            if (Buchungsjahr::istGesperrt($jahr)) {
                throw ValidationException::withMessages(['buchungstag' => "Das Buchungsjahr {$jahr} ist abgeschlossen."]);
            }
        }

        if ((float) $this->betrag === 0.0 && ! $this->anfangsbestand) {
            throw ValidationException::withMessages(['betrag' => 'Der Betrag darf nicht 0 sein.']);
        }
        if (! static::finanzkonten()->whereKey($this->konto_id)->exists()) {
            throw ValidationException::withMessages(['konto_id' => 'Umsätze gibt es nur auf Finanzkonten (Onlinebanking oder Barkasse).']);
        }

        if ($this->exists && $this->isDirty(self::FEST)) {
            if ($this->importiert) {
                throw ValidationException::withMessages(['umsatz' => 'Eingelesene Umsätze lassen sich nicht ändern.']);
            }
            if ($this->buchungen()->exists()) {
                throw ValidationException::withMessages(['umsatz' => 'Der Umsatz ist schon verbucht. Erst die Buchungen löschen oder stornieren.']);
            }
            if ($this->istKasse() && ! $this->istJuengster()) {
                throw ValidationException::withMessages(['umsatz' => 'Nur der jüngste Kassenumsatz lässt sich ändern. Bitte einen Korrekturumsatz erfassen.']);
            }
        }

        $this->anfangsbestandPruefen();

        $this->kassenbestandPruefen(fn (array $umsaetze): array => [...array_values($umsaetze),
            [$this->buchungstag->toDateString(), $this->anfangsbestand ? 0 : ($this->id ?? PHP_INT_MAX), (float) $this->betrag]]);
    }

    /** Erfasst den Anfangsbestand eines Kontos (vor dem ersten Umsatz). */
    public static function anfangsbestandErfassen(int $kontoId, string $datum, float $betrag, ?string $pruefsumme = null): self
    {
        $umsatz = new self(['konto_id' => $kontoId, 'buchungstag' => $datum, 'betrag' => $betrag, 'verwendungszweck' => 'Anfangsbestand']);
        $umsatz->anfangsbestand = true;
        if ($pruefsumme !== null) {
            $umsatz->alsImportiert($pruefsumme);
        }
        $umsatz->save();

        return $umsatz;
    }

    /** Anfangsbestand eines Kontos, falls erfasst. */
    public static function anfangsbestandVon(int $kontoId): ?self
    {
        return static::query()->where('konto_id', $kontoId)->where('anfangsbestand', true)->first();
    }

    /**
     * Der Anfangsbestand ist der früheste Umsatz seines Kontos und einmalig; er lässt sich nur
     * ändern oder löschen, solange das Konto keine anderen Umsätze hat. Kein anderer Umsatz
     * darf vor ihm liegen.
     */
    private function anfangsbestandPruefen(): void
    {
        if ($this->exists && $this->isDirty('anfangsbestand')) {
            throw ValidationException::withMessages(['anfangsbestand' => 'Ein Umsatz lässt sich nicht nachträglich zum Anfangsbestand machen oder umgekehrt.']);
        }
        $andere = static::query()->where('konto_id', $this->konto_id)->when($this->exists, fn (Builder $q) => $q->whereKeyNot($this->id));

        if ($this->anfangsbestand) {
            if ((clone $andere)->where('anfangsbestand', true)->exists()) {
                throw ValidationException::withMessages(['anfangsbestand' => 'Für dieses Konto ist schon ein Anfangsbestand erfasst.']);
            }
            if ((clone $andere)->exists() && (! $this->exists || $this->isDirty(self::FEST))) {
                throw ValidationException::withMessages(['anfangsbestand' => 'Das Konto hat schon Umsätze. Der Anfangsbestand lässt sich nur vor dem ersten Umsatz erfassen oder ändern.']);
            }

            return;
        }

        $anfang = (clone $andere)->where('anfangsbestand', true)->first();
        if ($anfang !== null && $this->buchungstag->lt($anfang->buchungstag)) {
            throw ValidationException::withMessages(['buchungstag' => 'Der Umsatz liegt vor dem Anfangsbestand des Kontos vom '.$anfang->buchungstag->format('d.m.Y').'.']);
        }
    }

    private function loeschenPruefen(): void
    {
        $jahr = $this->buchungstag->year;
        if (Buchungsjahr::istGesperrt($jahr)) {
            throw ValidationException::withMessages(['umsatz' => "Das Buchungsjahr {$jahr} ist abgeschlossen."]);
        }
        if ($this->buchungen()->exists()) {
            throw ValidationException::withMessages(['umsatz' => 'Der Umsatz ist schon verbucht. Erst die Buchungen löschen oder stornieren.']);
        }
        if ($this->anfangsbestand && static::query()->where('konto_id', $this->konto_id)->whereKeyNot($this->id)->exists()) {
            throw ValidationException::withMessages(['umsatz' => 'Der Anfangsbestand lässt sich nicht löschen, solange das Konto weitere Umsätze hat.']);
        }
        if ($this->istKasse() && ! $this->istJuengster()) {
            throw ValidationException::withMessages(['umsatz' => 'Nur der jüngste Kassenumsatz lässt sich löschen. Bitte einen Korrekturumsatz erfassen.']);
        }
        $this->kassenbestandPruefen(fn (array $umsaetze): array => $umsaetze);
    }

    /**
     * Barkasse: Der Kassenstand darf an keinem Tag negativ werden.
     *
     * @param  callable(array<int, array{string, int, float}>): array<int, array{string, int, float}>  $mitAenderung
     */
    private function kassenbestandPruefen(callable $mitAenderung): void
    {
        $konto = Konto::query()->find($this->konto_id);
        if (! $konto?->barkonto) {
            return;
        }

        $umsaetze = static::query()->where('konto_id', $konto->id)->when($this->exists, fn (Builder $q) => $q->whereKeyNot($this->id))
            ->get(['id', 'buchungstag', 'betrag'])
            ->mapWithKeys(fn (self $u): array => [$u->id => [$u->buchungstag->toDateString(), $u->id, (float) $u->betrag]])->all();
        $umsaetze = $mitAenderung($umsaetze);
        usort($umsaetze, fn (array $a, array $b): int => [$a[0], $a[1]] <=> [$b[0], $b[1]]);

        $stand = 0.0;
        foreach ($umsaetze as [$tag, , $betrag]) {
            $stand = round($stand + $betrag, 2);
            if ($stand < 0) {
                throw ValidationException::withMessages(['betrag' => 'Der Kassenstand würde am '.Carbon::parse($tag)->format('d.m.Y')
                    .' negativ ('.Buchung::euro($stand).'). Eine Kasse kann nicht mehr ausgeben, als sie enthält.']);
            }
        }
    }

    /** Markiert einen Umsatz als eingelesen (nur für den Import). */
    public function alsImportiert(string $pruefsumme): self
    {
        $this->importiert = true;
        $this->pruefsumme = $pruefsumme;

        return $this;
    }

    public function bezeichnung(): string
    {
        return $this->buchungstag?->format('d.m.Y').', '.Buchung::euro($this->betrag)
            .($this->gegenkonto_name ? ', '.$this->gegenkonto_name : '');
    }

    public function protokollhinweis(): string
    {
        return 'Umsatz '.$this->bezeichnung();
    }
}

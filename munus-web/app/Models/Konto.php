<?php

namespace App\Models;

use App\Models\Pivots\KontoInhaber;
use App\Versand\Druck;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/** Bankverbindung (Munus 1: Konten). Kontonummer und BLZ sind Altangaben vor der IBAN. */
class Konto extends Kontaktdatum
{
    public const ART = 'konto';

    /** Standardkonto des Verbands für Zahlungen (Munus 1: Konto der Datenbankeinstellungen) */
    public const EINSTELLUNG_STANDARDKONTO = 'zahlung.standardkonto_id';

    protected $table = 'konten';

    protected $guarded = ['id'];

    /** Finanzkonten mit Umsätzen lassen sich nicht löschen, nur auf „nicht aktuell“ setzen. */
    protected static function booted(): void
    {
        parent::booted();
        static::deleting(function (Konto $konto): void {
            if (Umsatz::withTrashed()->where('konto_id', $konto->id)->exists()) {
                throw ValidationException::withMessages(['konto' => 'Das Konto hat Umsätze und lässt sich deshalb nicht löschen. Bitte auf „nicht aktuell“ setzen.']);
            }
        });
    }

    public function umsaetze(): HasMany
    {
        return $this->hasMany(Umsatz::class);
    }

    public static function zuordnungsklasse(): string
    {
        return KontoInhaber::class;
    }

    protected function casts(): array
    {
        return ['barkonto' => 'boolean', 'onlinebanking' => 'boolean', 'aktuell' => 'boolean'];
    }

    /** IBAN in Viererblöcken, z. B. „DE02 1203 0000 0000 2020 51“ */
    public static function ibanFormatiert(?string $iban): ?string
    {
        $iban = strtoupper((string) preg_replace('/\s+/', '', (string) $iban));

        return $iban === '' ? null : trim(chunk_split($iban, 4, ' '));
    }

    public function bezeichnung(): string
    {
        $text = self::ibanFormatiert($this->iban) ?? trim(($this->kontonummer ?? '').' '.($this->blz ? 'BLZ '.$this->blz : ''));
        if ($this->barkonto) {
            $text = trim('Barkonto '.$text);
        }

        return $text.($this->bank ? ' ('.$this->bank.')' : '');
    }

    /** Leerzeichen der IBAN werden beim Speichern entfernt. */
    protected function setIbanAttribute(?string $wert): void
    {
        $this->attributes['iban'] = $wert === null ? null : (strtoupper((string) preg_replace('/\s+/', '', $wert)) ?: null);
    }

    /**
     * Konten, auf die Teilnehmer überweisen können: aktuell, mit IBAN, kein Barkonto, und entweder
     * ein Finanzkonto mit Onlinebanking oder einem Verband zugeordnet (keine Privatkonten).
     */
    public static function zahlungskonten(): Builder
    {
        return static::query()->where('aktuell', true)->where('barkonto', false)->whereNotNull('iban')
            ->where(fn (Builder $q) => $q->where('onlinebanking', true)->orWhereExists(fn ($zuordnung) => $zuordnung
                ->select(DB::raw(1))->from('konto_inhaber')->whereColumn('konto_inhaber.konto_id', 'konten.id')
                ->where('konto_inhaber.inhaber_typ', 'verband')->where('konto_inhaber.inaktuell', false)))
            ->orderBy('inhaber')->orderBy('id');
    }

    /**
     * Standardkonto des Verbands: das in den Einstellungen gewählte Konto, sonst das erste
     * Zahlungskonto des Absenders (Einstellungen, Versand).
     */
    public static function standardkonto(): ?self
    {
        $gewaehlt = Einstellung::wert(self::EINSTELLUNG_STANDARDKONTO);
        if (filled($gewaehlt) && ($konto = static::zahlungskonten()->find($gewaehlt)) !== null) {
            return $konto;
        }
        $verband = Verband::query()->find(Einstellung::wert(Druck::EINSTELLUNG_ABSENDER));

        return $verband === null ? null : static::zahlungskonten()
            ->whereIn('id', $verband->konten()->pluck('konten.id'))->first();
    }

    /** Für Auswahllisten: „Inhaber: IBAN (Bank)“ */
    public function auswahlname(): string
    {
        return implode(': ', array_filter([$this->inhaber, $this->bezeichnung().($this->zusatz ? ' – '.$this->zusatz : '')]));
    }

    /** @return array<int, string> */
    public static function zahlungskontenAuswahl(): array
    {
        return static::zahlungskonten()->get()->mapWithKeys(fn (Konto $konto): array => [$konto->id => $konto->auswahlname()])->all();
    }

    /** Empfänger für Überweisungen: Inhaber des Kontos, sonst der Absender aus den Einstellungen */
    public function empfaenger(): ?string
    {
        return filled($this->inhaber) ? $this->inhaber
            : Verband::query()->find(Einstellung::wert(Druck::EINSTELLUNG_ABSENDER))?->name;
    }
}

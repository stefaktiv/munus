<?php

namespace App\Models;

use App\Casts\VerschluesseltJaNein;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Eingesehenes Führungszeugnis einer Person (Munus 1: Führungszeugnisse).
 *
 * Gespeichert wird nur, was § 72a Abs. 5 SGB VIII erlaubt: die Einsicht, das Datum des
 * Führungszeugnisses und ob eine Verurteilung nach § 72a Abs. 1 eingetragen ist. Angaben zur
 * Einsicht, die Verurteilung und der Hinweis sind verschlüsselt und erscheinen im Protokoll
 * nur als „geändert“.
 *
 * Gültigkeit wie in Munus 1: fünf Jahre ab Ausstellung, ab vier Jahren „läuft ab“.
 * Löschfrist: drei Monate nach Ende der Tätigkeit (siehe loeschenAb()).
 *
 * @property int $id
 * @property int $person_id
 * @property Carbon $ausgestellt_am
 * @property Carbon|null $eingesehen_am
 * @property bool|null $verurteilung
 * @property Carbon|null $taetig_bis
 */
class Fuehrungszeugnis extends Modell
{
    /** Gültigkeit in Jahren; ab GUELTIG_WARNUNG Jahren „läuft ab“. */
    public const GUELTIG_JAHRE = 5;

    public const GUELTIG_WARNUNG = 4;

    /** Löschfrist in Monaten nach Ende der Tätigkeit (§ 72a Abs. 5 SGB VIII). */
    public const LOESCHFRIST_MONATE = 3;

    /** Stand => [Bezeichnung, Farbe] */
    public const STAENDE = [
        'gueltig' => ['gültig', 'success'],
        'laeuft_ab' => ['läuft ab', 'warning'],
        'abgelaufen' => ['abgelaufen', 'danger'],
        'gesperrt' => ['Verurteilung eingetragen', 'danger'],
        'fehlt' => ['fehlt', 'danger'],
        'befreit' => ['befreit', 'gray'],
    ];

    protected $table = 'fuehrungszeugnisse';

    protected $fillable = ['person_id', 'verband_id', 'ausgestellt_am', 'eingesehen_am', 'eingesehen_durch',
        'verurteilung', 'taetig_bis', 'hinweistext', 'aus_zentraldatei'];

    protected function casts(): array
    {
        return [
            'ausgestellt_am' => 'date', 'eingesehen_am' => 'date', 'taetig_bis' => 'date',
            'eingesehen_durch' => 'encrypted', 'hinweistext' => 'encrypted',
            'verurteilung' => VerschluesseltJaNein::class,
        ];
    }

    public function person(): BelongsTo
    {
        return $this->belongsTo(Person::class)->withTrashed();
    }

    public function verband(): BelongsTo
    {
        return $this->belongsTo(Verband::class)->withTrashed();
    }

    public function gueltigBis(): Carbon
    {
        return $this->ausgestellt_am->copy()->addYears(self::GUELTIG_JAHRE);
    }

    /** Stand an einem Tag (Standard: heute), ein Schlüssel aus STAENDE. */
    public function stand(?Carbon $am = null): string
    {
        $am ??= today();

        return match (true) {
            (bool) $this->verurteilung => 'gesperrt',
            $am->gte($this->gueltigBis()) => 'abgelaufen',
            $am->gte($this->ausgestellt_am->copy()->addYears(self::GUELTIG_WARNUNG)) => 'laeuft_ab',
            default => 'gueltig',
        };
    }

    /**
     * Ende der Tätigkeit: das spätere von „tätig bis“ und dem Ende der letzten Freizeit, bei
     * der die Person Mitarbeiter ist. Ohne beides gilt der Tag der Einsicht (dann wurde keine
     * Tätigkeit aufgenommen).
     */
    public function taetigkeitsende(): Carbon
    {
        $freizeit = Anmeldung::query()->mitarbeiter()->gueltig()->where('anmeldungen.person_id', $this->person_id)
            ->join('freizeiten', 'freizeiten.id', '=', 'anmeldungen.freizeit_id')
            ->whereNull('freizeiten.geloescht_am')
            ->max('freizeiten.ende');

        $kandidaten = array_filter([
            $this->taetig_bis,
            $freizeit ? Carbon::parse($freizeit)->startOfDay() : null,
        ]);

        return $kandidaten === [] ? ($this->eingesehen_am ?? $this->angelegt_am ?? today())->copy()->startOfDay() : max($kandidaten);
    }

    /** Tag, ab dem die Angaben gelöscht werden. */
    public function loeschenAb(): Carbon
    {
        return $this->taetigkeitsende()->copy()->addMonths(self::LOESCHFRIST_MONATE);
    }

    /** Alle Führungszeugnisse, deren Löschfrist erreicht ist. @return Collection<int, self> */
    public static function faellige(): Collection
    {
        return static::query()->get()->filter(fn (self $f): bool => $f->loeschenAb()->lte(today()))->values();
    }

    /** Ids der Führungszeugnisse mit eingetragener Verurteilung (verschlüsselt, daher in PHP). @return list<int> */
    public static function mitVerurteilung(): array
    {
        return static::query()->get()->filter(fn (self $f): bool => (bool) $f->verurteilung)->pluck('id')->all();
    }

    public function protokollhinweis(): string
    {
        return 'Führungszeugnis '.($this->person?->protokollhinweis() ?? '?');
    }
}

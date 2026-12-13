<?php

namespace App\Models;

use Illuminate\Validation\ValidationException;

/**
 * Buchungsjahr (Munus 1: Buchungsjahr). Ein gesperrtes (abgeschlossenes) Jahr lässt sich nicht
 * mehr bebuchen; Korrekturen laufen dann über Stornobuchungen im offenen Jahr. Jahre ohne
 * Eintrag sind offen.
 *
 * Ein Statuswechsel ändert den Eintrag und steht mit Benutzer, Zeitpunkt und Begründung im
 * Protokoll. Gelöscht wird ein Buchungsjahr nie. Wieder öffnen geht nur mit Begründung
 * (Recht „buchhaltung.jahresabschluss“, siehe BuchungsjahrPolicy).
 *
 * @property int $id
 * @property int $jahr
 * @property bool $gesperrt
 * @property string|null $begruendung
 */
class Buchungsjahr extends Modell
{
    protected $table = 'buchungsjahre';

    protected $fillable = ['jahr', 'gesperrt', 'begruendung'];

    protected $attributes = ['gesperrt' => true];

    protected function casts(): array
    {
        return ['jahr' => 'integer', 'gesperrt' => 'boolean'];
    }

    protected static function booted(): void
    {
        static::saving(function (self $buchungsjahr): void {
            $buchungsjahr->begruendung = filled($buchungsjahr->begruendung) ? trim((string) $buchungsjahr->begruendung) : null;
            $geoeffnet = ! $buchungsjahr->gesperrt && ($buchungsjahr->exists ? (bool) $buchungsjahr->getOriginal('gesperrt') : false);
            if ($geoeffnet && $buchungsjahr->begruendung === null) {
                throw ValidationException::withMessages(['begruendung' => 'Zum Entsperren eines Buchungsjahres ist eine Begründung nötig.']);
            }
        });
        static::deleting(fn (): bool => false);
    }

    /** Ist das Jahr abgeschlossen? Jahre ohne Eintrag sind offen. */
    public static function istGesperrt(int $jahr): bool
    {
        return static::query()->where('jahr', $jahr)->where('gesperrt', true)->exists();
    }

    /** Schließt ein Jahr ab (legt den Eintrag an, falls es ihn noch nicht gibt). */
    public static function sperren(int $jahr, ?string $begruendung = null): self
    {
        // Munus 1: Das laufende Jahr darf nicht abgeschlossen werden.
        if ($jahr >= (int) today()->year) {
            throw ValidationException::withMessages(['jahr' => 'Das laufende Jahr und künftige Jahre lassen sich nicht abschließen.']);
        }
        $buchungsjahr = static::query()->firstOrNew(['jahr' => $jahr]);
        $buchungsjahr->fill(['gesperrt' => true, 'begruendung' => $begruendung])->save();

        return $buchungsjahr;
    }

    /** Öffnet ein abgeschlossenes Jahr wieder; die Begründung ist Pflicht. */
    public function entsperren(string $begruendung): self
    {
        $this->fill(['gesperrt' => false, 'begruendung' => $begruendung])->save();

        return $this;
    }

    public function protokollhinweis(): string
    {
        return 'Buchungsjahr '.$this->jahr;
    }
}

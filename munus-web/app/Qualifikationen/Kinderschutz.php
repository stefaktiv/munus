<?php

namespace App\Qualifikationen;

use App\Models\Anmeldung;
use App\Models\Einstellung;
use App\Models\Qualifikation;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;

/**
 * Prüfung der Kinderschutzschulungen für kommende Freizeiten (Munus 1: Qualifikationsmenü).
 * Welche Qualifikationsarten genügen, legt die Verwaltung unter „Einstellungen“ fest, getrennt
 * für Freizeitleiter und übrige Mitarbeiter. Ohne gewählte Art entfällt die Prüfung.
 * Eine Qualifikation zählt, wenn sie zu Beginn der Freizeit gültig ist.
 */
class Kinderschutz
{
    public const EINSTELLUNG_LEITUNG = 'qualifikation.kinderschutz_leitung';

    public const EINSTELLUNG_MITARBEITER = 'qualifikation.kinderschutz_mitarbeiter';

    /** Vorgaben aus dem Katalog 18: Grundlagenschulung für die Leitung, sonst auch die Präventionsschulung */
    private const VORGABEN = [self::EINSTELLUNG_LEITUNG => [1001], self::EINSTELLUNG_MITARBEITER => [1000, 1001]];

    /** @return list<int> */
    public static function arten(string $einstellung): array
    {
        $wert = Einstellung::wert($einstellung);

        return array_values(array_map('intval', is_array($wert) ? $wert : self::VORGABEN[$einstellung]));
    }

    /** Arten, die für diese Anmeldung genügen @return list<int> */
    public static function erforderlich(Anmeldung $anmeldung): array
    {
        return self::arten(in_array(Anmeldung::AUFGABE_FREIZEITLEITER, $anmeldung->aufgaben ?? [], true)
            ? self::EINSTELLUNG_LEITUNG : self::EINSTELLUNG_MITARBEITER);
    }

    public static function erfuellt(Anmeldung $anmeldung): bool
    {
        $arten = self::erforderlich($anmeldung);
        if ($arten === [] || $anmeldung->person === null) {
            return true;
        }
        $beginn = $anmeldung->freizeit?->beginn?->copy()->startOfDay() ?? today();

        return $anmeldung->person->qualifikationen->contains(fn (Qualifikation $q): bool => in_array($q->art, $arten, true)
            && ($q->gueltig_bis === null || $q->gueltig_bis->gte($beginn)));
    }

    /** Mitarbeiter kommender Freizeiten ohne ausreichende Schulung @return Collection<int, Anmeldung> */
    public static function fehlende(): Collection
    {
        if (self::arten(self::EINSTELLUNG_LEITUNG) === [] && self::arten(self::EINSTELLUNG_MITARBEITER) === []) {
            return collect();
        }

        return Anmeldung::query()->mitarbeiter()->gueltig()
            ->whereHas('freizeit', fn (Builder $q) => $q->where(fn (Builder $w) => $w->whereNull('ende')->orWhere('ende', '>=', today())))
            ->with(['freizeit', 'person.qualifikationen'])->get()
            ->reject(fn (Anmeldung $a): bool => self::erfuellt($a))->values();
    }

    /** Klartext der genügenden Arten, z. B. für die Anzeige */
    public static function text(Anmeldung $anmeldung): string
    {
        return collect(self::erforderlich($anmeldung))
            ->map(fn (int $art): string => (new Qualifikation(['art' => $art]))->bezeichnung())->implode(' oder ');
    }
}

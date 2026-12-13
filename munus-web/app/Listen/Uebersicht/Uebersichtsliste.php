<?php

namespace App\Listen\Uebersicht;

use App\Listen\Liste;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Katalogwert;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Str;

/**
 * Listen über mehrere Freizeiten auf der Seite „Listen“ (Munus 1: Druckmenü, Bereich
 * „Freizeitlisten“). Welche Angaben eine Liste verlangt, sagt felder(); die Seite zeigt nur
 * diese Felder an.
 */
abstract class Uebersichtsliste extends Liste
{
    /** Gruppen der Auswahl auf der Seite „Listen“ */
    public const GRUPPEN = ['freizeiten' => 'Freizeiten', 'gemeinden' => 'Gemeinden'];

    /** Mögliche Angaben => Bezeichnung */
    public const FELDER = [
        'jahr' => 'Jahr',
        'arten' => 'Art',
        'titel' => 'Titel enthält',
        'von' => 'Beginn ab',
        'bis' => 'Beginn bis',
        'status' => 'Status der Anmeldung',
        'aufgaben' => 'Aufgaben',
        'funktionen' => 'Funktion in der Gemeinde',
    ];

    /** @var list<class-string<Uebersichtsliste>> */
    public const ARTEN = [
        FreizeitenAnmeldestand::class,
        Freizeitenuebersicht::class,
        FreizeitmitarbeiterJahr::class,
        TeilnehmerlisteGlobal::class,
        JahresprogrammListe::class,
        JahresprogrammDetails::class,
        BezahlteBetraege::class,
        GemeindenMitarbeiter::class,
        GemeindenAdressen::class,
    ];

    /** @param  array<string, mixed>  $angaben */
    public function __construct(public readonly array $angaben = []) {}

    public static function gruppe(): string
    {
        return 'freizeiten';
    }

    /** Freizeitlisten nur mit Leserecht für Freizeiten */
    public static function erlaubt(?Benutzer $benutzer): bool
    {
        return (bool) $benutzer?->can('viewAny', Freizeit::class);
    }

    /** Angaben, die die Liste verlangt. @return list<string> */
    public static function felder(): array
    {
        return [];
    }

    /** Angaben, ohne die die Liste nicht erstellt wird. @return list<string> */
    public static function pflichtfelder(): array
    {
        return [];
    }

    public static function schluessel(): string
    {
        return Str::kebab(class_basename(static::class));
    }

    /** @return class-string<Uebersichtsliste>|null */
    public static function klasse(string $schluessel): ?string
    {
        foreach (self::ARTEN as $klasse) {
            if ($klasse::schluessel() === $schluessel) {
                return $klasse;
            }
        }

        return null;
    }

    /** [Gruppe => [Schlüssel => Titel]] @return array<string, array<string, string>> */
    public static function auswahlliste(?Benutzer $benutzer): array
    {
        $liste = [];
        foreach (self::ARTEN as $klasse) {
            if ($klasse::erlaubt($benutzer)) {
                $liste[self::GRUPPEN[$klasse::gruppe()]][$klasse::schluessel()] = ($klasse::nummer() ? $klasse::nummer().' ' : '').$klasse::titel();
            }
        }

        return $liste;
    }

    /** Untertitel unter der Überschrift, aus den Angaben. */
    public function untertitel(): ?string
    {
        $teile = [];
        if ($jahr = $this->jahr()) {
            $teile[] = 'Jahr '.$jahr;
        }
        if ($arten = $this->arten()) {
            $teile[] = implode(', ', array_filter(array_map(fn (int $a): ?string => Katalogwert::klartext(Freizeit::KATALOG_ART, $a), $arten)));
        }
        if (filled($this->angaben['titel'] ?? null)) {
            $teile[] = 'Titel enthält „'.trim((string) $this->angaben['titel']).'“';
        }
        if ($this->von() || $this->bis()) {
            $teile[] = 'Beginn '.trim(($this->von() ? 'ab '.$this->von()->format('d.m.Y') : '').' '.($this->bis() ? 'bis '.$this->bis()->format('d.m.Y') : ''));
        }

        return $teile === [] ? null : implode(' · ', $teile);
    }

    public function kopfdaten(): array
    {
        return [
            'verband' => self::veranstalter(),
            'ueberschrift' => $this->ueberschrift(),
            'freizeit' => $this->untertitel(),
            'id' => null,
            'erstellt' => self::erstellt(),
        ];
    }

    /** Vertrauliche Listen werden im Protokoll vermerkt (ohne einzelnen Datensatz). @return array<string, mixed>|null */
    public function protokolleintrag(string $format): ?array
    {
        return $this->vertraulich() ? ['tabelle' => 'freizeiten', 'datensatz_id' => null,
            'hinweis' => mb_substr(static::titel().' ('.$format.')'.($this->untertitel() ? ': '.$this->untertitel() : ''), 0, 255)] : null;
    }

    public function dateiname(string $endung): string
    {
        return self::dateinameAus($this->ueberschrift().($this->jahr() ? ' '.$this->jahr() : ''), $endung);
    }

    // ------------------------------------------------------------ Angaben

    protected function jahr(): ?int
    {
        $jahr = (int) ($this->angaben['jahr'] ?? 0);

        return $jahr > 1900 ? $jahr : null;
    }

    /** @return list<int> */
    protected function arten(): array
    {
        return array_values(array_map('intval', array_filter((array) ($this->angaben['arten'] ?? []), 'filled')));
    }

    /** @return list<int> */
    protected function aufgaben(): array
    {
        return array_values(array_map('intval', array_filter((array) ($this->angaben['aufgaben'] ?? []), 'filled')));
    }

    /** @return list<int> */
    protected function funktionen(): array
    {
        return array_values(array_map('intval', array_filter((array) ($this->angaben['funktionen'] ?? []), 'filled')));
    }

    protected function von(): ?Carbon
    {
        return filled($this->angaben['von'] ?? null) ? Carbon::parse($this->angaben['von'])->startOfDay() : null;
    }

    protected function bis(): ?Carbon
    {
        return filled($this->angaben['bis'] ?? null) ? Carbon::parse($this->angaben['bis'])->endOfDay() : null;
    }

    /**
     * Freizeiten nach Jahr, Art und Zeitraum, nach Beginn sortiert.
     *
     * @return Builder<Freizeit>
     */
    protected function freizeiten(): Builder
    {
        return Freizeit::query()
            ->when($this->jahr(), fn (Builder $q, int $jahr) => $q->imJahr($jahr))
            ->when($this->arten(), fn (Builder $q, array $arten) => $q->whereIn('art', $arten))
            ->when($this->von(), fn (Builder $q, Carbon $von) => $q->where('beginn', '>=', $von))
            ->when($this->bis(), fn (Builder $q, Carbon $bis) => $q->where('beginn', '<=', $bis))
            ->orderBy('beginn')->orderBy('titel');
    }

    /** Freizeiten, die noch nicht begonnen haben (Munus 1: Beginn ab heute). @return Builder<Freizeit> */
    protected function kuenftigeFreizeiten(): Builder
    {
        return Freizeit::query()->where('beginn', '>=', today())->orderBy('beginn')->orderBy('titel');
    }

    /** Ja-Häkchen wie in den Berichten von Munus 1 */
    protected static function haken(bool $wert): ?string
    {
        return $wert ? '✓' : null;
    }

    /** Teilnehmer auf festen Plätzen (wie die Belegung der Freizeit). */
    protected static function teilnehmerzahl(Freizeit $freizeit): int
    {
        return $freizeit->anmeldungen()->angemeldet()->where('status', '<', Anmeldung::STATUS_MITARBEITER)->count();
    }
}

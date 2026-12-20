<?php

namespace App\Listen;

use App\Models\Anmeldung;
use App\Models\Freizeit;
use App\Models\Freizeitoption;
use App\Models\Ressource;
use Illuminate\Support\Collection;

/**
 * Munus 1: Listen im Menü einer Freizeitoption bzw. Auswahlmöglichkeit („Komplette
 * Personenliste“, „Liste Teilnehmer + Begleitpersonen“, „Liste Mitarbeiter“, „Aufstellung
 * Auswahlmöglichkeiten“): die angemeldeten Personen mit ihrer Wahl, je Auswahlmöglichkeit ein
 * Abschnitt. Wird von der Seite der Option erstellt, nicht aus der Listenauswahl der Freizeit.
 */
class OptionPersonenliste extends Freizeitliste
{
    public const KREISE = ['alle' => 'Teilnehmer und Mitarbeiter', 'teilnehmer' => 'Teilnehmer und Begleitpersonen', 'mitarbeiter' => 'Mitarbeiter'];

    /** @param  string  $kreis  Schlüssel aus KREISE */
    public function __construct(
        public readonly Freizeitoption $option,
        public readonly string $kreis = 'alle',
        public readonly ?Ressource $auswahl = null,
        public readonly bool $ohneWahl = true,
    ) {
        parent::__construct($option->freizeit ?? Freizeit::withTrashed()->findOrFail($option->freizeit_id));
    }

    public static function nummer(): ?int
    {
        return null;
    }

    public static function titel(): string
    {
        return 'Personen zur Option';
    }

    public function ueberschrift(): string
    {
        return ($this->auswahl ? $this->option->titel.': '.$this->auswahl->titel : $this->option->titel)
            .' – '.self::KREISE[$this->kreis];
    }

    public function querformat(): bool
    {
        return false;
    }

    public function abschnitt(): ?string
    {
        return $this->auswahl ? null : 'Auswahl';
    }

    public function datensaetze(): array
    {
        $this->option->loadMissing('ressourcen');
        $reihenfolge = $this->option->ressourcen->pluck('id')->flip();
        $datensaetze = [];
        foreach ($this->personen() as $anmeldung) {
            $wahl = $this->option->auswahlVon($anmeldung->loadMissing('zuordnungen'));
            if (($this->auswahl && $wahl?->id !== $this->auswahl->id) || (! $wahl && ! $this->ohneWahl)) {
                continue;
            }
            $datensaetze[] = $this->personendaten($anmeldung) + [
                'Auswahl' => $wahl?->titel ?? 'Keine Auswahl',
                '_reihenfolge' => $wahl ? (int) $reihenfolge[$wahl->id] : PHP_INT_MAX,
            ];
        }

        return $this->sortieren($datensaetze, ['_reihenfolge', 'Nachname', 'Vorname']);
    }

    public function spalten(): array
    {
        return array_values(array_filter([
            Spalte::nummer(),
            new Spalte('Nachname', 2600, 'Nachname'),
            new Spalte('Vorname', 2200, 'Vorname'),
            new Spalte('Alter', 800, 'Alter', 'rechts'),
            new Spalte('Status', 1800, 'Status'),
            $this->auswahl ? null : new Spalte('Auswahl', 2400, 'Auswahl'),
            new Spalte('Gruppe', 2000, 'Gruppe'),
        ]));
    }

    /** @return Collection<int, Anmeldung> */
    private function personen(): Collection
    {
        return match ($this->kreis) {
            'teilnehmer' => $this->anmeldungen(),
            'mitarbeiter' => $this->mitarbeiteranmeldungen(),
            default => $this->alleAnmeldungen(),
        };
    }
}

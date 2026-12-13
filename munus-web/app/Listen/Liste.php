<?php

namespace App\Listen;

use App\Models\Benutzer;
use App\Models\Freizeit;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;

/**
 * Grundlage jeder Liste, die Ausgabe als PDF, Excel, Rohdaten oder Word erstellt: Freizeitlisten
 * und Listen der Buchhaltung. Eine Liste liefert Datensätze mit allen Angaben (für den
 * Rohdatenexport) und die Spalten für die übrigen Formate.
 *
 * Datensätze, deren Feld „_fett“ wahr ist, erscheinen fett (Summen). Felder, die mit einem
 * Unterstrich beginnen, fehlen in den Rohdaten.
 */
abstract class Liste
{
    /** Kopf wie „Berichtskopf Vorlage FZ breit“ (mit Teilnehmerzahl), „FZ“ oder „FZ Jugendring“. */
    public const KOPF_BREIT = 'breit';

    public const KOPF_SCHMAL = 'schmal';

    public const KOPF_JUGENDRING = 'jugendring';

    /** Kopf ohne Freizeit: Verband, Überschrift und Untertitel (z. B. Jahr). */
    public const KOPF_ALLGEMEIN = 'allgemein';

    /** Nummer des Berichts in Munus 1 (null bei neuen Listen). */
    abstract public static function nummer(): ?int;

    /** Bezeichnung in der Auswahl. */
    abstract public static function titel(): string;

    /** Darf der Benutzer die Liste erstellen? */
    public static function erlaubt(?Benutzer $benutzer): bool
    {
        return $benutzer !== null;
    }

    /** Überschrift im Kopf der Liste. */
    public function ueberschrift(): string
    {
        return static::titel();
    }

    /** @return list<Spalte> */
    abstract public function spalten(): array;

    /** Datensätze mit allen Angaben, schon sortiert. @return list<array<string, mixed>> */
    abstract public function datensaetze(): array;

    /** Angaben für den Kopf: verband, ueberschrift, freizeit (Untertitel), id, erstellt … @return array<string, mixed> */
    abstract public function kopfdaten(): array;

    abstract public function dateiname(string $endung): string;

    /** Feld, nach dem die Liste in Abschnitte geteilt wird (mit Zwischenüberschrift). */
    public function abschnitt(): ?string
    {
        return null;
    }

    /** Schriftfarbe einer Zeile (hexadezimal). @param  array<string, mixed>  $datensatz */
    public function farbe(array $datensatz): ?string
    {
        return null;
    }

    /** Fette Zeile, z. B. Summen. @param  array<string, mixed>  $datensatz */
    public function fett(array $datensatz): bool
    {
        return ($datensatz['_fett'] ?? false) === true;
    }

    /** Laufende Nummer in dieser Zeile? Summenzeilen erhalten keine. @param  array<string, mixed>  $datensatz */
    public function nummeriert(array $datensatz): bool
    {
        return ! $this->fett($datensatz);
    }

    /**
     * Kleine Tabellen vor der eigentlichen Liste: Überschrift und Zeilen; die erste Spalte ist
     * die Bezeichnung.
     *
     * @return list<array{titel: string, zeilen: list<list<string|int|float|null>>}>
     */
    public function vortabellen(): array
    {
        return [];
    }

    /** Zusätzliche Angaben unter dem Kopf: Bezeichnung => Wert. @return array<string, string|int> */
    public function eckdaten(): array
    {
        return [];
    }

    public function kopf(): string
    {
        return self::KOPF_ALLGEMEIN;
    }

    public function querformat(): bool
    {
        return true;
    }

    /** Papierformat; A3 für sehr breite Listen. */
    public function papier(): string
    {
        return 'A4';
    }

    /** Vertrauliche Listen tragen einen Hinweis. */
    public function vertraulich(): bool
    {
        return false;
    }

    /** Hinweis unter der Liste. */
    public function fussnote(): ?string
    {
        return null;
    }

    /** Eintrag im Protokoll beim Ausgeben (nur für vertrauliche Listen). @return array<string, mixed>|null */
    public function protokolleintrag(string $format): ?array
    {
        return null;
    }

    /** „Erstellt durch … am … um … Uhr“ wie im Berichtsfuß von Munus 1. */
    protected static function erstellt(): string
    {
        return 'Erstellt durch '.(Auth::user()?->name() ?? 'Munus').' am '.now()->format('d.m.Y').' um '.now()->format('H:i').' Uhr';
    }

    /** Veranstalter für Listen ohne Freizeit: der Verband der jüngsten Freizeit. */
    protected static function veranstalter(): string
    {
        return Freizeit::query()->whereNotNull('verband_id')->orderByDesc('beginn')->first()?->verband?->name ?? config('app.name');
    }

    protected static function dateinameAus(string $text, string $endung): string
    {
        return Str::slug($text, '-', 'de').'.'.$endung;
    }
}

<?php

namespace App\Listen\Uebersicht;

use App\Listen\Spalte;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Katalogwert;

/**
 * Munus 1: Bericht 96 „Jahresprogramm“ mit allen Angaben je Freizeit für das gedruckte
 * Jahresprogramm. Am besten als Word oder Excel ausgeben und dort weiterbearbeiten.
 */
class JahresprogrammDetails extends Uebersichtsliste
{
    public static function nummer(): ?int
    {
        return 96;
    }

    public static function titel(): string
    {
        return 'Jahresprogramm (mit allen Angaben)';
    }

    public static function felder(): array
    {
        return ['jahr'];
    }

    public static function pflichtfelder(): array
    {
        return ['jahr'];
    }

    public function papier(): string
    {
        return 'A3';
    }

    public function datensaetze(): array
    {
        $zeilen = [];
        foreach (JahresprogrammListe::fuerJahresprogramm($this->freizeiten())->get() as $f) {
            $zeilen[] = [
                'Freizeit-ID' => $f->id, 'Titel' => $f->bezeichnung(), 'Art' => Katalogwert::klartext(Freizeit::KATALOG_ART, $f->art),
                'Zeitraum' => $f->zeitraum(), 'Ort' => trim(($f->ort ?? '').($f->land ? ' ('.Katalogwert::klartext(Freizeit::KATALOG_LAND, $f->land).')' : '')) ?: null,
                'Alter' => $f->alter(),
                'Preis' => self::preis($f),
                'Teilnehmer' => trim(($f->teilnehmer_min ? 'mind. '.$f->teilnehmer_min.' ' : '').($f->teilnehmer_max ? 'höchstens '.$f->teilnehmer_max : '')) ?: null,
                'Leitung' => $f->leitung, 'Beschreibung' => $f->beschreibung, 'Leistungen' => $f->leistungen,
                'Externe Leistungen' => $f->leistungen_extern, 'Preisinformation' => $f->preis_hinweis,
            ];
        }

        return $zeilen;
    }

    private static function preis(Freizeit $f): ?string
    {
        if ($f->preis === null) {
            return null;
        }
        $teile = [Buchung::euro($f->preis)];
        if ((float) $f->anzahlung > 0) {
            $teile[] = 'Anzahlung '.Buchung::euro($f->anzahlung);
        }
        if ($f->fruehbucherrabatt && $f->fruehbucherpreis !== null) {
            $teile[] = 'Frühbucher '.Buchung::euro($f->fruehbucherpreis).($f->fruehbucherrabatt_bis ? ' bis '.$f->fruehbucherrabatt_bis->format('d.m.Y') : '');
        }

        return implode("\n", $teile);
    }

    public function spalten(): array
    {
        return [
            new Spalte('ID', 600, 'Freizeit-ID', 'rechts'),
            new Spalte('Titel', 2400, 'Titel'),
            new Spalte('Art', 1100, 'Art'),
            new Spalte('Zeitraum', 1500, 'Zeitraum'),
            new Spalte('Ort', 1600, 'Ort'),
            new Spalte('Alter', 1000, 'Alter'),
            new Spalte('Preis', 1900, 'Preis'),
            new Spalte('Teilnehmer', 1300, 'Teilnehmer'),
            new Spalte('Leitung', 1500, 'Leitung'),
            new Spalte('Beschreibung', 4200, 'Beschreibung'),
            new Spalte('Leistungen', 2600, 'Leistungen'),
            new Spalte('Ext. Leistungen', 1800, 'Externe Leistungen'),
            new Spalte('Preisinformation', 1800, 'Preisinformation'),
        ];
    }
}

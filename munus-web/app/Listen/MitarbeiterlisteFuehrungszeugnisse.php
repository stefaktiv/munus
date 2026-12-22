<?php

namespace App\Listen;

use App\Models\Anmeldung;
use App\Models\Benutzer;
use Illuminate\Support\Collection;

/**
 * Munus 1: Bericht 75 „Eingesehene Führungszeugnisse von Freizeitmitarbeitern“: das neueste
 * Führungszeugnis je Mitarbeiter (auch auf der Warteliste). Nur mit dem Recht
 * „Führungszeugnisse sehen“, vertraulich, jede Ausgabe im Protokoll.
 */
class MitarbeiterlisteFuehrungszeugnisse extends MitarbeiterlisteGrundlage
{
    public static function nummer(): ?int
    {
        return 75;
    }

    public static function titel(): string
    {
        return 'Eingesehene Führungszeugnisse von Freizeitmitarbeitern';
    }

    public static function erlaubt(?Benutzer $benutzer): bool
    {
        return (bool) ($benutzer?->darf('fuehrungszeugnisse.sehen') || $benutzer?->darf('fuehrungszeugnisse.schreiben'));
    }

    public function vertraulich(): bool
    {
        return true;
    }

    public function farbe(array $datensatz): ?string
    {
        return $this->leiterfarbe($datensatz, self::LILA);
    }

    public function fussnote(): ?string
    {
        return 'Freizeitleiter in lila Schrift';
    }

    public function datensaetze(): array
    {
        $datensaetze = $this->anmeldungen()->map(function (Anmeldung $anmeldung): array {
            $zeugnis = $anmeldung->person->fuehrungszeugnisse()->first();

            return $this->personendaten($anmeldung) + [
                'Führungszeugnis vom' => $zeugnis?->ausgestellt_am->format('d.m.Y'),
                'Eingesehen am' => $zeugnis?->eingesehen_am?->format('d.m.Y'),
                'Eingesehen durch' => $zeugnis?->eingesehen_durch,
            ];
        })->all();

        return $this->sortieren($datensaetze);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Nachname, Vorname', 2730, 'Name'),
            new Spalte('Geb.dat.', 1170, 'Geburtsdatum'),
            new Spalte('E-Mail-Adresse', 4185, 'E-Mail'),
            new Spalte("Führungszeugnis\nausgestellt am", 1995, 'Führungszeugnis vom'),
            new Spalte("Führungszeugnis\neingesehen durch", 4185, 'Eingesehen durch'),
        ];
    }

    /** Wie in Munus 1 auch Mitarbeiter auf der Warteliste, ohne Absagen und Stornierungen. */
    protected function anmeldungen(): Collection
    {
        return $this->freizeit->anmeldungen()->gueltig()->mitarbeiter()->with(['person', 'ressourcen'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null)->values();
    }
}

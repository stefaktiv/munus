<?php

namespace App\Listen;

use App\Models\Anmeldung;

/**
 * Munus 1: Bericht 55 „Mitarbeiterliste mit erweiterten Informationen“: fehlendes
 * Führungszeugnis (Freizeit verlangt eines, kein gültiges vorhanden) und fehlende
 * Elternbestätigung minderjähriger Mitarbeiter.
 */
class MitarbeiterlisteErweitert extends MitarbeiterlisteGrundlage
{
    public static function nummer(): ?int
    {
        return 55;
    }

    public static function titel(): string
    {
        return 'Mitarbeiterliste mit erweiterten Informationen';
    }

    public function datensaetze(): array
    {
        $datensaetze = $this->anmeldungen()->map(function (Anmeldung $anmeldung): array {
            $d = $this->personendaten($anmeldung);

            return $d + [
                'Führungszeugnis fehlt' => in_array($anmeldung->fuehrungszeugnisStand(), ['fehlt', 'abgelaufen', 'gesperrt'], true) ? 'X' : null,
                'Elternbestätigung fehlt' => $d['Alter'] !== null && $d['Alter'] < 18 && ! $anmeldung->elternbestaetigung ? 'X' : null,
                'Anschrift' => implode(', ', array_filter([$d['Straße, Nr.'], $d['PLZ, Ort']])) ?: null,
            ];
        })->all();

        return $this->sortieren($datensaetze);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(447),
            new Spalte('Nachname, Vorname', 2265, 'Name'),
            new Spalte('FÜZ fehlt', 864, 'Führungszeugnis fehlt'),
            new Spalte('EB fehlt', 741, 'Elternbestätigung fehlt'),
            new Spalte('Geb.dat.', 1005, 'Geburtsdatum'),
            new Spalte('Anschrift', 4485, 'Anschrift'),
            new Spalte('Rufnummer', 1635, 'Telefon'),
            new Spalte('E-Mail-Adresse', 3615, 'E-Mail'),
        ];
    }

    public function fussnote(): ?string
    {
        return 'Freizeitleiter in roter Schrift · FÜZ fehlt: der Mitarbeiter muss noch ein Führungszeugnis vorlegen · '
            .'EB fehlt: der minderjährige Mitarbeiter muss noch eine Elternbestätigung vorlegen';
    }
}

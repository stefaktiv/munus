<?php

namespace App\Buchhaltung;

use App\Models\Buchungskategorie;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Musterkontenrahmen für den Start mit der Buchhaltung. Aufbau: 3x und 4x Ausgaben, 8x und 9x
 * Einnahmen; zusammengehörige Bereiche haben dieselbe Endziffer (38/88), „98“ ist der
 * Sammeltopf. Wie in Munus 1 liegt nur das Konto mit der Nummer 99 außerhalb der EÜR;
 * Umbuchungen (89) und der Ausgleich doppelter Umsätze (9998) heben sich in der EÜR auf.
 * Nach der Übernahme lässt sich alles ändern. Die Einordnung sollte ein Steuerberater prüfen.
 */
class Kontenrahmenvorlage
{
    /** Nummer => [Bezeichnung, Freizeiten als Unterkonten, Konten (Nummer => Bezeichnung)] */
    public const KATEGORIEN = [
        30 => ['Freizeiten, Ausgaben', true, [98 => 'Sonstige Freizeitausgaben']],
        36 => ['Sonstige Ausgaben', false, [
            10 => 'Einkauf von Verkaufsartikeln', 20 => 'Dienstfahrzeug', 98 => 'Sonstige Ausgaben']],
        38 => ['Jahresabgrenzung, Ausgaben', false, [10 => 'Ausgaben für das Vorjahr', 20 => 'Ausgaben für das Folgejahr']],
        41 => ['Verwaltung und Geschäftsstelle', false, [
            11 => 'Miete', 12 => 'Nebenkosten', 13 => 'Arbeitsmittel und EDV', 21 => 'Porto',
            22 => 'Telefon und Internet', 23 => 'Bürobedarf', 30 => 'Gehälter',
            34 => 'Ehrenamts- und Übungsleiterpauschalen', 35 => 'Freiwilligendienst',
            41 => 'Software und Hosting', 51 => 'Externe Dienstleister (Lohnabrechnung, Steuerberatung)',
            53 => 'Kontoführungsgebühren', 61 => 'Fortbildung', 62 => 'Reisekosten', 63 => 'Versicherungen',
            65 => 'Fachliteratur', 67 => 'Öffentlichkeitsarbeit']],
        42 => ['Veranstaltungen und Projekte', false, [1 => 'Material', 98 => 'Sonstige Ausgaben']],
        44 => ['Gremien und Beteiligung', false, [
            1 => 'Vorstand', 2 => 'Arbeitskreise', 6 => 'Dank an Ehrenamtliche', 20 => 'Werbung und Jahresprogramm',
            30 => 'Beiträge an Jugendring und Dachverband']],
        80 => ['Freizeiten, Einnahmen', true, [98 => 'Sonstige Freizeiteinnahmen']],
        83 => ['Spenden', false, [10 => 'Spenden allgemein', 20 => 'Spenden zweckgebunden']],
        84 => ['Zuwendungen des Dachverbands oder Trägers', false, [10 => 'Zuwendungen']],
        86 => ['Sonstige Einnahmen', false, [
            2 => 'Verkaufserlöse', 4 => 'Vermietung', 10 => 'Zinserträge', 20 => 'Erstattungen', 98 => 'Sonstige Einnahmen']],
        88 => ['Jahresabgrenzung, Einnahmen', false, [10 => 'Einnahmen für das Vorjahr', 20 => 'Einnahmen für das Folgejahr']],
        89 => ['Umbuchungen und durchlaufende Gelder', false, [
            1 => 'Umbuchung zwischen Finanzkonten', 20 => 'Umbuchung Barkasse', 50 => 'Durchlaufende Gelder']],
        90 => ['Öffentliche Zuschüsse', false, [
            10 => 'Zuschüsse Jugendring', 20 => 'Zuschüsse Land', 30 => 'Zuschüsse Landkreis oder Stadt', 40 => 'Projektförderung']],
        99 => ['Externe Buchungskategorie', false, [98 => 'Ausgleich doppelter Umsätze', 99 => 'Externes Buchungskonto']],
    ];

    /** Nummer der Konten außerhalb der EÜR (wie Munus 1) */
    public const AUSSERHALB_EUER = 99;

    public static function moeglich(): bool
    {
        return ! Buchungskategorie::query()->exists();
    }

    /** Übernimmt die Vorlage; nur solange noch keine Kategorie angelegt ist. Liefert die Zahl der Konten. */
    public static function uebernehmen(): int
    {
        return DB::transaction(function (): int {
            if (! static::moeglich()) {
                throw ValidationException::withMessages(['vorlage' => 'Die Vorlage lässt sich nur übernehmen, solange noch keine Buchungskategorie angelegt ist.']);
            }
            $anzahl = 0;
            foreach (self::KATEGORIEN as $nummer => [$titel, $freizeiten, $konten]) {
                $kategorie = Buchungskategorie::query()->create(['nummer' => $nummer, 'titel' => $titel, 'freizeiten' => $freizeiten]);
                foreach ($konten as $kontonummer => $kontotitel) {
                    $kategorie->konten()->create(['nummer' => $kontonummer, 'titel' => $kontotitel,
                        'ausserhalb_euer' => $kontonummer === self::AUSSERHALB_EUER]);
                    $anzahl++;
                }
            }

            return $anzahl;
        });
    }

    /** Für die Vorschau: Kategorie => Liste „Kontonummer Bezeichnung“ @return array<string, list<string>> */
    public static function vorschau(): array
    {
        $liste = [];
        foreach (self::KATEGORIEN as $nummer => [$titel, $freizeiten, $konten]) {
            $kopf = sprintf('%02d %s', $nummer, $titel).($freizeiten ? ' (Freizeiten als Unterkonten)' : '');
            foreach ($konten as $kontonummer => $kontotitel) {
                $liste[$kopf][] = sprintf('%02d%02d %s', $nummer, $kontonummer, $kontotitel)
                    .($kontonummer === self::AUSSERHALB_EUER ? ' (außerhalb der EÜR)' : '');
            }
        }

        return $liste;
    }
}

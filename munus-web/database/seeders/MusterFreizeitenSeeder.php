<?php

namespace Database\Seeders;

use App\Models\Freizeit;
use App\Models\Verband;
use Illuminate\Database\Seeder;

/**
 * Erfundene Freizeiten, Events und Schulungen rund um das aktuelle Jahr, damit es immer
 * vergangene und kommende gibt. Orte sind Musterorte.
 */
class MusterFreizeitenSeeder extends Seeder
{
    public function run(): void
    {
        $jahr = now()->year;
        $veranstalter = Verband::query()->where('kuerzel', 'MJV')->first();
        $weiterer = Verband::query()->where('kuerzel', 'BV')->first();

        $freizeiten = [
            ['Sommerfreizeit', 'am See', 1000, 1, ($jahr + 1).'-07-27 10:00', ($jahr + 1).'-08-08 16:00', 'Seehausen', 12, 15, 40, 580, 100, 150,
                ['altersgruppe' => 'Jugend', 'abfahrtsort' => 'Musterstadt, Marktplatz', 'anreise' => 'Bus',
                    'fruehbucherrabatt' => true, 'fruehbucherrabatt_bis' => ($jahr + 1).'-02-28', 'fruehbucherpreis' => 540,
                    'leistungen' => 'Busfahrt, Unterkunft im Zeltlager, Vollverpflegung, Programm',
                    'beschreibung' => 'Zwölf Tage Zeltlager am See mit Kanu, Geländespiel und Lagerfeuer.', 'fuehrungszeugnis_erforderlich' => true]],
            ['Jungscharlager', null, 1000, 1, ($jahr + 1).'-05-22 15:00', ($jahr + 1).'-05-25 13:00', 'Waldheim', 8, 12, 30, 120, 30, 40,
                ['altersgruppe' => 'Jungschar', 'anreise' => 'eigene Anreise', 'gruppen' => true, 'fuehrungszeugnis_erforderlich' => true]],
            ['Mitarbeiterschulung', 'Grundkurs', 3000, 2, ($jahr + 1).'-03-13 18:00', ($jahr + 1).'-03-15 14:00', 'Musterstadt', 16, 99, 25, 60, 0, 0,
                ['leistungen' => 'Unterkunft, Verpflegung, Material']],
            ['Skifreizeit', null, 1000, 1, $jahr.'-02-14 06:00', $jahr.'-02-21 20:00', 'Bergdorf', 14, 18, 35, 690, 150, 200,
                ['land' => 151, 'anreise' => 'Bus', 'schwimmbadbesuch' => false, 'gruppenrabatt' => true, 'gruppenpreis' => 650]],
            ['Kinderbibeltage', null, 2000, 5, $jahr.'-10-19 09:00', $jahr.'-10-21 16:00', 'Musterstadt', 6, 11, 50, 15, 0, 0,
                ['preis_hinweis' => 'Geschwister zahlen die Hälfte']],
        ];

        foreach ($freizeiten as [$titel, $zusatz, $art, $status, $beginn, $ende, $ort, $min, $max, $plaetze, $preis, $anzahlung, $mitarbeiter, $weitere]) {
            $freizeit = Freizeit::query()->create([
                'titel' => $titel, 'titel_zusatz' => $zusatz, 'art' => $art, 'status' => $status,
                'verband_id' => $veranstalter?->id, 'beginn' => $beginn, 'ende' => $ende, 'ort' => $ort, 'land' => $weitere['land'] ?? 0,
                'alter_min' => $min, 'alter_max' => $max, 'teilnehmer_max' => $plaetze, 'teilnehmer_min' => (int) ($plaetze / 3),
                'preis' => $preis, 'anzahlung' => $anzahlung, 'mitarbeiterpreis' => $mitarbeiter,
                'leitung' => 'Max Mustermann', 'bestaetigungsart' => 203, 'veroeffentlichung' => 20, ...$weitere,
            ]);
            if ($titel === 'Sommerfreizeit' && $weiterer) {
                $freizeit->weitereVeranstalter()->attach($weiterer);
            }
        }
    }
}

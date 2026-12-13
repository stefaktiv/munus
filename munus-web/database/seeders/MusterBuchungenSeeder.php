<?php

namespace Database\Seeders;

use App\Buchhaltung\Teilnehmerkonto;
use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungskonto;
use App\Models\Buchungsschlagwort;
use App\Models\Freizeit;
use App\Models\Person;
use Illuminate\Database\Seeder;

/**
 * Erfundene Buchungen zu den Musterfreizeiten und zum Musterkontenrahmen: Geldeingänge auf
 * die Teilnehmerkonten, Planwerte, Kostenrahmen, Ausgaben einer Freizeit, Verwaltungskosten und eine Spende.
 */
class MusterBuchungenSeeder extends Seeder
{
    public function run(): void
    {
        $jahr = now()->year;
        $konto = fn (string $titel): ?int => Buchungskonto::query()->where('titel', $titel)->value('id');
        $person = fn (string $vorname): ?int => Person::query()->where('vorname', $vorname)->value('id');
        $anmeldung = fn (string $freizeit, string $vorname): ?Anmeldung => Anmeldung::query()
            ->whereHas('freizeit', fn ($q) => $q->where('titel', $freizeit))
            ->whereHas('person', fn ($q) => $q->where('vorname', $vorname))->first();

        // Die Teilnehmergebühren entstehen beim Anmelden automatisch; hier nur die Geldeingänge
        foreach ([['Lena', null], ['Paul', 100]] as [$vorname, $gezahlt]) {
            if ($a = $anmeldung('Sommerfreizeit', $vorname)) {
                Buchung::query()->create(['datum' => "{$jahr}-12-01", 'betrag' => $gezahlt ?? Teilnehmerkonto::offen($a),
                    'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $a->id, 'text' => "Überweisung {$vorname}"]);
            }
        }

        // Planwerte der Sommerfreizeit
        if ($sommer = Freizeit::query()->where('titel', 'Sommerfreizeit')->value('id')) {
            foreach ([[131, -45, 'Zeltplatz pro Teilnehmer'], [132, -45, 'Zeltplatz pro Mitarbeiter'], [134, -350, 'Busfahrt'], [34, 300, 'Zuschuss Jugendring']] as [$art, $betrag, $text]) {
                Buchung::query()->create(['datum' => "{$jahr}-10-01", 'betrag' => $betrag, 'buchungsart_id' => $art, 'freizeit_id' => $sommer, 'text' => $text]);
            }
        }

        // Kostenrahmen der Verwaltung
        foreach ([['Portokosten', -200], ['Spenden allgemein', 1000]] as [$titel, $betrag]) {
            if ($id = $konto($titel)) {
                Buchung::query()->create(['datum' => "{$jahr}-01-01", 'betrag' => $betrag, 'buchungsart_id' => Buchungsart::KOSTENRAHMEN,
                    'buchungskonto_id' => $id, 'text' => 'Kostenrahmen '.$jahr]);
            }
        }

        if ($sommer = Freizeit::query()->where('titel', 'Sommerfreizeit')->value('id')) {
            Buchung::query()->create(['datum' => "{$jahr}-11-15", 'betrag' => -1200, 'buchungsart_id' => Buchungsart::AUSGABE,
                'freizeit_id' => $sommer, 'text' => 'Anzahlung Zeltplatz', 'belegnummer' => 'R-2041']);
            Buchung::query()->create(['datum' => "{$jahr}-11-25", 'betrag' => -86.40, 'buchungsart_id' => Buchungsart::AUSGABE,
                'freizeit_id' => $sommer, 'text' => 'Bastelmaterial', 'beleg_fehlt' => true,
                'buchungsschlagwort_id' => Buchungsschlagwort::query()->where('titel', 'Bastelmaterial aller Freizeiten')->value('id')]);
        }

        if ($porto = $konto('Portokosten')) {
            Buchung::query()->create(['datum' => "{$jahr}-03-05", 'betrag' => -12.50, 'buchungsart_id' => Buchungsart::AUSGABE,
                'buchungskonto_id' => $porto, 'text' => 'Briefmarken', 'belegnummer' => 'K-12']);
        }
        if (($spenden = $konto('Spenden allgemein')) && ($erika = $person('Erika'))) {
            Buchung::query()->create(['datum' => "{$jahr}-06-18", 'betrag' => 150, 'buchungsart_id' => 21,
                'buchungskonto_id' => $spenden, 'person_id' => $erika, 'text' => 'Spende Jugendarbeit',
                'buchungsschlagwort_id' => Buchungsschlagwort::query()->where('titel', 'Sozialfonds')->value('id')]);
        }
    }
}

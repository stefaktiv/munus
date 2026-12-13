<?php

namespace Database\Seeders;

use App\Buchhaltung\Zuwendungen;
use App\Models\Adresse;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungskonto;
use App\Models\Einstellung;
use App\Models\Person;
use App\Models\Verband;
use App\Versand\Druck;
use Illuminate\Database\Seeder;

/**
 * Erfundene Angaben für Zuwendungsbestätigungen: Anschrift des Musterjugendverbands,
 * Einstellungen (Musterfinanzamt) und eine Sammelbestätigung für zwei Spenden des Vorjahres.
 * Die Spende des laufenden Jahres bleibt offen, damit sich das Ausstellen ausprobieren lässt.
 */
class MusterZuwendungenSeeder extends Seeder
{
    public function run(): void
    {
        $verband = Verband::query()->where('kuerzel', 'MJV')->first();
        $erika = Person::query()->where('vorname', 'Erika')->first();
        $spenden = Buchungskonto::query()->where('titel', 'Spenden allgemein')->value('id');
        if ($verband === null || $erika === null || $spenden === null) {
            return;
        }
        if (! $verband->adressen()->exists()) {
            $verband->adressen()->attach(Adresse::query()->create(['strasse' => 'Musterstraße', 'hausnummer_von' => 1,
                'plz' => '77777', 'ort' => 'Musterstadt', 'land' => Adresse::DEUTSCHLAND]), ['zuordnung_quelle' => 'Musterdaten']);
        }

        Einstellung::setzen(Druck::EINSTELLUNG_ABSENDER, $verband->id);
        Zuwendungen::einstellungenSpeichern([
            'verband_id' => $verband->id, 'vorlage' => 'koerperschaft', 'zwecke' => 'der Jugendhilfe',
            'finanzamt' => 'Musterstadt', 'steuernummer' => '77/777/77777', 'bescheid' => 'freistellung',
            'bescheid_datum' => now()->subYear()->startOfYear()->addMonths(2)->toDateString(),
            'veranlagungszeitraum' => (now()->year - 4).' bis '.(now()->year - 2),
            'ort' => 'Musterstadt', 'unterzeichner' => 'Admin Munus', 'funktion' => 'Kassierer', 'maschinell' => false,
        ]);

        $vorjahr = now()->year - 1;
        foreach ([["{$vorjahr}-03-14", 50, Buchungsart::SPENDE], ["{$vorjahr}-11-30", 120, Buchungsart::SPENDE_VERZICHT_AUFWENDUNGSERSATZ]] as [$datum, $betrag, $art]) {
            Buchung::query()->create(['datum' => $datum, 'betrag' => $betrag, 'buchungsart_id' => $art,
                'buchungskonto_id' => $spenden, 'person_id' => $erika->id, 'text' => 'Spende Jugendarbeit']);
        }
        Zuwendungen::ausstellen('person', $erika->id, $vorjahr);
    }
}

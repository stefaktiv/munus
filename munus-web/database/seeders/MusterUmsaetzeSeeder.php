<?php

namespace Database\Seeders;

use App\Models\Anmeldung;
use App\Models\Konto;
use App\Models\Umsatz;
use App\Models\Verband;
use Illuminate\Database\Seeder;

/**
 * Erfundene Finanzkonten des Musterjugendverbands (Bankkonto mit Onlinebanking und Barkasse)
 * mit einigen offenen Umsätzen. Die IBAN ist eine bekannte Test-IBAN.
 */
class MusterUmsaetzeSeeder extends Seeder
{
    public function run(): void
    {
        $verband = Verband::query()->where('kuerzel', 'MJV')->first();
        if ($verband === null) {
            return;
        }
        $jahr = now()->year;

        $bank = Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'iban' => 'DE89370400440532013000',
            'bic' => 'COBADEFFXXX', 'bank' => 'Musterbank', 'zusatz' => 'Girokonto', 'onlinebanking' => true]);
        $kasse = Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'zusatz' => 'Handkasse', 'barkonto' => true]);
        $verband->konten()->attach([$bank->id, $kasse->id]);

        $paul = Anmeldung::query()->whereHas('freizeit', fn ($q) => $q->where('titel', 'Sommerfreizeit'))
            ->whereHas('person', fn ($q) => $q->where('vorname', 'Paul'))->value('id');

        // Anfangsbestände beim Start mit Munus (Bank: sonst aus dem ersten Kontoauszug)
        Umsatz::anfangsbestandErfassen($bank->id, "{$jahr}-01-01", 1850);
        Umsatz::anfangsbestandErfassen($kasse->id, "{$jahr}-11-02", 200);

        foreach ([
            [$bank, "{$jahr}-12-03", 480, 'Max Mustermann', 'Restzahlung Sommerfreizeit Anmeldung '.($paul ?? '0')],
            [$bank, "{$jahr}-12-04", -59.90, 'Musterdruckerei', 'Rechnung 2026-117 Rundbrief'],
            [$bank, "{$jahr}-12-05", 250, 'Erika Musterfrau', 'Spende Jugendarbeit'],
            [$kasse, "{$jahr}-11-20", -23.80, 'Bastelladen', 'Bastelmaterial'],
        ] as [$konto, $tag, $betrag, $name, $zweck]) {
            Umsatz::query()->create(['konto_id' => $konto->id, 'buchungstag' => $tag, 'betrag' => $betrag,
                'gegenkonto_name' => $name, 'verwendungszweck' => $zweck]);
        }
    }
}

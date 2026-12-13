<?php

namespace Database\Seeders;

use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Ressource;
use Illuminate\Database\Seeder;

/**
 * Erfundene Optionen und Gruppen zu den Musterfreizeiten, dazu die Auswahl einiger
 * Musteranmeldungen.
 */
class MusterOptionenSeeder extends Seeder
{
    public function run(): void
    {
        $sommer = Freizeit::query()->where('titel', 'Sommerfreizeit')->first();
        $jungschar = Freizeit::query()->where('titel', 'Jungscharlager')->first();

        if ($sommer) {
            $sommer->update(['gruppen' => true]);
            $tshirt = $sommer->optionen()->create(['titel' => 'T-Shirt-Größe', 'beschreibung' => 'Jeder bekommt ein Freizeit-T-Shirt.']);
            foreach (['S', 'M', 'L', 'XL'] as $i => $groesse) {
                $tshirt->ressourcen()->create(['titel' => $groesse, 'sortierung' => $i]);
            }
            $zusatz = $sommer->optionen()->create(['titel' => 'Zusatzangebote', 'anzahl_pro_person' => 2, 'vorlage' => true,
                'beschreibung' => 'Bis zu zwei Angebote wählbar.']);
            $zusatz->ressourcen()->create(['titel' => 'Kanutour', 'aufpreis' => 25, 'max_gesamt' => 20, 'zielgruppe' => 1, 'sortierung' => 1]);
            $zusatz->ressourcen()->create(['titel' => 'Kletterpark', 'aufpreis' => 30, 'max_gesamt' => 10, 'zielgruppe' => 1, 'sortierung' => 2]);

            $zelt1 = $sommer->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Zelt 1', 'max_gesamt' => 8,
                'nur_weiblich' => true, 'zielgruppe' => 1, 'person_id' => $this->personId('Anna')]);
            $zelt2 = $sommer->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Zelt 2', 'max_gesamt' => 8,
                'nur_maennlich' => true, 'zielgruppe' => 1, 'person_id' => $this->personId('Max')]);

            $this->zuordnen($sommer, 'Lena', [$zelt1->id, $tshirt->ressourcen()->where('titel', 'M')->value('id'), $zusatz->ressourcen()->where('titel', 'Kanutour')->value('id')]);
            $this->zuordnen($sommer, 'Paul', [$zelt2->id, $tshirt->ressourcen()->where('titel', 'L')->value('id')]);
        }

        if ($jungschar) {
            $fuechse = $jungschar->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Füchse', 'max_gesamt' => 10, 'zielgruppe' => 1]);
            $jungschar->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Adler', 'max_gesamt' => 10, 'zielgruppe' => 1]);
            $this->zuordnen($jungschar, 'Lena', [$fuechse->id]);
        }
    }

    private function personId(string $vorname): ?int
    {
        return Person::query()->where('vorname', $vorname)->value('id');
    }

    /** @param  list<int|null>  $ressourcen */
    private function zuordnen(Freizeit $freizeit, string $vorname, array $ressourcen): void
    {
        $anmeldung = Anmeldung::query()->where('freizeit_id', $freizeit->id)->where('person_id', $this->personId($vorname))->first();
        foreach (array_filter($ressourcen) as $id) {
            if ($anmeldung) {
                AnmeldungRessource::query()->firstOrCreate(['anmeldung_id' => $anmeldung->id, 'ressource_id' => $id]);
            }
        }
    }
}

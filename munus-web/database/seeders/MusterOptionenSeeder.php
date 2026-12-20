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
            // Je Option genau eine Wahl; Zusatzangebote mit Aufpreis daher als eigene Option mit „Ja“ und „Nein“
            $kanu = $sommer->optionen()->create(['titel' => 'Kanutour', 'vorlage' => true, 'oberste_auswahl_standard' => true,
                'beschreibung' => 'Ganztägige Kanutour auf dem See.']);
            $kanu->ressourcen()->create(['titel' => 'Nein', 'zielgruppe' => 1, 'sortierung' => 1]);
            $kanu->ressourcen()->create(['titel' => 'Ja', 'aufpreis' => 25, 'max_gesamt' => 20, 'zielgruppe' => 1, 'sortierung' => 2]);
            $zimmer = $sommer->optionen()->create(['titel' => 'Unterkunft', 'beschreibung' => 'Mädchen und Jungen schlafen getrennt.']);
            $zimmer->ressourcen()->create(['titel' => 'Zelt', 'zielgruppe' => 7, 'sortierung' => 1]);
            $zimmer->ressourcen()->create(['titel' => 'Hütte', 'aufpreis' => 30, 'max_gesamt' => 8, 'geschlecht_egal' => false,
                'max_maennlich' => 4, 'max_weiblich' => 4, 'zielgruppe' => 7, 'sortierung' => 2]);

            $zelt1 = $sommer->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Zelt 1', 'max_gesamt' => 8,
                'nur_weiblich' => true, 'zielgruppe' => 1, 'person_id' => $this->personId('Anna')]);
            $zelt2 = $sommer->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Zelt 2', 'max_gesamt' => 8,
                'nur_maennlich' => true, 'zielgruppe' => 1, 'person_id' => $this->personId('Max')]);

            $this->zuordnen($sommer, 'Lena', [$zelt1->id, $tshirt->ressourcen()->where('titel', 'M')->value('id'), $kanu->ressourcen()->where('titel', 'Ja')->value('id'),
                $zimmer->ressourcen()->where('titel', 'Zelt')->value('id')]);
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

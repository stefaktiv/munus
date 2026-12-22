<?php

namespace Tests\Feature;

use App\Filament\Pages\Drucken;
use App\Filament\Pages\Einstellungen;
use App\Filament\Resources\Personen\Seiten\PersonenListe;
use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Einstellung;
use App\Models\Freizeit;
use App\Models\Gemeinde;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\PersonVerband;
use App\Models\Rolle;
use App\Models\Verband;
use App\Versand\Anschrift;
use App\Versand\Druck;
use App\Versand\Empfaenger;
use App\Versand\Empfaengerauswahl;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Livewire\Livewire;
use Tests\TestCase;

class DruckenTest extends TestCase
{
    use RefreshDatabase;

    private Gemeinde $gemeinde;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed(MusterStammdatenSeeder::class);
        $this->gemeinde = Gemeinde::query()->where('aktuell', true)->firstOrFail();
        $this->anmelden('mitarbeiter');
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function anmelden(string $rolle): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    private function person(string $vorname, string $nachname, bool $mitAdresse = true, array $adresse = []): Person
    {
        $person = Person::query()->create(['vorname' => $vorname, 'nachname' => $nachname, 'geburtsdatum' => '2010-03-15', 'geburtstag_im_kalender' => true]);
        if ($mitAdresse) {
            $person->adressen()->attach(Adresse::query()->create(['strasse' => 'Musterstraße', 'hausnummer_von' => 1, 'plz' => '77777',
                'ort' => 'Musterstadt', 'land' => Adresse::DEUTSCHLAND, ...$adresse]), ['zuordnung_quelle' => 'Test']);
        }

        return $person;
    }

    /** @return list<string> */
    private function namen(array $daten): array
    {
        return Empfaengerauswahl::empfaenger($daten)->map(fn (Empfaenger $e) => $e->name)->all();
    }

    private static function seiten(string $pdf): int
    {
        return preg_match_all('#/Type\s*/Page[^s]#', $pdf);
    }

    public function test_anschrift_mit_zusatz_und_newslettersperre(): void
    {
        $anna = $this->person('Anna', 'Muster', true, ['zusatz' => 'c/o Familie Beispiel']);
        $this->assertSame(['c/o Familie Beispiel', 'Musterstraße 1', '77777 Musterstadt'], Anschrift::zeilen($anna));

        $anna->adressen()->first()->update(['newslettersperre' => true]);
        $this->assertNull(Anschrift::zeilen($anna->fresh(), true));
        $this->assertNotNull(Anschrift::zeilen($anna->fresh()));

        $anna->adressen()->updateExistingPivot($anna->adressen()->first()->id, ['inaktuell' => true]);
        $this->assertNull(Anschrift::zeilen($anna->fresh()));
    }

    public function test_empfaengerkreise(): void
    {
        $freizeit = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00', 'preis' => 290]);
        $lena = $this->person('Lena', 'Muster');
        $paul = $this->person('Paul', 'Muster');
        $erika = $this->person('Erika', 'Warte');
        $max = $this->person('Max', 'Leiter');
        $anonym = $this->person('Anonym', 'Person');
        $anonym->forceFill(['anonymisiert' => true])->save();
        foreach ([[$lena, []], [$paul, ['stornierung' => true]], [$erika, ['warteliste' => true]], [$anonym, []],
            [$max, ['status' => Anmeldung::STATUS_MITARBEITER]]] as [$p, $d]) {
            Anmeldung::query()->create(['freizeit_id' => $freizeit->id, 'person_id' => $p->id, ...$d]);
        }
        $this->assertSame(['Lena Muster'], $this->namen(['kreis' => 'teilnehmer', 'freizeit_id' => $freizeit->id]));
        $this->assertSame(['Max Leiter'], $this->namen(['kreis' => 'mitarbeiter', 'freizeit_id' => $freizeit->id]));
        $this->assertSame('Sommerfreizeit', Empfaengerauswahl::empfaenger(['kreis' => 'teilnehmer', 'freizeit_id' => $freizeit->id])->first()->zusatz);

        // Gemeindemitarbeiter nach Funktion; beendete Aufgaben zählen nicht, mehrere Aufgaben nur einmal
        $zuordnung = PersonGemeinde::query()->create(['person_id' => $lena->id, 'gemeinde_id' => $this->gemeinde->id, 'mitglied' => true]);
        $zuordnung->aufgaben()->create(['art' => 1, 'funktion' => 10100]);
        $zuordnung->aufgaben()->create(['art' => 1, 'funktion' => 10200]);
        PersonGemeinde::query()->create(['person_id' => $paul->id, 'gemeinde_id' => $this->gemeinde->id])
            ->aufgaben()->create(['art' => 1, 'funktion' => 10100, 'ende' => '2025-12-31']);
        $this->assertSame(['Lena Muster'], $this->namen(['kreis' => 'gemeindemitarbeiter', 'funktionen' => [10100]]));
        $this->assertSame(['Lena Muster'], $this->namen(['kreis' => 'gemeindemitarbeiter']));
        $this->assertSame([], $this->namen(['kreis' => 'gemeindemitarbeiter', 'funktionen' => [10300]]));
        $this->assertSame($this->gemeinde->bezeichnung(), Empfaengerauswahl::person($lena)->gemeinde);

        $verband = Verband::query()->firstOrFail();
        PersonVerband::query()->create(['person_id' => $max->id, 'verband_id' => $verband->id, 'arbeitsbereich' => 1]);
        PersonVerband::query()->create(['person_id' => $erika->id, 'verband_id' => $verband->id, 'arbeitsbereich' => 1, 'inaktuell' => true]);
        $this->assertSame(['Max Leiter'], $this->namen(['kreis' => 'verbandsmitarbeiter', 'verband_id' => $verband->id]));

        $this->assertCount(4, $this->namen(['kreis' => 'geburtstage', 'monat' => 3]));
        $this->assertSame([], $this->namen(['kreis' => 'geburtstage', 'monat' => 4]));
        $this->assertSame(['Paul Muster', 'Lena Muster'], array_reverse($this->namen(['kreis' => 'personen', 'personen' => [$lena->id, $paul->id]])));
        $this->assertNotContains('Ehemalige Gemeinde Altdorf', $this->namen(['kreis' => 'gemeinden']));
        $this->assertSame([], $this->namen(['kreis' => 'unbekannt']));
    }

    public function test_pdf_formate_und_startposition(): void
    {
        $verband = Verband::query()->firstOrFail();
        $verband->adressen()->attach(Adresse::query()->create(['strasse' => 'Verbandsweg', 'hausnummer_von' => 2, 'plz' => '77777', 'ort' => 'Musterstadt']));
        Einstellung::setzen(Druck::EINSTELLUNG_ABSENDER, $verband->id);
        $this->assertSame($verband->name.' · Verbandsweg 2 · 77777 Musterstadt', Druck::absender());

        $ids = collect(range(1, 5))->map(fn (int $i) => $this->person("Person{$i}", 'Muster')->id)->all();
        $ids[] = $this->person('Ohne', 'Anschrift', false)->id;
        $liste = Empfaengerauswahl::empfaenger(['kreis' => 'personen', 'personen' => $ids]);

        $this->assertSame(5, self::seiten(Druck::pdf($liste, 'rolle_adresse')));
        $this->assertSame(6, self::seiten(Druck::pdf($liste, 'rolle_namensschild')));
        $this->assertSame(1, self::seiten(Druck::pdf($liste, 'a4_70x36')));
        $this->assertSame(2, self::seiten(Druck::pdf($liste, 'a4_70x36', true, 22)));
        $this->assertSame(1, self::seiten(Druck::pdf($liste, 'a4_99x38', true, 10)));
        $this->assertSame(2, self::seiten(Druck::pdf($liste, 'a4_99x38', true, 11)));
        $this->assertSame(5, self::seiten(Druck::pdf($liste, 'umschlag_c5', false)));
    }

    public function test_seite_massenaktion_und_einstellung(): void
    {
        $lena = $this->person('Lena', 'Muster');
        $ohne = $this->person('Ohne', 'Anschrift', false);

        Livewire::test(PersonenListe::class)->set('suchfelder', ['nachname' => '*'])->call('personenSuchen')->callTableBulkAction('drucken', [$lena, $ohne])
            ->assertRedirect(Drucken::getUrl(['auswahl' => 1]));
        $this->assertEqualsCanonicalizing([$lena->id, $ohne->id], session(Empfaengerauswahl::SITZUNG));

        $this->get(Drucken::getUrl(['auswahl' => 1]))->assertOk()->assertSee('2 Empfänger, davon 1 ohne gültige Anschrift');
        Livewire::withQueryParams(['auswahl' => 1])->test(Drucken::class)
            ->assertSet('data.kreis', 'personen')
            ->set('data.format', 'a4_99x38')
            ->call('erstellen')->assertFileDownloaded('a4-99x38-2026-12-10.pdf');

        Livewire::test(Drucken::class)->set('data.kreis', 'personen')->set('data.personen', [$ohne->id])
            ->call('erstellen')->assertNotified('Keine Empfänger mit Anschrift ausgewählt.');

        // Absender in den Einstellungen (Verwaltung)
        $this->anmelden('verwaltung');
        $verband = Verband::query()->firstOrFail();
        Livewire::test(Einstellungen::class)->set('data.absender', $verband->id)->call('speichern');
        $this->assertSame($verband->id, Einstellung::wert(Druck::EINSTELLUNG_ABSENDER));

        $this->anmelden('nur_lesen');
        $this->assertFalse(Drucken::canAccess());
    }
}

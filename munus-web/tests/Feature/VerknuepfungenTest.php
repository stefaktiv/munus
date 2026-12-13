<?php

namespace Tests\Feature;

use App\Filament\Resources\Gemeinden\Seiten\GemeindeBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonAnsehen;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Filament\Verknuepfungen\BeziehungenRelationManager;
use App\Filament\Verknuepfungen\PersonGemeindeRelationManager;
use App\Filament\Verknuepfungen\PersonVerbandRelationManager;
use App\Models\Benutzer;
use App\Models\Gemeinde;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\PersonBeziehung;
use App\Models\PersonGemeinde;
use App\Models\PersonVerband;
use App\Models\Protokolleintrag;
use App\Models\Rolle;
use App\Models\Verband;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class VerknuepfungenTest extends TestCase
{
    use RefreshDatabase;

    private Person $max;

    private Person $anna;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        $this->max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $this->anna = Person::query()->where('vorname', 'Anna')->firstOrFail();
    }

    private function anmelden(string $rolle = 'mitarbeiter'): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    public function test_gedrehte_beziehung(): void
    {
        $this->assertSame(201, PersonBeziehung::gedreht(101));
        $this->assertSame(102, PersonBeziehung::gedreht(202));
        $this->assertSame(303, PersonBeziehung::gedreht(303));
        $this->assertNull(PersonBeziehung::gedreht(999));
        $this->assertNull(PersonBeziehung::gedreht(null));
    }

    public function test_beziehung_wird_als_paar_gepflegt(): void
    {
        $this->anmelden();
        $parameter = ['ownerRecord' => $this->max, 'pageClass' => PersonBearbeiten::class];

        // „Anna ist Tochter von Max“ → bei Anna: „Max ist Vater von Anna“
        Livewire::test(BeziehungenRelationManager::class, $parameter)
            ->callAction(TestAction::make(CreateAction::class)->table(), ['bezugsperson_id' => $this->anna->id, 'beziehung' => 101, 'hinweistext' => 'Patenkind'])
            ->assertHasNoFormErrors();

        $hin = $this->max->beziehungen()->sole();
        $zurueck = $this->anna->beziehungen()->sole();
        $this->assertSame([$this->anna->id, 101], [$hin->bezugsperson_id, $hin->beziehung]);
        $this->assertSame([$this->max->id, 201, 'Patenkind'], [$zurueck->bezugsperson_id, $zurueck->beziehung, $zurueck->hinweistext]);

        // Je Paar nur eine Beziehung
        Livewire::test(BeziehungenRelationManager::class, $parameter)
            ->callAction(TestAction::make(CreateAction::class)->table(), ['bezugsperson_id' => $this->anna->id, 'beziehung' => 401])
            ->assertHasFormErrors(['bezugsperson_id' => 'unique']);

        // Ändern auf der anderen Seite gleicht das Gegenstück an
        Livewire::test(BeziehungenRelationManager::class, ['ownerRecord' => $this->anna, 'pageClass' => PersonBearbeiten::class])
            ->callAction(TestAction::make(EditAction::class)->table($zurueck), ['beziehung' => 401, 'inaktuell' => true])
            ->assertHasNoFormErrors();
        $hin->refresh();
        $this->assertSame(401, $hin->beziehung);
        $this->assertTrue($hin->inaktuell);
        $this->assertNotNull($hin->inaktuell_seit);

        // Entfernen löscht beide
        Livewire::test(BeziehungenRelationManager::class, $parameter)
            ->callAction(TestAction::make(DeleteAction::class)->table($hin));
        $this->assertSame(0, PersonBeziehung::query()->count());
        $this->assertFalse(Katalogwert::query()->where('katalog', 41)->where('wert', 101)->firstOrFail()->wirdVerwendet());
    }

    public function test_person_in_gemeinde_mit_aufgaben_von_beiden_seiten(): void
    {
        $this->anmelden();
        $gemeinde = Gemeinde::query()->where('name', 'Gemeinde am Markt')->firstOrFail();

        $this->assertSame('Gemeinden', PersonGemeindeRelationManager::getTitle($this->max, PersonBearbeiten::class));
        $this->assertSame('Personen', PersonGemeindeRelationManager::getTitle($gemeinde, GemeindeBearbeiten::class));

        Livewire::test(PersonGemeindeRelationManager::class, ['ownerRecord' => $this->max, 'pageClass' => PersonBearbeiten::class])
            ->callAction(TestAction::make(CreateAction::class)->table(), [
                'gemeinde_id' => $gemeinde->id, 'mitglied' => true, 'mitglied_seit' => '2001-05-01',
                'aufgaben' => [['funktion' => 10400, 'art' => 10, 'beginn' => '2015-09-01']],
            ])
            ->assertHasNoFormErrors();

        $verknuepfung = PersonGemeinde::query()->sole();
        $this->assertSame([$this->max->id, $gemeinde->id], [$verknuepfung->person_id, $verknuepfung->gemeinde_id]);
        $this->assertSame(['Mitglied'], $verknuepfung->arten());
        $this->assertSame(['Jugendarbeit (Ehrenamtlicher Mitarbeiter)'], $verknuepfung->aufgaben->map->bezeichnung()->all());
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'person_gemeinde')
            ->where('hinweis', 'Mustermann, Max – Gemeinde am Markt Musterstadt')->exists());

        // Bei der Gemeinde sichtbar; dieselbe Person kein zweites Mal
        Livewire::test(PersonGemeindeRelationManager::class, ['ownerRecord' => $gemeinde, 'pageClass' => GemeindeBearbeiten::class])
            ->assertCanSeeTableRecords([$verknuepfung])
            ->callAction(TestAction::make(CreateAction::class)->table(), ['person_id' => $this->max->id])
            ->assertHasFormErrors(['person_id' => 'unique']);

        // Katalogwert wird verwendet
        $this->assertTrue(Katalogwert::query()->where('katalog', 36)->where('wert', 10400)->firstOrFail()->wirdVerwendet());
    }

    public function test_nur_lesen_sieht_verknuepfungen_ohne_bearbeiten(): void
    {
        $verband = Verband::query()->where('kuerzel', 'MJV')->firstOrFail();
        $verknuepfung = PersonVerband::query()->create(['person_id' => $this->max->id, 'verband_id' => $verband->id, 'funktion' => 5]);
        $this->anmelden('nur_lesen');

        Livewire::test(PersonVerbandRelationManager::class, ['ownerRecord' => $this->max, 'pageClass' => PersonAnsehen::class])
            ->assertCanSeeTableRecords([$verknuepfung])
            ->assertActionHidden(TestAction::make(CreateAction::class)->table())
            ->assertActionHidden(TestAction::make(EditAction::class)->table($verknuepfung));
        $this->get("/personen/{$this->max->id}")->assertOk();
    }
}

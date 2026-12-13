<?php

namespace Tests\Feature;

use App\Filament\Kontaktdaten\KontenRelationManager;
use App\Filament\Pages\Einstellungen;
use App\Filament\Resources\Gemeinden\Seiten\GemeindeBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonAnlegen;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Filament\Verknuepfungen\PersonGemeindeRelationManager;
use App\Filament\Verknuepfungen\PersonVerbandRelationManager;
use App\Models\Benutzer;
use App\Models\Einstellung;
use App\Models\Gemeinde;
use App\Models\Person;
use App\Models\PersonVerband;
use App\Models\Rolle;
use App\Models\Verband;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class ReiterTest extends TestCase
{
    use RefreshDatabase;

    private function anmelden(string $rolle = 'mitarbeiter'): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    public function test_standard_und_reiter_mit_inhalt(): void
    {
        $this->anmelden('nur_lesen');
        $person = Person::query()->create(['nachname' => 'Muster']);
        $gemeinde = Gemeinde::query()->create(['name' => 'Gemeinde am Markt']);

        $this->assertSame(['adressen', 'rufnummern', 'emailadressen', 'gemeinden', 'beziehungen'], $person->ausgewaehlteReiter());
        $this->assertTrue(PersonGemeindeRelationManager::canViewForRecord($person, PersonBearbeiten::class));
        $this->assertFalse(PersonVerbandRelationManager::canViewForRecord($person, PersonBearbeiten::class));
        $this->assertFalse(KontenRelationManager::canViewForRecord($person, PersonBearbeiten::class));
        $this->assertTrue(PersonGemeindeRelationManager::canViewForRecord($gemeinde, GemeindeBearbeiten::class));

        // Abgewählt, aber mit Inhalt: bleibt sichtbar
        $verband = Verband::query()->create(['name' => 'Musterjugendverband e. V.']);
        PersonVerband::query()->create(['person_id' => $person->id, 'verband_id' => $verband->id]);
        $this->assertTrue(PersonVerbandRelationManager::canViewForRecord($person, PersonBearbeiten::class));

        // Geänderter Standard gilt sofort für Personen ohne eigene Auswahl, nicht für die anderen
        $eigene = Person::query()->create(['nachname' => 'Eigen', 'reiter' => ['konten']]);
        Einstellung::setzen(Einstellung::STANDARDREITER, ['adressen', 'konten']);
        $this->assertSame(['adressen', 'konten'], $person->ausgewaehlteReiter());
        $this->assertSame(['konten'], $eigene->ausgewaehlteReiter());
        $this->assertFalse(PersonGemeindeRelationManager::canViewForRecord($eigene, PersonBearbeiten::class));
    }

    public function test_eigene_auswahl_speichern_und_zuruecksetzen(): void
    {
        $this->anmelden();

        Livewire::test(PersonAnlegen::class)
            ->assertSchemaStateSet(['reiter_standard' => true])
            ->fillForm(['nachname' => 'Neu', 'geschlecht' => 30])->call('create')->assertHasNoFormErrors();
        $person = Person::query()->where('nachname', 'Neu')->firstOrFail();
        $this->assertNull($person->reiter);

        Livewire::test(PersonBearbeiten::class, ['record' => $person->id])
            ->assertSchemaStateSet(['reiter' => Person::standardreiter()])
            ->fillForm(['reiter_standard' => false, 'reiter' => ['konten', 'adressen']])
            ->call('save')->assertHasNoFormErrors();
        $this->assertSame(['adressen', 'konten'], $person->fresh()->reiter);

        Livewire::test(PersonBearbeiten::class, ['record' => $person->id])
            ->assertSchemaStateSet(['reiter_standard' => false])
            ->fillForm(['reiter_standard' => true])
            ->call('save')->assertHasNoFormErrors();
        $this->assertNull($person->fresh()->reiter);
    }

    public function test_einstellungen_nicht_fuer_mitarbeiter(): void
    {
        $this->anmelden('mitarbeiter');
        $this->get('/einstellungen')->assertForbidden();
    }

    public function test_einstellungen_aendert_die_verwaltung(): void
    {
        $this->anmelden('verwaltung');
        $this->get('/einstellungen')->assertOk()->assertSee('Reiter bei Personen');
        Livewire::test(Einstellungen::class)
            ->assertSchemaStateSet(['standardreiter' => ['adressen', 'rufnummern', 'emailadressen', 'gemeinden', 'beziehungen']], 'form')
            ->fillForm(['standardreiter' => ['verbaende', 'adressen']])
            ->call('speichern')->assertHasNoFormErrors();

        $this->assertSame(['adressen', 'verbaende'], Person::standardreiter());
    }
}

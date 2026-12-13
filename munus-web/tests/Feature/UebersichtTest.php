<?php

namespace Tests\Feature;

use App\Filament\Resources\Personen\Seiten\PersonenListe;
use App\Filament\Widgets\Geburtstage;
use App\Filament\Widgets\Kennzahlen;
use App\Models\Benutzer;
use App\Models\Gemeinde;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\Rolle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Livewire\Livewire;
use Tests\TestCase;

class UebersichtTest extends TestCase
{
    use RefreshDatabase;

    private function anmelden(): void
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'nur_lesen')->firstOrFail());
        $this->actingAs($benutzer);
    }

    private function person(string $vorname, ?string $geburtsdatum, bool $kalender = true, bool $anonymisiert = false): Person
    {
        $person = Person::query()->create(['vorname' => $vorname, 'nachname' => 'Muster', 'geburtsdatum' => $geburtsdatum, 'geburtstag_im_kalender' => $kalender]);
        $person->forceFill(['anonymisiert' => $anonymisiert])->save();

        return $person;
    }

    public function test_geburtstage_ueber_den_jahreswechsel(): void
    {
        Carbon::setTestNow('2026-12-28');
        $this->person('Silvester', '1990-12-31');
        $this->person('Neujahr', '2000-01-01');
        $this->person('Heute', '1980-12-28');
        $this->person('Zu spät', '1980-01-11');
        $this->person('Ohne Kalender', '1980-12-29', kalender: false);
        $this->person('Anonym', '1980-12-29', anonymisiert: true);

        $this->assertSame(['Heute', 'Silvester', 'Neujahr'], Geburtstage::abfrage()->pluck('vorname')->all());
        $neujahr = Person::query()->where('vorname', 'Neujahr')->firstOrFail();
        $this->assertSame('2027-01-01', Geburtstage::naechsterGeburtstag($neujahr)->toDateString());
    }

    public function test_am_29_februar_geborene_feiern_sonst_am_28(): void
    {
        Carbon::setTestNow('2027-02-20');
        $person = $this->person('Schalttag', '2004-02-29');

        $this->assertSame(['Schalttag'], Geburtstage::abfrage()->pluck('vorname')->all());
        $this->assertSame('2027-02-28', Geburtstage::naechsterGeburtstag($person)->toDateString());
    }

    public function test_uebersicht_zeigt_kennzahlen_und_geburtstage(): void
    {
        Carbon::setTestNow('2026-12-08');
        $this->person('Max', '1978-12-10');
        $this->person('Weg', '1978-12-10', anonymisiert: true);
        $this->anmelden();

        $this->get('/')->assertOk()->assertSeeLivewire(Kennzahlen::class)->assertSeeLivewire(Geburtstage::class);
        $kennzahlen = Livewire::test(Kennzahlen::class)->assertSee('Personen')->instance();
        $this->assertSame(1, invade($kennzahlen)->getStats()[0]->getValue());
        Livewire::test(Geburtstage::class)->assertSee('Muster, Max')->assertSee('48 Jahre')->assertDontSee('Weg');
    }

    public function test_personen_nach_gemeinde_filtern(): void
    {
        $gemeinde = Gemeinde::query()->create(['name' => 'Gemeinde am Markt', 'ort' => 'Musterstadt']);
        $drin = $this->person('Drin', null);
        $frueher = $this->person('Früher', null);
        $draussen = $this->person('Draußen', null);
        PersonGemeinde::query()->create(['person_id' => $drin->id, 'gemeinde_id' => $gemeinde->id, 'mitglied' => true]);
        PersonGemeinde::query()->create(['person_id' => $frueher->id, 'gemeinde_id' => $gemeinde->id, 'inaktuell' => true]);
        $this->anmelden();

        Livewire::test(PersonenListe::class)
            ->filterTable('gemeinde', $gemeinde->id)
            ->assertCanSeeTableRecords([$drin])
            ->assertCanNotSeeTableRecords([$frueher, $draussen]);
    }
}

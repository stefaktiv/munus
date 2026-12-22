<?php

namespace Tests\Feature;

use App\Filament\Resources\Personen\Seiten\PersonenListe;
use App\Filament\Widgets\Demnaechst;
use App\Filament\Widgets\Kennzahlen;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Gemeinde;
use App\Models\Kalendereintrag;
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

    /** @return list<string> */
    private function titel(): array
    {
        return array_column(Demnaechst::termine(), 'titel');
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

        $this->assertSame(['Geburtstag Heute Muster (46)', 'Geburtstag Silvester Muster (36)', 'Geburtstag Neujahr Muster (27)'], $this->titel());
    }

    public function test_am_29_februar_geborene_feiern_sonst_am_28(): void
    {
        Carbon::setTestNow('2027-02-20');
        $this->person('Schalttag', '2004-02-29');

        $termine = Demnaechst::termine();
        $this->assertSame('2027-02-28', $termine[0]['beginn']->toDateString());
    }

    public function test_demnaechst_mit_terminen_und_freizeiten(): void
    {
        Carbon::setTestNow('2026-12-08');
        Kalendereintrag::query()->create(['titel' => 'Vorstandssitzung', 'beginn_datum' => '2026-12-09', 'ende_datum' => '2026-12-09', 'beginn_zeit' => '19:00']);
        Kalendereintrag::query()->create(['titel' => 'Zu spät', 'beginn_datum' => '2027-01-20', 'ende_datum' => '2027-01-20']);
        Freizeit::query()->create(['titel' => 'Winterfreizeit', 'beginn' => '2026-12-12', 'ende' => '2026-12-15']);
        $this->person('Max', '1978-12-10');

        $this->assertSame(['Vorstandssitzung', 'Geburtstag Max Muster (48)', 'Winterfreizeit'], $this->titel());
        $this->assertSame('morgen', Demnaechst::datum(Demnaechst::termine()[0]));
        $this->assertSame('Sa, 12.12. – 15.12.', Demnaechst::datum(Demnaechst::termine()[2]));
    }

    public function test_uebersicht_zeigt_offene_vorgaenge_kennzahlen_und_termine(): void
    {
        Carbon::setTestNow('2026-12-08');
        $this->person('Max', '1978-12-10');
        $this->person('Weg', '1978-12-10', anonymisiert: true);
        $this->anmelden();

        $this->get('/')->assertOk()->assertSeeLivewire(Kennzahlen::class)->assertSeeLivewire(Demnaechst::class)
            ->assertSee('Schnellzugriff')->assertDontSee('Willkommen');
        $kennzahlen = Livewire::test(Kennzahlen::class)->assertSee('Personen')->instance();
        $this->assertSame(1, invade($kennzahlen)->getStats()[0]->getValue());
        Livewire::test(Demnaechst::class)->assertSee('Geburtstag Max Muster (48)')->assertSee('Do, 10.12.')->assertDontSee('Weg');
    }

    public function test_personensuche_zeigt_erst_nach_eingabe_treffer(): void
    {
        $max = $this->person('Max', '1978-12-10');
        $erika = $this->person('Erika', '1980-09-23');
        $erika->update(['nachname' => 'Beispiel', 'geburtsname' => 'Muster']);
        $paul = $this->person('Paul', '2011-02-01');
        $paul->update(['nachname' => 'Anders']);
        $this->anmelden();

        Livewire::test(PersonenListe::class)
            ->assertCanNotSeeTableRecords([$max, $erika, $paul])->assertSee('Bitte Suchkriterien eingeben')
            ->set('suchfelder', ['nachname' => 'mus'])->call('personenSuchen')->assertCanSeeTableRecords([$max, $erika])->assertCanNotSeeTableRecords([$paul])
            ->set('suchfelder', ['geburtsdatum' => '1978'])->call('personenSuchen')->assertCanSeeTableRecords([$max])->assertCanNotSeeTableRecords([$erika, $paul])
            ->set('suchfelder', ['geburtsdatum' => '23.09.'])->call('personenSuchen')->assertCanSeeTableRecords([$erika])->assertCanNotSeeTableRecords([$max])
            ->set('suchfelder', ['geburtsdatum' => '01.02.2011'])->call('personenSuchen')->assertCanSeeTableRecords([$paul])->assertCanNotSeeTableRecords([$max])
            ->assertDontSeeHtml('suchfelder.id')
            ->set('suchfelder', ['geburtsdatum' => 'kein Datum'])->call('personenSuchen')->assertCanNotSeeTableRecords([$max, $erika, $paul])->assertSee('Keine Person gefunden');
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

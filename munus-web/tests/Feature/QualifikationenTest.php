<?php

namespace Tests\Feature;

use App\Filament\Pages\Einstellungen;
use App\Filament\Resources\Qualifikationen\Seiten\QualifikationenVerwalten;
use App\Filament\Resources\Qualifikationen\Widgets\FehlendeKinderschutzschulungen;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Qualifikation;
use App\Models\Rolle;
use App\Qualifikationen\Kinderschutz;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Livewire\Livewire;
use Tests\TestCase;

class QualifikationenTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-19 10:00:00');
        $this->seed(MusterStammdatenSeeder::class);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function mitarbeiter(Freizeit $freizeit, string $vorname, bool $leitung = false): Anmeldung
    {
        $person = Person::query()->create(['vorname' => $vorname, 'nachname' => 'Muster']);

        return Anmeldung::query()->create(['freizeit_id' => $freizeit->id, 'person_id' => $person->id,
            'status' => Anmeldung::STATUS_MITARBEITER, 'aufgaben' => $leitung ? [Anmeldung::AUFGABE_FREIZEITLEITER] : null]);
    }

    public function test_pruefung_der_kinderschutzschulungen(): void
    {
        $sommer = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'beginn' => '2027-08-01', 'ende' => '2027-08-14']);
        $vorbei = Freizeit::query()->create(['titel' => 'Herbstfreizeit', 'beginn' => '2026-10-01', 'ende' => '2026-10-07']);
        $leiter = $this->mitarbeiter($sommer, 'Leiter', true);
        $leiterOk = $this->mitarbeiter($sommer, 'Leiterin', true);
        $helfer = $this->mitarbeiter($sommer, 'Helfer');
        $abgelaufen = $this->mitarbeiter($sommer, 'Abgelaufen');
        $alt = $this->mitarbeiter($vorbei, 'Vorbei');
        Qualifikation::query()->create(['person_id' => $leiter->person_id, 'art' => 1000]);          // genügt nur für Mitarbeiter
        Qualifikation::query()->create(['person_id' => $leiterOk->person_id, 'art' => 1001]);
        Qualifikation::query()->create(['person_id' => $helfer->person_id, 'art' => 1000, 'gueltig_bis' => '2027-08-01']);
        Qualifikation::query()->create(['person_id' => $abgelaufen->person_id, 'art' => 1001, 'gueltig_bis' => '2027-07-31']);

        $this->assertEqualsCanonicalizing([$leiter->id, $abgelaufen->id], Kinderschutz::fehlende()->pluck('id')->all());
        $this->assertSame('Grundlagenschulung Prävention', Kinderschutz::text($leiter));

        Livewire::test(FehlendeKinderschutzschulungen::class)
            ->assertCanSeeTableRecords([$leiter, $abgelaufen])->assertCanNotSeeTableRecords([$leiterOk, $helfer, $alt]);

        // Einstellung: Leitung braucht nichts mehr, Mitarbeiter nur noch die Grundlagenschulung
        Livewire::test(Einstellungen::class)
            ->assertSet('data.kinderschutz_mitarbeiter', [1000, 1001])
            ->set('data.kinderschutz_leitung', [])->set('data.kinderschutz_mitarbeiter', ['1001'])->call('speichern');
        $this->assertSame([1001], Kinderschutz::arten(Kinderschutz::EINSTELLUNG_MITARBEITER));
        $this->assertEqualsCanonicalizing([$helfer->id, $abgelaufen->id], Kinderschutz::fehlende()->pluck('id')->all());
    }

    public function test_seite_der_qualifikationen_mit_reitern(): void
    {
        $person = Person::query()->create(['vorname' => 'Max', 'nachname' => 'Muster']);
        $gueltig = Qualifikation::query()->create(['person_id' => $person->id, 'art' => 1001]);
        $bald = Qualifikation::query()->create(['person_id' => $person->id, 'art' => 1000, 'gueltig_bis' => '2027-02-01']);
        $abgelaufen = Qualifikation::query()->create(['person_id' => $person->id, 'art' => 1000, 'gueltig_bis' => '2026-01-01']);

        $this->get('/qualifikationen')->assertOk()->assertSee('Fehlende Kinderschutzschulungen');
        Livewire::test(QualifikationenVerwalten::class)
            ->assertCanSeeTableRecords([$gueltig, $bald])->assertCanNotSeeTableRecords([$abgelaufen])
            ->set('activeTab', 'laeuft_ab')->assertCanSeeTableRecords([$bald])->assertCanNotSeeTableRecords([$gueltig, $abgelaufen])
            ->set('activeTab', 'abgelaufen')->assertCanSeeTableRecords([$abgelaufen])->assertCanNotSeeTableRecords([$gueltig])
            ->set('activeTab', 'alle')->assertCanSeeTableRecords([$gueltig, $bald, $abgelaufen]);
    }
}

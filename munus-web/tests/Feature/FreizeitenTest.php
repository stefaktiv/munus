<?php

namespace Tests\Feature;

use App\Filament\Resources\Freizeiten\Seiten\FreizeitAnlegen;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitenListe;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Protokolleintrag;
use App\Models\Rolle;
use App\Models\Verband;
use Database\Seeders\MusterFreizeitenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class FreizeitenTest extends TestCase
{
    use RefreshDatabase;

    private function anmelden(string $rolle = 'mitarbeiter'): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    public function test_freizeit_anlegen_mit_weiteren_veranstaltern(): void
    {
        $this->seed(MusterStammdatenSeeder::class);
        $benutzer = $this->anmelden();
        $mjv = Verband::query()->where('kuerzel', 'MJV')->firstOrFail();
        $bv = Verband::query()->where('kuerzel', 'BV')->firstOrFail();

        Livewire::test(FreizeitAnlegen::class)
            ->assertSchemaStateSet(['status' => 1, 'bestaetigungsart' => 203, 'geschlecht_egal' => true])
            ->fillForm([
                'titel' => 'Sommerfreizeit', 'art' => 1000, 'verband_id' => $mjv->id, 'weitereVeranstalter' => [$bv->id],
                'beginn' => '2027-07-27 10:00', 'ende' => '2027-08-08 16:00', 'ort' => 'Seehausen',
                'alter_min' => 12, 'alter_max' => 15, 'teilnehmer_max' => 40, 'preis' => '580.00',
            ])
            ->call('create')->assertHasNoFormErrors();

        $freizeit = Freizeit::query()->where('titel', 'Sommerfreizeit')->firstOrFail();
        $this->assertSame($benutzer->id, $freizeit->angelegt_von);
        $this->assertSame('580.00', $freizeit->preis);
        $this->assertSame([$bv->id], $freizeit->weitereVeranstalter->pluck('id')->all());
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'freizeit_verband')->where('aktion', Protokolleintrag::ZUGEORDNET)->exists());
        $this->assertSame('27.07.–08.08.2027', $freizeit->zeitraum());
        $this->assertSame('12–15 Jahre', $freizeit->alter());
    }

    public function test_pruefungen_im_formular(): void
    {
        $this->anmelden();

        Livewire::test(FreizeitAnlegen::class)
            ->fillForm(['titel' => 'Falsch', 'beginn' => '2027-07-27 10:00', 'ende' => '2027-07-20 10:00', 'alter_min' => 15, 'alter_max' => 12, 'status' => 99])
            ->call('create')
            ->assertHasFormErrors(['ende', 'alter_max', 'status'])
            ->assertSee('„Ende“ darf nicht vor „Beginn“ liegen.', false)
            ->assertSee('Muss mindestens so groß sein wie „Alter von“.', false);
    }

    public function test_anzeigen_von_zeitraum_und_alter(): void
    {
        $freizeit = new Freizeit(['titel' => 'Tag', 'beginn' => '2027-05-03 09:00', 'ende' => '2027-05-03 17:00', 'alter_min' => 16, 'alter_max' => 99]);
        $this->assertSame('03.05.2027', $freizeit->zeitraum());
        $this->assertSame('ab 16 Jahren', $freizeit->alter());

        $silvester = new Freizeit(['titel' => 'Silvester', 'beginn' => '2026-12-29', 'ende' => '2027-01-02']);
        $this->assertSame('29.12.2026–02.01.2027', $silvester->zeitraum());

        $person = new Person(['nachname' => 'Muster', 'geburtsdatum' => '2015-07-28']);
        $sommer = new Freizeit(['titel' => 'Sommer', 'beginn' => '2027-07-27 10:00']);
        $this->assertSame(11, $sommer->alterBeiBeginn($person));
    }

    public function test_liste_nach_jahr_filtern_und_nur_lesen(): void
    {
        $this->seed([MusterStammdatenSeeder::class, MusterFreizeitenSeeder::class]);
        $this->anmelden('nur_lesen');
        $jahr = now()->year;
        $ski = Freizeit::query()->where('titel', 'Skifreizeit')->firstOrFail();
        $sommer = Freizeit::query()->where('titel', 'Sommerfreizeit')->firstOrFail();

        Livewire::test(FreizeitenListe::class)
            ->assertCanSeeTableRecords([$ski, $sommer])
            ->filterTable('jahr', $jahr)
            ->assertCanSeeTableRecords([$ski])
            ->assertCanNotSeeTableRecords([$sommer]);

        $this->get("/freizeiten/{$sommer->id}")->assertOk()->assertSee('Sommerfreizeit');
        $this->get("/freizeiten/{$sommer->id}/bearbeiten")->assertForbidden();
        $this->assertTrue(Katalogwert::query()->where('katalog', 25)->where('wert', 5)->firstOrFail()->wirdVerwendet());
    }

    public function test_freizeit_loeschen_und_wiederherstellen(): void
    {
        $this->anmelden('verwaltung');
        $freizeit = Freizeit::query()->create(['titel' => 'Weg damit']);

        Livewire::test(FreizeitBearbeiten::class, ['record' => $freizeit->id])->callAction('delete');
        $this->assertSoftDeleted($freizeit);
        $this->get("/freizeiten/{$freizeit->id}/bearbeiten")->assertOk();
    }
}

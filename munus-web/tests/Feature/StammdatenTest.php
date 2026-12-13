<?php

namespace Tests\Feature;

use App\Filament\Resources\Gemeinden\Seiten\GemeindeAnlegen;
use App\Filament\Resources\Gemeinden\Seiten\GemeindeBearbeiten;
use App\Filament\Resources\Gemeinden\Seiten\GemeindenListe;
use App\Filament\Resources\Jugendringe\Seiten\JugendringeListe;
use App\Filament\Stammdaten\Bausteine;
use App\Models\Benutzer;
use App\Models\Gemeinde;
use App\Models\Jugendring;
use App\Models\Katalogwert;
use App\Models\Protokolleintrag;
use App\Models\Rolle;
use App\Models\Verband;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\DeleteAction;
use Filament\Actions\RestoreAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class StammdatenTest extends TestCase
{
    use RefreshDatabase;

    private function anmelden(string $rolle = 'verwaltung'): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    public function test_listen_sind_fuer_alle_lesbar(): void
    {
        $this->seed(MusterStammdatenSeeder::class);
        $this->anmelden('nur_lesen');

        $this->get('/gemeinden')->assertOk()->assertSee('Gemeinde am Markt')->assertSee('Bezirk Nord');
        $this->get('/verbaende')->assertOk()->assertSee('Musterjugendverband')->assertSee('Jugendverband');
        $this->get('/jugendringe')->assertOk()->assertSee('Kreisjugendring');
        $this->get('/organisationen')->assertOk()->assertSee('Musterdruckerei');
        $this->get('/gemeinden/anlegen')->assertForbidden();
    }

    public function test_nicht_aktuelle_gemeinden_sind_vorgefiltert(): void
    {
        $this->seed(MusterStammdatenSeeder::class);
        $this->anmelden();

        Livewire::test(GemeindenListe::class)
            ->assertCanSeeTableRecords(Gemeinde::query()->where('aktuell', true)->get())
            ->assertCanNotSeeTableRecords(Gemeinde::query()->where('aktuell', false)->get())
            ->filterTable('aktuell', null)
            ->assertCanSeeTableRecords(Gemeinde::query()->get());
    }

    public function test_gemeinde_anlegen_mit_katalogwerten_und_protokoll(): void
    {
        $benutzer = $this->anmelden('mitarbeiter');
        $verband = Verband::query()->create(['name' => 'Musterverband', 'art' => 20]);

        Livewire::test(GemeindeAnlegen::class)
            ->fillForm(['name' => 'Neue Gemeinde', 'ort' => 'Musterstadt', 'bezirk' => 1, 'konfession' => 3,
                'erwachsenenverband_id' => $verband->id])
            ->call('create')
            ->assertHasNoFormErrors();

        $gemeinde = Gemeinde::query()->where('name', 'Neue Gemeinde')->firstOrFail();
        $this->assertSame('Bezirk Nord', Katalogwert::klartext(Gemeinde::KATALOG_BEZIRK, $gemeinde->bezirk));
        $this->assertSame($benutzer->id, $gemeinde->angelegt_von);
        $this->assertSame('Musterverband', $gemeinde->erwachsenenverband->name);
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'gemeinden')
            ->where('datensatz_id', $gemeinde->id)->where('aktion', Protokolleintrag::ANGELEGT)->exists());
    }

    public function test_inaktueller_katalogwert_ist_nicht_waehlbar_bleibt_aber_erhalten(): void
    {
        $this->anmelden();
        Katalogwert::query()->where('katalog', 9)->where('wert', 2)->update(['inaktuell' => true]);

        Livewire::test(GemeindeAnlegen::class)
            ->fillForm(['name' => 'Gemeinde', 'bezirk' => 2])
            ->call('create')
            ->assertHasFormErrors(['bezirk']);

        $gemeinde = Gemeinde::query()->create(['name' => 'Alte Gemeinde', 'bezirk' => 2]);
        Livewire::test(GemeindeBearbeiten::class, ['record' => $gemeinde->id])
            ->fillForm(['ort' => 'Altdorf'])
            ->call('save')
            ->assertHasNoFormErrors();
        $this->assertSame(2, $gemeinde->fresh()->bezirk);
    }

    public function test_loeschen_nur_mit_recht_und_wiederherstellbar(): void
    {
        $gemeinde = Gemeinde::query()->create(['name' => 'Gemeinde', 'ort' => 'Musterstadt']);

        $this->anmelden('mitarbeiter');
        Livewire::test(GemeindeBearbeiten::class, ['record' => $gemeinde->id])->assertActionHidden(DeleteAction::class);

        $this->flushSession();
        $this->anmelden();
        Livewire::test(GemeindeBearbeiten::class, ['record' => $gemeinde->id])->callAction(DeleteAction::class);
        $this->assertSoftDeleted($gemeinde);

        Livewire::test(GemeindeBearbeiten::class, ['record' => $gemeinde->id])->callAction(RestoreAction::class);
        $this->assertNotSoftDeleted($gemeinde);
    }

    public function test_jugendring_heisst_nach_ebene_und_ort(): void
    {
        $jugendring = Jugendring::query()->create(['ebene' => 101, 'ort' => 'Musterkreis']);
        $this->assertSame('Kreisjugendring Musterkreis', $jugendring->bezeichnung());

        $this->anmelden();
        Livewire::test(JugendringeListe::class)->assertCanSeeTableRecords([$jugendring]);
    }

    public function test_verwendeter_katalogwert_ist_nicht_loeschbar(): void
    {
        Verband::query()->create(['name' => 'Musterverband', 'art' => 20]);

        $this->assertTrue(Katalogwert::query()->where('katalog', 42)->where('wert', 20)->first()->wirdVerwendet());
        $this->assertFalse(Katalogwert::query()->where('katalog', 42)->where('wert', 10)->first()->wirdVerwendet());
    }

    public function test_homepage_wird_nur_als_webadresse_verlinkt(): void
    {
        $this->assertSame('https://www.example.org', Bausteine::webadresse('www.example.org'));
        $this->assertSame('http://example.org/a', Bausteine::webadresse('http://example.org/a'));
        $this->assertNull(Bausteine::webadresse('javascript:alert(1)'));
        $this->assertNull(Bausteine::webadresse('  '));

        $this->seed(MusterStammdatenSeeder::class);
        $this->anmelden('nur_lesen');
        $this->get('/gemeinden')->assertOk()->assertSee('https://gemeinde1.example.org')->assertSee('target="_blank"', false);
    }
}

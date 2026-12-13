<?php

namespace Tests\Feature;

use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Fuehrungszeugnisse\FuehrungszeugnisResource;
use App\Filament\Resources\Fuehrungszeugnisse\Seiten\FuehrungszeugnisseVerwalten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Filament\Widgets\OffeneFuehrungszeugnisEntscheidungen;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Fuehrungszeugnis;
use App\Models\Person;
use App\Models\Qualifikation;
use App\Models\Rolle;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\CreateAction;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;
use Tests\TestCase;

class FuehrungszeugnisseTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        $this->freizeit = Freizeit::query()->create([
            'titel' => 'Testfreizeit', 'beginn' => today()->addMonths(2)->setTime(10, 0), 'ende' => today()->addMonths(2)->addDays(7)->setTime(16, 0),
            'preis' => 100, 'fuehrungszeugnis_erforderlich' => true,
        ]);
        $this->anmelden('verwaltung');
    }

    private function anmelden(string $rolle): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    private function person(string $vorname): Person
    {
        return Person::query()->where('vorname', $vorname)->firstOrFail();
    }

    private function zeugnis(string $vorname, array $daten = []): Fuehrungszeugnis
    {
        return Fuehrungszeugnis::query()->create(['person_id' => $this->person($vorname)->id, 'ausgestellt_am' => today()->subYear(),
            'eingesehen_am' => today()->subYear(), 'eingesehen_durch' => 'Admin Munus', 'verurteilung' => false, ...$daten]);
    }

    private function mitarbeiter(string $vorname): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person($vorname)->id, 'status' => Anmeldung::STATUS_MITARBEITER]);
    }

    private function parameter(): array
    {
        return ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class];
    }

    public function test_nur_berechtigte_sehen_fuehrungszeugnisse(): void
    {
        $this->zeugnis('Max');
        $this->get(FuehrungszeugnisResource::getUrl())->assertOk()->assertSee('Führungszeugnisse')->assertSee('Mustermann, Max');
    }

    public function test_fuehrungszeugnis_erfassen(): void
    {
        Livewire::test(FuehrungszeugnisseVerwalten::class)
            ->callAction(CreateAction::class, ['person_id' => $this->person('Max')->id, 'ausgestellt_am' => today()->subMonth()->toDateString(), 'verurteilung' => false])
            ->assertHasNoFormErrors();
        $zeugnis = Fuehrungszeugnis::query()->firstOrFail();
        $this->assertSame(auth()->user()->name(), $zeugnis->eingesehen_durch);
        $this->assertSame(today()->toDateString(), $zeugnis->eingesehen_am->toDateString());

        Livewire::test(FuehrungszeugnisseVerwalten::class)
            ->callAction(CreateAction::class, ['person_id' => $this->person('Max')->id, 'ausgestellt_am' => today()->addDay()->toDateString()])
            ->assertHasFormErrors(['ausgestellt_am']);
    }

    public function test_mitarbeiter_sehen_keine_fuehrungszeugnisse(): void
    {
        $this->anmelden('mitarbeiter');
        $this->get(FuehrungszeugnisResource::getUrl())->assertForbidden();
        $this->get('/')->assertOk()->assertDontSee('Führungszeugnis');
    }

    public function test_angaben_verschluesselt_und_im_protokoll_maskiert(): void
    {
        $zeugnis = $this->zeugnis('Max', ['verurteilung' => true, 'hinweistext' => 'Geheimer Vermerk']);

        $roh = DB::table('fuehrungszeugnisse')->where('id', $zeugnis->id)->first();
        foreach (['verurteilung', 'eingesehen_durch', 'hinweistext'] as $feld) {
            $this->assertStringNotContainsString('Geheim', (string) $roh->{$feld});
            $this->assertStringStartsWith('eyJ', (string) $roh->{$feld});
        }
        $this->assertTrue($zeugnis->fresh()->verurteilung);
        $this->assertSame('Geheimer Vermerk', $zeugnis->fresh()->hinweistext);

        $protokoll = DB::table('protokoll')->where('tabelle', 'fuehrungszeugnisse')->value('aenderungen');
        $this->assertStringNotContainsString('Geheim', $protokoll);
        $this->assertSame('***', json_decode($protokoll, true)['verurteilung']['neu']);
    }

    public function test_stand_und_gueltigkeit(): void
    {
        $this->assertSame('gueltig', $this->zeugnis('Max')->stand());
        $this->assertSame('laeuft_ab', $this->zeugnis('Anna', ['ausgestellt_am' => today()->subYears(4)->subDay()])->stand());
        $alt = $this->zeugnis('Lena', ['ausgestellt_am' => today()->subYears(5)]);
        $this->assertSame('abgelaufen', $alt->stand());
        $this->assertSame(today()->toDateString(), $alt->gueltigBis()->toDateString());
        $this->assertSame('gesperrt', $this->zeugnis('Max', ['verurteilung' => true])->stand());
        $this->assertEquals([Fuehrungszeugnis::query()->latest('id')->value('id')], Fuehrungszeugnis::mitVerurteilung());
    }

    public function test_stand_bei_der_anmeldung_zum_beginn_der_freizeit(): void
    {
        $max = $this->mitarbeiter('Max');
        $this->assertSame('fehlt', $max->fuehrungszeugnisStand());

        // Heute noch gültig, beim Beginn der Freizeit aber abgelaufen
        $this->zeugnis('Max', ['ausgestellt_am' => today()->subYears(5)->addMonth()]);
        $this->assertSame('abgelaufen', $max->fresh()->fuehrungszeugnisStand());

        $max->update(['fuehrungszeugnis_befreit' => true]);
        $this->assertSame('befreit', $max->fresh()->fuehrungszeugnisStand());

        // Teilnehmer und Freizeiten ohne Pflicht brauchen keins
        $lena = Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Lena')->id]);
        $this->assertNull($lena->fuehrungszeugnisStand());
        $this->freizeit->update(['fuehrungszeugnis_erforderlich' => null]);
        $this->assertNull($max->fresh()->fuehrungszeugnisStand());
    }

    public function test_befreien_nur_mit_recht(): void
    {
        $max = $this->mitarbeiter('Max');
        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())->set('activeTab', 'mitarbeiter')
            ->assertActionVisible(TestAction::make('befreien')->table($max))
            ->callAction(TestAction::make('befreien')->table($max))
            ->assertNotified('Befreit');
        $this->assertTrue($max->fresh()->fuehrungszeugnis_befreit);

        $this->anmelden('mitarbeiter');
        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())->set('activeTab', 'mitarbeiter')
            ->assertActionHidden(TestAction::make('befreiungAufheben')->table($max));
    }

    public function test_loeschfrist_und_befehl(): void
    {
        $alt = $this->zeugnis('Max', ['eingesehen_am' => today()->subMonths(4), 'taetig_bis' => today()->subMonths(3)->subDay()]);
        $aktiv = $this->zeugnis('Anna', ['taetig_bis' => today()->subMonth()]);
        $this->mitarbeiter('Lena');
        $freizeitMitarbeiter = $this->zeugnis('Lena', ['eingesehen_am' => today()->subYear()]);

        $this->assertSame(today()->subDay()->toDateString(), $alt->loeschenAb()->toDateString());
        $this->assertSame($this->freizeit->ende->copy()->startOfDay()->addMonths(3)->toDateString(), $freizeitMitarbeiter->loeschenAb()->toDateString());
        $this->assertEquals([$alt->id], Fuehrungszeugnis::faellige()->pluck('id')->all());

        $this->artisan('munus:loeschfristen', ['--nur-pruefen' => true])->expectsOutputToContain('Fällig zur Löschung: 1')->assertSuccessful();
        $this->assertSame(3, Fuehrungszeugnis::query()->count());

        $this->artisan('munus:loeschfristen')->expectsOutputToContain('Gelöscht: 1')->assertSuccessful();
        $this->assertNull(Fuehrungszeugnis::query()->find($alt->id));
        $this->assertNotNull(Fuehrungszeugnis::query()->find($aktiv->id));
        $this->assertSame(0, DB::table('fuehrungszeugnisse')->where('id', $alt->id)->count());
    }

    public function test_entscheidung_ueber_das_fuehrungszeugnis(): void
    {
        $offen = Freizeit::query()->create(['titel' => 'Offen', 'beginn' => today()->addMonth(), 'ende' => today()->addMonth()->addDays(3), 'preis' => 0]);
        $this->assertNull($offen->fresh()->fuehrungszeugnis_erforderlich);
        $this->assertTrue(OffeneFuehrungszeugnisEntscheidungen::canView());
        Livewire::test(OffeneFuehrungszeugnisEntscheidungen::class)->assertCanSeeTableRecords([$offen])->assertCanNotSeeTableRecords([$this->freizeit]);
        Livewire::test(FreizeitBearbeiten::class, ['record' => $offen->id])->assertFormFieldEnabled('fuehrungszeugnis_erforderlich');

        $this->anmelden('mitarbeiter');
        $this->assertFalse(OffeneFuehrungszeugnisEntscheidungen::canView());
        Livewire::test(FreizeitBearbeiten::class, ['record' => $offen->id])->assertFormFieldDisabled('fuehrungszeugnis_erforderlich');
    }

    public function test_qualifikation_fuer_mehrere_teilnehmer_eintragen(): void
    {
        $max = $this->mitarbeiter('Max');
        $anna = $this->mitarbeiter('Anna');

        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())->set('activeTab', 'mitarbeiter')
            ->selectTableRecords([$max->id, $anna->id])
            ->callAction(TestAction::make('qualifikation')->table()->bulk(), ['art' => 1100])
            ->assertHasNoFormErrors()
            ->assertNotified('Bei 2 Personen eingetragen');

        $this->assertSame(2, Qualifikation::query()->where('art', 1100)->where('freizeit_id', $this->freizeit->id)->count());
        $this->assertSame($this->freizeit->ende->toDateString(), Qualifikation::query()->first()->gueltig_von->toDateString());
        $this->assertSame('Juleica-Inhaber', Qualifikation::query()->first()->bezeichnung());
    }
}

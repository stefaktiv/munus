<?php

namespace Tests\Feature;

use App\Filament\Resources\Freizeiten\Beziehungen\GruppenRelationManager;
use App\Filament\Resources\Freizeiten\Beziehungen\OptionenRelationManager;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Freizeitoption;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Ressource;
use App\Models\Rolle;
use Database\Seeders\MusterAnmeldungenSeeder;
use Database\Seeders\MusterFreizeitenSeeder;
use Database\Seeders\MusterOptionenSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\CreateAction;
use Filament\Actions\Testing\TestAction;
use Filament\Forms\Components\Repeater;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class OptionenTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        $this->freizeit = Freizeit::query()->create([
            'titel' => 'Testfreizeit', 'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00', 'teilnehmer_max' => 20, 'preis' => 100,
        ]);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($benutzer);
    }

    private function person(string $vorname): Person
    {
        return Person::query()->where('vorname', $vorname)->firstOrFail();
    }

    private function anmeldung(string $vorname, array $daten = []): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person($vorname)->id, ...$daten]);
    }

    private function parameter(): array
    {
        return ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class];
    }

    public function test_option_mit_auswahlmoeglichkeiten_anlegen(): void
    {
        $undo = Repeater::fake();
        Livewire::test(OptionenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make(CreateAction::class)->table(), [
                'titel' => 'Zimmerwunsch', 'anzahl_pro_person' => 1,
                'ressourcen' => [
                    ['titel' => 'Einzelzimmer', 'max_gesamt' => 4, 'aufpreis' => 50, 'zielgruppe' => 7, 'aktuell' => true],
                    ['titel' => 'Doppelzimmer', 'max_gesamt' => null, 'aufpreis' => 0, 'zielgruppe' => 7, 'aktuell' => true],
                ],
            ])
            ->assertHasNoFormErrors();
        $undo();

        $option = Freizeitoption::query()->where('titel', 'Zimmerwunsch')->firstOrFail();
        $this->assertSame(['Einzelzimmer', 'Doppelzimmer'], $option->ressourcen()->reorder('sortierung')->pluck('titel')->all());
        $einzel = $option->ressourcen()->where('titel', 'Einzelzimmer')->firstOrFail();
        $this->assertSame($this->freizeit->id, $einzel->freizeit_id);
        $this->assertSame(Ressource::KATEGORIE_AUSWAHL, $einzel->kategorie);
        $this->assertSame('50.00', $einzel->aufpreis);
    }

    public function test_option_aus_vorlage_uebernehmen(): void
    {
        $andere = Freizeit::query()->create(['titel' => 'Andere', 'preis' => 0]);
        $vorlage = $andere->optionen()->create(['titel' => 'T-Shirt-Größe', 'vorlage' => true]);
        $vorlage->ressourcen()->create(['titel' => 'M']);
        $vorlage->ressourcen()->create(['titel' => 'L']);

        Livewire::test(OptionenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make('vorlage')->table(), ['vorlage' => $vorlage->id])
            ->assertNotified('Übernommen');

        $kopie = $this->freizeit->optionen()->firstOrFail();
        $this->assertFalse($kopie->vorlage);
        $this->assertSame(['L', 'M'], $kopie->ressourcen->pluck('titel')->all());
        $this->assertSame([$this->freizeit->id], $kopie->ressourcen->pluck('freizeit_id')->unique()->values()->all());
        $this->assertSame(2, $vorlage->ressourcen()->count());
    }

    public function test_gruppen_reiter_und_gruppe_anlegen(): void
    {
        $this->assertFalse(GruppenRelationManager::canViewForRecord($this->freizeit, FreizeitBearbeiten::class));
        $this->freizeit->update(['gruppen' => true]);
        $this->assertTrue(GruppenRelationManager::canViewForRecord($this->freizeit, FreizeitBearbeiten::class));

        Livewire::test(GruppenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make(CreateAction::class)->table(), [
                'titel' => 'Füchse', 'zielgruppe' => 1, 'max_gesamt' => 2, 'person_id' => $this->person('Anna')->id,
            ])
            ->assertHasNoFormErrors();

        $gruppe = $this->freizeit->gruppenliste()->firstOrFail();
        $this->assertSame(Ressource::KATEGORIE_GRUPPE, $gruppe->kategorie);
        $this->assertNull($gruppe->freizeitoption_id);
        $this->assertSame('Beispiel, Anna', $gruppe->person->name());
    }

    public function test_gruppe_und_optionen_zuordnen(): void
    {
        $gruppe = $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Füchse', 'max_gesamt' => 1]);
        $zusatz = $this->freizeit->optionen()->create(['titel' => 'Zusatzangebote', 'anzahl_pro_person' => 2]);
        $kanu = $zusatz->ressourcen()->create(['titel' => 'Kanutour', 'zielgruppe' => 1]);
        $klettern = $zusatz->ressourcen()->create(['titel' => 'Kletterpark', 'zielgruppe' => 1]);
        $lena = $this->anmeldung('Lena');

        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make('auswahl')->table($lena), ['gruppe' => $gruppe->id, 'option_'.$zusatz->id => [$kanu->id, $klettern->id]])
            ->assertHasNoFormErrors()
            ->assertNotified('Gespeichert');
        $this->assertEqualsCanonicalizing([$gruppe->id, $kanu->id, $klettern->id], $lena->ressourcen()->pluck('ressourcen.id')->all());
        $this->assertSame('1 / 1', $gruppe->belegungstext());

        // Abwählen entfernt die Zuordnung
        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make('auswahl')->table($lena), ['gruppe' => $gruppe->id, 'option_'.$zusatz->id => [$kanu->id]])
            ->assertHasNoFormErrors();
        $this->assertEqualsCanonicalizing([$gruppe->id, $kanu->id], $lena->ressourcen()->pluck('ressourcen.id')->all());

        // Gruppe ist voll
        $paul = $this->anmeldung('Paul');
        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make('auswahl')->table($paul), ['gruppe' => $gruppe->id])
            ->assertHasFormErrors(['gruppe']);
        $this->assertSame(0, $paul->zuordnungen()->count());

        // Stornierte Anmeldungen belegen keinen Platz mehr
        $lena->update(['stornierung' => true]);
        $this->assertTrue($gruppe->hatPlatzFuer(Person::GESCHLECHT_MAENNLICH));
    }

    public function test_zielgruppe_und_geschlecht(): void
    {
        $nurTeilnehmer = $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Teilnehmergruppe', 'zielgruppe' => 1]);
        $nurMaedchen = $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Zelt 1', 'nur_weiblich' => true]);
        $max = $this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);
        $lena = $this->anmeldung('Lena');

        $this->assertFalse($nurTeilnehmer->passtZu($max));
        $this->assertTrue($nurTeilnehmer->passtZu($lena));
        $this->assertFalse($nurMaedchen->passtZu($max));
        $this->assertTrue($nurMaedchen->passtZu($lena));
    }

    public function test_getrennte_plaetze_in_der_gruppe(): void
    {
        $gruppe = $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Gemischt',
            'geschlecht_egal' => false, 'max_weiblich' => 1]);
        AnmeldungRessource::query()->create(['anmeldung_id' => $this->anmeldung('Lena')->id, 'ressource_id' => $gruppe->id]);

        $this->assertFalse($gruppe->hatPlatzFuer(Person::GESCHLECHT_WEIBLICH));
        $this->assertTrue($gruppe->hatPlatzFuer(Person::GESCHLECHT_MAENNLICH));
    }

    public function test_zielgruppe_in_verwendung(): void
    {
        $wert = Katalogwert::query()->where('katalog', Ressource::KATALOG_ZIELGRUPPE)->where('wert', 4)->firstOrFail();
        $this->assertFalse($wert->wirdVerwendet());
        $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Küchenteam', 'zielgruppe' => 4]);
        $this->assertTrue($wert->wirdVerwendet());
    }

    public function test_musteroptionen(): void
    {
        $this->seed([MusterFreizeitenSeeder::class, MusterAnmeldungenSeeder::class, MusterOptionenSeeder::class]);
        $sommer = Freizeit::query()->where('titel', 'Sommerfreizeit')->firstOrFail();

        $this->assertSame(['T-Shirt-Größe', 'Zusatzangebote'], $sommer->optionen->pluck('titel')->all());
        $this->assertSame(['Zelt 1', 'Zelt 2'], $sommer->gruppenliste->pluck('titel')->all());
        $this->assertSame('1 / 8', $sommer->gruppenliste->first()->belegungstext());
    }
}

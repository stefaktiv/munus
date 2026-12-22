<?php

namespace Tests\Feature;

use App\Filament\Resources\Anmeldungen\AnmeldungResource;
use App\Filament\Resources\Anmeldungen\Seiten\AnmeldungenListe;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitenListe;
use App\Filament\Resources\Freizeiten\Widgets\Belegung;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Filament\Verknuepfungen\MitarbeiterRelationManager;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Rolle;
use Database\Seeders\MusterAnmeldungenSeeder;
use Database\Seeders\MusterFreizeitenSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\CreateAction;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class AnmeldungenTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        $this->freizeit = Freizeit::query()->create([
            'titel' => 'Testfreizeit', 'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00',
            'alter_min' => 12, 'alter_max' => 15, 'teilnehmer_max' => 1, 'preis' => 100,
        ]);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($benutzer);
    }

    private function person(string $vorname): Person
    {
        return Person::query()->where('vorname', $vorname)->firstOrFail();
    }

    private function beiFreizeit(): mixed
    {
        return Livewire::test(AnmeldungenRelationManager::class, ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class]);
    }

    public function test_anmelden_und_warteliste_wenn_voll(): void
    {
        $lena = $this->person('Lena');
        $paul = $this->person('Paul');

        $this->beiFreizeit()
            ->callAction(TestAction::make(CreateAction::class)->table(), ['person_id' => $lena->id, 'status' => Anmeldung::STATUS_TEILNEHMER])
            ->assertHasNoFormErrors();
        $this->beiFreizeit()
            ->callAction(TestAction::make(CreateAction::class)->table(), ['person_id' => $paul->id, 'status' => Anmeldung::STATUS_TEILNEHMER])
            ->assertHasNoFormErrors()
            ->assertNotified('Kein Platz mehr frei');
        Livewire::test(MitarbeiterRelationManager::class, ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->callAction(TestAction::make(CreateAction::class)->table(), ['person_id' => $this->person('Max')->id, 'aufgaben' => [Anmeldung::AUFGABE_FREIZEITLEITER]])
            ->assertHasNoFormErrors();

        $lenas = Anmeldung::query()->where('person_id', $lena->id)->firstOrFail();
        $this->assertFalse($lenas->warteliste);
        $this->assertNotNull($lenas->angemeldet_am);
        $this->assertTrue(Anmeldung::query()->where('person_id', $paul->id)->firstOrFail()->warteliste);
        $max = Anmeldung::query()->where('person_id', $this->person('Max')->id)->firstOrFail();
        $this->assertTrue($max->istMitarbeiter());
        $this->assertSame(['Freizeitleiter'], $max->aufgabentexte());

        $belegung = $this->freizeit->belegung();
        $this->assertSame(['teilnehmer' => 1, 'maennlich' => 0, 'weiblich' => 1, 'warteliste' => 1, 'mitarbeiter' => 1, 'frei' => 0], $belegung);
    }

    public function test_seite_aller_anmeldungen_mit_suche_und_filtern(): void
    {
        $sommer = Freizeit::query()->create(['titel' => 'Sommerlager', 'beginn' => '2028-08-01 10:00', 'ende' => '2028-08-10 16:00', 'preis' => 50]);
        $lena = Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Lena')->id]);
        $paul = Anmeldung::query()->create(['freizeit_id' => $sommer->id, 'person_id' => $this->person('Paul')->id, 'warteliste' => true]);
        $max = Anmeldung::query()->create(['freizeit_id' => $sommer->id, 'person_id' => $this->person('Max')->id, 'status' => Anmeldung::STATUS_MITARBEITER]);

        $this->get(AnmeldungResource::getUrl('index'))->assertOk()->assertSee('Lena');
        Livewire::test(AnmeldungenListe::class)
            ->assertCanSeeTableRecords([$lena, $paul, $max])
            ->searchTable((string) $paul->id)->assertCanSeeTableRecords([$paul])->assertCanNotSeeTableRecords([$lena, $max])
            ->searchTable('Lena')->assertCanSeeTableRecords([$lena])->assertCanNotSeeTableRecords([$paul])
            ->searchTable('')
            ->filterTable('jahr', 2028)->assertCanSeeTableRecords([$paul, $max])->assertCanNotSeeTableRecords([$lena])
            ->filterTable('kreis', 'mitarbeiter')->assertCanSeeTableRecords([$max])->assertCanNotSeeTableRecords([$paul])
            ->resetTableFilters()
            ->filterTable('stand', 'warteliste')->assertCanSeeTableRecords([$paul])->assertCanNotSeeTableRecords([$lena, $max]);

        // Offene Beträge nur mit Einblick in die Buchhaltung
        $verwaltung = Benutzer::factory()->create();
        $verwaltung->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($verwaltung);
        Livewire::test(AnmeldungenListe::class)
            ->filterTable('offen', true)->assertCanSeeTableRecords([$lena])->assertCanNotSeeTableRecords([$max]);
    }

    public function test_doppelte_anmeldung_wird_abgelehnt(): void
    {
        Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Lena')->id]);

        $this->beiFreizeit()
            ->callAction(TestAction::make(CreateAction::class)->table(), ['person_id' => $this->person('Lena')->id, 'status' => Anmeldung::STATUS_TEILNEHMER])
            ->assertHasFormErrors(['person_id' => 'unique']);
    }

    public function test_hinweis_bei_alter_und_freizeitsperre(): void
    {
        $this->freizeit->update(['teilnehmer_max' => 10]);

        $this->beiFreizeit()
            ->callAction(TestAction::make(CreateAction::class)->table(), ['person_id' => $this->person('Jonas')->id, 'status' => Anmeldung::STATUS_TEILNEHMER])
            ->assertHasNoFormErrors()
            ->assertNotified('Freizeitsperre');
        $this->beiFreizeit()
            ->callAction(TestAction::make(CreateAction::class)->table(), ['person_id' => $this->person('Max')->id, 'status' => Anmeldung::STATUS_TEILNEHMER])
            ->assertNotified('Das Alter passt nicht zur Freizeit');

        $this->assertTrue($this->freizeit->passtAlter($this->person('Lena')));
        $this->assertFalse($this->freizeit->passtAlter($this->person('Max')));
    }

    public function test_getrennte_plaetze_nach_geschlecht(): void
    {
        $this->freizeit->update(['teilnehmer_max' => 10, 'geschlecht_egal' => false, 'teilnehmer_max_weiblich' => 1]);
        Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Lena')->id]);

        $this->assertFalse($this->freizeit->hatPlatzFuer(Person::GESCHLECHT_WEIBLICH));
        $this->assertTrue($this->freizeit->hatPlatzFuer(Person::GESCHLECHT_MAENNLICH));
    }

    public function test_absagen_nachruecken_und_wieder_aufnehmen(): void
    {
        $lena = Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Lena')->id]);
        $paul = Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Paul')->id, 'warteliste' => true]);

        $this->beiFreizeit()->set('activeTab', 'alle')
            ->callAction(TestAction::make('absagen')->table($lena), ['absage_grund' => 'Zu alt'])
            ->assertNotified('Abgesagt');
        $lena->refresh();
        $this->assertTrue($lena->absage);
        $this->assertSame(today()->toDateString(), $lena->absage_am->toDateString());
        $this->assertSame('abgesagt', $lena->stand());

        $this->beiFreizeit()->set('activeTab', 'alle')
            ->callAction(TestAction::make('nachruecken')->table($paul));
        $this->assertFalse($paul->refresh()->warteliste);

        // Lena wieder aufnehmen: kein Platz mehr frei, also Warteliste
        $this->beiFreizeit()->set('activeTab', 'alle')
            ->callAction(TestAction::make('wiederaufnehmen')->table($lena));
        $lena->refresh();
        $this->assertFalse($lena->absage);
        $this->assertNull($lena->absage_am);
        $this->assertNull($lena->absage_grund);
        $this->assertSame('warteliste', $lena->stand());
    }

    public function test_stornieren(): void
    {
        $lena = Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Lena')->id]);

        $this->beiFreizeit()
            ->callAction(TestAction::make('stornieren')->table($lena), ['stornierung_am' => '2027-05-02']);
        $lena->refresh();
        $this->assertSame('storniert', $lena->stand());
        $this->assertSame('2027-05-02', $lena->stornierung_am->toDateString());
        $this->assertSame(1, $this->freizeit->belegung()['frei']);
    }

    public function test_reiter_freizeiten_bei_der_person(): void
    {
        $lena = $this->person('Lena');
        $this->assertFalse(AnmeldungenRelationManager::canViewForRecord($lena, PersonBearbeiten::class));
        $this->assertSame('Teilnehmer', AnmeldungenRelationManager::getTitle($this->freizeit, FreizeitBearbeiten::class));
        $this->assertSame('Freizeiten', AnmeldungenRelationManager::getTitle($lena, PersonBearbeiten::class));
        $lena->update(['reiter' => ['freizeiten']]);

        Livewire::test(AnmeldungenRelationManager::class, ['ownerRecord' => $lena, 'pageClass' => PersonBearbeiten::class])
            ->callAction(TestAction::make(CreateAction::class)->table(), ['freizeit_id' => $this->freizeit->id, 'status' => Anmeldung::STATUS_TEILNEHMER])
            ->assertHasNoFormErrors()
            ->assertSee('Testfreizeit');

        // Abgewählt, aber mit Inhalt: bleibt sichtbar
        $lena->update(['reiter' => []]);
        $this->assertTrue(AnmeldungenRelationManager::canViewForRecord($lena->refresh(), PersonBearbeiten::class));
    }

    public function test_aufgabe_in_verwendung_laesst_sich_nicht_loeschen(): void
    {
        $kassierer = Katalogwert::query()->where('katalog', Anmeldung::KATALOG_AUFGABE)->where('wert', 20)->firstOrFail();
        $this->assertFalse($kassierer->wirdVerwendet());

        Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Max')->id,
            'status' => Anmeldung::STATUS_MITARBEITER, 'aufgaben' => [10, 20]]);
        $this->assertTrue($kassierer->wirdVerwendet());
    }

    public function test_belegung_in_liste_und_auf_der_freizeitseite(): void
    {
        $this->freizeit->update(['teilnehmer_max' => 40]);
        Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Lena')->id]);
        Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Paul')->id, 'warteliste' => true]);

        Livewire::test(FreizeitenListe::class)->assertSee('1 / 40')->assertSee('1 auf der Warteliste');
        $stats = collect(invade(Livewire::test(Belegung::class, ['record' => $this->freizeit])->instance())->getStats())
            ->mapWithKeys(fn ($stat) => [$stat->getLabel() => (string) $stat->getValue()]);
        $this->assertSame(['Teilnehmer' => '1 von 40', 'Frei' => '39', 'Warteliste' => '1', 'Mitarbeiter' => '0'], $stats->all());
    }

    public function test_musteranmeldungen(): void
    {
        $this->seed([MusterFreizeitenSeeder::class, MusterAnmeldungenSeeder::class]);
        $sommer = Freizeit::query()->where('titel', 'Sommerfreizeit')->firstOrFail();

        $this->assertSame(2, $sommer->belegung()['teilnehmer']);
        $this->assertSame(2, $sommer->belegung()['mitarbeiter']);
        $this->assertSame(1, Freizeit::query()->where('titel', 'Jungscharlager')->firstOrFail()->belegung()['warteliste']);
    }
}

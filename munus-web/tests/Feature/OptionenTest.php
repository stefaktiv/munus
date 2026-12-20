<?php

namespace Tests\Feature;

use App\Filament\Buchhaltung\Anmeldungsbuchhaltung;
use App\Filament\Resources\Anmeldungen\Seiten\AnmeldungBearbeiten;
use App\Filament\Resources\Freizeiten\Beziehungen\GruppenRelationManager;
use App\Filament\Resources\Freizeiten\Beziehungen\OptionenRelationManager;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Freizeitoptionen\Beziehungen\AuswahlmoeglichkeitenRelationManager;
use App\Filament\Resources\Freizeitoptionen\Beziehungen\PersonenRelationManager;
use App\Filament\Resources\Freizeitoptionen\FreizeitoptionResource;
use App\Filament\Resources\Freizeitoptionen\Seiten\FreizeitoptionBearbeiten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Listen\OptionPersonenliste;
use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Benutzer;
use App\Models\Buchung;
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
        Livewire::test(OptionenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make(CreateAction::class)->table(), ['titel' => 'Zimmerwunsch', 'online' => true])
            ->assertHasNoFormErrors();
        $option = Freizeitoption::query()->where('titel', 'Zimmerwunsch')->firstOrFail();
        $this->assertSame(1, $option->anzahl_pro_person);

        $seite = ['ownerRecord' => $option, 'pageClass' => FreizeitoptionBearbeiten::class];
        Livewire::test(AuswahlmoeglichkeitenRelationManager::class, $seite)
            ->callAction(TestAction::make(CreateAction::class)->table(), ['titel' => 'Einzelzimmer', 'max_gesamt' => 4, 'aufpreis' => 50,
                'zielgruppe' => 7, 'geschlecht_egal' => false, 'max_maennlich' => 2, 'max_weiblich' => 2])
            ->assertHasNoFormErrors()
            ->callAction(TestAction::make(CreateAction::class)->table(), ['titel' => 'Doppelzimmer', 'aufpreis' => 0, 'zielgruppe' => 7])
            ->assertHasNoFormErrors()
            ->assertSee('Freie Plätze');

        $this->assertSame(['Einzelzimmer', 'Doppelzimmer'], $option->ressourcen()->reorder('sortierung')->pluck('titel')->all());
        $einzel = $option->ressourcen()->where('titel', 'Einzelzimmer')->firstOrFail();
        $this->assertSame($this->freizeit->id, $einzel->freizeit_id);
        $this->assertSame(Ressource::KATEGORIE_AUSWAHL, $einzel->kategorie);
        $this->assertSame('50.00', $einzel->aufpreis);
        $this->assertSame(['gesamt' => 4, 'maennlich' => 2, 'weiblich' => 2], $einzel->frei());

        $this->get(FreizeitoptionResource::getUrl('bearbeiten', ['record' => $option]))->assertOk()->assertSee('Zimmerwunsch');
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

    public function test_gruppe_und_optionen_getrennt_zuteilen(): void
    {
        $gruppe = $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Füchse', 'max_gesamt' => 1]);
        $kanu = $this->freizeit->optionen()->create(['titel' => 'Kanutour']);
        $ja = $kanu->ressourcen()->create(['titel' => 'Ja', 'zielgruppe' => 1, 'aufpreis' => 25]);
        $nein = $kanu->ressourcen()->create(['titel' => 'Nein', 'zielgruppe' => 1]);
        $lena = $this->anmeldung('Lena');

        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make('gruppe')->table($lena), ['gruppe' => $gruppe->id])
            ->assertHasNoFormErrors()
            ->assertNotified('Gespeichert')
            ->callAction(TestAction::make('optionen')->table($lena), ['option_'.$kanu->id => $ja->id])
            ->assertHasNoFormErrors();
        $this->assertEqualsCanonicalizing([$gruppe->id, $ja->id], $lena->ressourcen()->pluck('ressourcen.id')->all());
        $this->assertSame('1 / 1', $gruppe->belegungstext());

        // Je Option nur eine Wahl: „Nein“ ersetzt „Ja“, die Gruppe bleibt
        Livewire::test(AnmeldungBearbeiten::class, ['record' => $lena->id])
            ->assertSee('Füchse')
            ->callAction(TestAction::make('option_'.$kanu->id)->schemaComponent('optionsaktion_'.$kanu->id, 'form'), ['auswahl' => $nein->id])
            ->assertHasNoFormErrors();
        $this->assertEqualsCanonicalizing([$gruppe->id, $nein->id], $lena->ressourcen()->pluck('ressourcen.id')->all());

        // Zum Gruppenleiter machen
        Livewire::test(AnmeldungBearbeiten::class, ['record' => $lena->id])->callAction(TestAction::make('gruppenleiter')->schemaComponent('gruppenaktionen', 'form'));
        $this->assertSame($lena->person_id, $gruppe->fresh()->person_id);

        // Gruppe ist voll
        $paul = $this->anmeldung('Paul');
        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make('gruppe')->table($paul), ['gruppe' => $gruppe->id])
            ->assertHasFormErrors(['gruppe']);
        $this->assertSame(0, $paul->zuordnungen()->count());

        // Keine Gruppe nimmt die Zuteilung zurück
        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make('gruppe')->table($lena), ['gruppe' => 0])
            ->assertHasNoFormErrors();
        $this->assertSame([$nein->id], $lena->ressourcen()->pluck('ressourcen.id')->all());

        // Stornierte Anmeldungen belegen keinen Platz mehr
        $lena->update(['stornierung' => true]);
        $this->assertTrue($ja->hatPlatzFuer(Person::GESCHLECHT_MAENNLICH));
    }

    public function test_wechsel_der_auswahl_tauscht_die_buchung(): void
    {
        $zusatz = $this->freizeit->optionen()->create(['titel' => 'Zusatzangebot']);
        $kanu = $zusatz->ressourcen()->create(['titel' => 'Kanutour', 'aufpreis' => 25]);
        $klettern = $zusatz->ressourcen()->create(['titel' => 'Kletterpark', 'aufpreis' => 30]);
        $lena = $this->anmeldung('Lena');
        $aufpreise = fn (): array => Buchung::query()->where('anmeldung_id', $lena->id)->whereNotNull('ressource_id')
            ->orderBy('id')->get()->map(fn (Buchung $b): string => $b->text.' '.$b->betrag)->all();
        $aktion = TestAction::make('option_'.$zusatz->id)->schemaComponent('optionsaktion_'.$zusatz->id, 'form');

        $seite = Livewire::test(AnmeldungBearbeiten::class, ['record' => $lena->id])
            ->callAction($aktion, ['auswahl' => $kanu->id])->assertHasNoFormErrors();
        $this->assertSame(['Zusatzangebot - Kanutour 25.00'], $aufpreise());
        $konto = Livewire::test(Anmeldungsbuchhaltung::class, ['anmeldungId' => $lena->id])->assertSee('Zusatzangebot - Kanutour');

        // Wechsel: Buchung der Kanutour fällt weg, Kletterpark wird gebucht, die Anzeige lädt neu
        $seite->callAction($aktion, ['auswahl' => $klettern->id])->assertHasNoFormErrors()->assertDispatched('anmeldung-geaendert');
        $this->assertSame(['Zusatzangebot - Kletterpark 30.00'], $aufpreise());
        $konto->dispatch('anmeldung-geaendert')->assertSee('Zusatzangebot - Kletterpark')->assertDontSee('Zusatzangebot - Kanutour');

        // Keine Auswahl: auch der Aufpreis fällt weg
        $seite->callAction($aktion, ['auswahl' => 0])->assertHasNoFormErrors();
        $this->assertSame([], $aufpreise());
    }

    public function test_personen_der_option_mit_wahl_und_liste(): void
    {
        $zusatz = $this->freizeit->optionen()->create(['titel' => 'Zusatzangebot']);
        $kanu = $zusatz->ressourcen()->create(['titel' => 'Kanutour', 'aufpreis' => 25]);
        $lena = $this->anmeldung('Lena');
        $erika = $this->anmeldung('Erika');
        $this->anmeldung('Max', ['absage' => true]);
        $seite = ['ownerRecord' => $zusatz, 'pageClass' => FreizeitoptionBearbeiten::class];

        // Alle gültigen Anmeldungen, Abgesagte nicht; Zuteilung direkt im Reiter mit Buchung
        Livewire::test(PersonenRelationManager::class, $seite)
            ->assertCanSeeTableRecords([$lena, $erika])->assertCountTableRecords(2)
            ->callAction(TestAction::make('option_'.$zusatz->id)->table($lena), ['auswahl' => $kanu->id])
            ->assertHasNoFormErrors()->assertDispatched('anmeldung-geaendert')
            ->filterTable('wahl', $kanu->id)->assertCanSeeTableRecords([$lena])->assertCanNotSeeTableRecords([$erika])
            ->filterTable('wahl', 'keine')->assertCanSeeTableRecords([$erika])->assertCanNotSeeTableRecords([$lena]);
        $this->assertTrue(Buchung::query()->where('anmeldung_id', $lena->id)->where('ressource_id', $kanu->id)->exists());

        // Liste der Option: je Auswahl ein Abschnitt, ohne Wahl zuletzt
        $daten = (new OptionPersonenliste($zusatz))->datensaetze();
        $this->assertSame(['Kanutour', 'Keine Auswahl'], array_column($daten, 'Auswahl'));
        $this->assertSame(['Lena'], array_column((new OptionPersonenliste($zusatz, 'alle', $kanu))->datensaetze(), 'Vorname'));
        $this->assertSame([], (new OptionPersonenliste($zusatz, 'mitarbeiter'))->datensaetze());
        Livewire::test(PersonenRelationManager::class, $seite)
            ->callAction(TestAction::make('liste')->table(), ['kreis' => 'alle', 'ohne_wahl' => false, 'format' => 'xlsx'])
            ->assertHasNoFormErrors();
        Livewire::test(AuswahlmoeglichkeitenRelationManager::class, $seite)
            ->callAction(TestAction::make('auswahlliste')->table($kanu), ['kreis' => 'teilnehmer', 'format' => 'pdf'])
            ->assertHasNoFormErrors();
    }

    public function test_plaetze_nach_geschlecht_bei_auswahlmoeglichkeit(): void
    {
        $unterkunft = $this->freizeit->optionen()->create(['titel' => 'Unterkunft']);
        $huette = $unterkunft->ressourcen()->create(['titel' => 'Hütte', 'geschlecht_egal' => false, 'max_gesamt' => 3, 'max_weiblich' => 1, 'max_maennlich' => 2]);
        $lena = $this->anmeldung('Lena');
        $erika = $this->anmeldung('Erika');

        Livewire::test(AnmeldungBearbeiten::class, ['record' => $lena->id])
            ->callAction(TestAction::make('option_'.$unterkunft->id)->schemaComponent('optionsaktion_'.$unterkunft->id, 'form'), ['auswahl' => $huette->id])->assertHasNoFormErrors();
        Livewire::test(AnmeldungBearbeiten::class, ['record' => $erika->id])
            ->callAction(TestAction::make('option_'.$unterkunft->id)->schemaComponent('optionsaktion_'.$unterkunft->id, 'form'), ['auswahl' => $huette->id])->assertHasFormErrors(['auswahl']);
        $this->assertSame(['gesamt' => 2, 'maennlich' => 2, 'weiblich' => 0], $huette->frei());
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

        $this->assertSame(['T-Shirt-Größe', 'Kanutour', 'Unterkunft'], $sommer->optionen->pluck('titel')->all());
        $this->assertSame([1], $sommer->optionen->pluck('anzahl_pro_person')->unique()->values()->all());
        $this->assertSame(['Zelt 1', 'Zelt 2'], $sommer->gruppenliste->pluck('titel')->all());
        $this->assertSame('1 / 8', $sommer->gruppenliste->first()->belegungstext());
    }
}

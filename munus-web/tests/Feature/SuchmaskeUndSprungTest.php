<?php

namespace Tests\Feature;

use App\Filament\Kontaktdaten\AdressenRelationManager;
use App\Filament\Pages\Einstellungen;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Resources\Personen\Seiten\PersonAnlegen;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonenListe;
use App\Filament\Stammdaten\Sprung;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Filament\Verknuepfungen\MitarbeiterRelationManager;
use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Einstellung;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Rolle;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\CreateAction;
use Filament\Actions\EditAction;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class SuchmaskeUndSprungTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);
    }

    public function test_person_erstellen_uebernimmt_die_suchfelder(): void
    {
        $felder = ['vorname' => ' Karl* ', 'nachname' => 'Neu*mann', 'geburtsdatum' => '03.04.2012', 'geschlecht' => 10];
        $this->assertSame(['vorname' => 'Karl', 'nachname' => 'Neumann', 'geschlecht' => '10', 'ort' => '77777', 'geburtsdatum' => '2012-04-03'],
            PersonenListe::vorbelegung($felder, '77777'));
        // Jahr oder Tag und Monat allein sind kein Geburtsdatum
        $this->assertArrayNotHasKey('geburtsdatum', PersonenListe::vorbelegung(['geburtsdatum' => '2012']));

        Livewire::test(PersonenListe::class)
            ->set('suchfelder.nachname', 'Neu*mann')->set('suchfelder.vorname', 'Karl')
            ->assertActionExists(TestAction::make('suchen')->schemaComponent('suchknoepfe', 'suchmaske'))
            ->call('personenSuchen')->assertSee('Keine Person gefunden')
            ->callAction(TestAction::make('personErstellen')->schemaComponent('suchknoepfe', 'suchmaske'))
            ->assertRedirect(PersonResource::getUrl('create', ['vorname' => 'Karl', 'nachname' => 'Neumann']));

        // Die weiteren Filter stehen hinter dem Filtersymbol, das Geschlecht in der Suchmaske
        $max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $erika = Person::query()->where('vorname', 'Erika')->firstOrFail();
        Livewire::test(PersonenListe::class)
            ->call('suchfelderLeeren')
            ->set('suchfelder', ['nachname' => 'Muster', 'geschlecht' => $max->geschlecht])->call('personenSuchen')
            ->assertCanSeeTableRecords([$max])->assertCanNotSeeTableRecords([$erika])
            ->call('suchfelderLeeren')->assertSet('gesucht', [])->assertSee('Bitte Suchkriterien eingeben')
            ->filterTable('ort', ['ort' => '77777'])->assertCanSeeTableRecords([$max, $erika]);
        // Die letzte Suche bleibt beim nächsten Aufruf erhalten
        Livewire::test(PersonenListe::class)->set('suchfelder', ['nachname' => 'Muster'])->call('personenSuchen');
        Livewire::test(PersonenListe::class)->assertSet('suchfelder.nachname', 'Muster')->assertCanSeeTableRecords([$max, $erika]);

        $seite = Livewire::withQueryParams(['vorname' => 'Karl', 'nachname' => 'Neumann', 'geburtsdatum' => '2012-04-03', 'geschlecht' => '10', 'ort' => '77777'])
            ->test(PersonAnlegen::class)
            ->assertSchemaStateSet(['vorname' => 'Karl', 'nachname' => 'Neumann', 'geburtsdatum' => '2012-04-03', 'geschlecht' => 10]);
        $seite->call('create')->assertHasNoFormErrors();
        $karl = Person::query()->where('nachname', 'Neumann')->firstOrFail();

        // Ort oder PLZ wird bei der ersten Adresse vorgeschlagen
        Livewire::test(AdressenRelationManager::class, ['ownerRecord' => $karl, 'pageClass' => PersonBearbeiten::class])
            ->mountAction(TestAction::make(CreateAction::class)->table())
            ->assertSchemaStateSet(['plz' => '77777', 'ort' => null]);
    }

    public function test_hinweis_auf_weitere_inhaber(): void
    {
        $max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $adresse = $max->adressen()->wherePivot('inaktuell', false)->firstOrFail();
        $this->assertNotSame([], $adresse->inhabereintraege($max));

        Livewire::test(AdressenRelationManager::class, ['ownerRecord' => $max, 'pageClass' => PersonBearbeiten::class])
            ->mountAction(TestAction::make(EditAction::class)->table($adresse))
            ->assertMountedActionModalSee('Diese Adresse ist noch mit folgenden Personen verknüpft: Mustermann, Erika')
            ->assertMountedActionModalSee('Änderungen an der Adresse gelten für alle.')
            ->assertMountedActionModalDontSee('Person: Mustermann');
    }

    public function test_mitarbeiter_im_eigenen_reiter(): void
    {
        $freizeit = Freizeit::query()->create(['titel' => 'Testfreizeit', 'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00', 'preis' => 100]);
        $lena = Person::query()->where('vorname', 'Lena')->firstOrFail();
        $max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $teilnehmer = Anmeldung::query()->create(['person_id' => $lena->id, 'freizeit_id' => $freizeit->id]);
        $mitarbeiter = Anmeldung::query()->create(['person_id' => $max->id, 'freizeit_id' => $freizeit->id, 'status' => Anmeldung::STATUS_MITARBEITER,
            'aufgaben' => [Anmeldung::AUFGABE_FREIZEITLEITER], 'spaetere_anreise' => '2027-07-03 18:00']);
        $parameter = ['ownerRecord' => $freizeit, 'pageClass' => FreizeitBearbeiten::class];

        Livewire::test(AnmeldungenRelationManager::class, $parameter)->set('activeTab', 'alle')
            ->assertCanSeeTableRecords([$teilnehmer])->assertCanNotSeeTableRecords([$mitarbeiter])
            ->assertTableColumnDoesNotExist('person.geschlecht')
            ->filterTable('geschlecht', (string) $lena->geschlecht)->assertCanSeeTableRecords([$teilnehmer])
            ->assertActionVisible(TestAction::make('zurPerson')->table($teilnehmer));

        Livewire::test(MitarbeiterRelationManager::class, $parameter)
            ->assertCanSeeTableRecords([$mitarbeiter])->assertCanNotSeeTableRecords([$teilnehmer])
            ->assertTableColumnStateSet('aufgaben_text', 'Freizeitleiter', $mitarbeiter)
            ->assertTableColumnStateSet('zeitraum', 'ab 03.07. 18:00', $mitarbeiter)
            ->assertTableColumnStateSet('kinderschutz', 'fehlt', $mitarbeiter)
            ->assertActionHasUrl(TestAction::make('zurPerson')->table($mitarbeiter), PersonResource::getUrl('edit', ['record' => $max]))
            ->mountAction(TestAction::make(CreateAction::class)->table())
            ->assertSchemaStateSet(['status' => Anmeldung::STATUS_MITARBEITER]);

        $this->assertSame('Mitarbeiter', MitarbeiterRelationManager::getTitle($freizeit, FreizeitBearbeiten::class));
        $this->assertSame('Teilnehmer', AnmeldungenRelationManager::getTitle($freizeit, FreizeitBearbeiten::class));
        $this->assertFalse(MitarbeiterRelationManager::canViewForRecord($lena, PersonBearbeiten::class));
    }

    public function test_karte_zur_adresse(): void
    {
        $adresse = new Adresse(['strasse' => 'Musterstraße', 'hausnummer_von' => 1, 'plz' => '77777', 'ort' => 'Musterstadt']);
        $this->assertSame('https://www.openstreetmap.org/search?query=Musterstra%C3%9Fe%201%2C%2077777%20Musterstadt', Sprung::kartenUrl($adresse));

        Livewire::test(Einstellungen::class)->set('data.kartendienst', 'eigene')->set('data.kartenadresse', 'https://karte.example.org/?q=')
            ->call('speichern')->assertHasErrors();
        Livewire::test(Einstellungen::class)->set('data.kartendienst', 'eigene')->set('data.kartenadresse', 'https://karte.example.org/?q={adresse}')
            ->call('speichern')->assertHasNoErrors();
        $this->assertSame('https://karte.example.org/?q=Musterstra%C3%9Fe%201%2C%2077777%20Musterstadt', Sprung::kartenUrl($adresse));
        Einstellung::setzen(Sprung::EINSTELLUNG_KARTE, 'google');
        $this->assertStringStartsWith('https://www.google.com/maps/search/', Sprung::kartenUrl($adresse));

        $max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $gespeichert = $max->adressen()->firstOrFail();
        Livewire::test(AdressenRelationManager::class, ['ownerRecord' => $max, 'pageClass' => PersonBearbeiten::class])
            ->assertActionVisible(TestAction::make('karte')->table($gespeichert))
            ->assertActionHasUrl(TestAction::make('karte')->table($gespeichert), Sprung::kartenUrl($gespeichert));
    }
}

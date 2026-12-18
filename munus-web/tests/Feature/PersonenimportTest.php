<?php

namespace Tests\Feature;

use App\Filament\Pages\Personenimport as ImportSeite;
use App\Models\Adresse;
use App\Models\Benutzer;
use App\Models\Gemeinde;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\PersonOrganisation;
use App\Models\Protokolleintrag;
use App\Models\Recht;
use App\Stammdaten\Importzuordnung;
use App\Stammdaten\Personenimport;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use OpenSpout\Common\Entity\Row;
use OpenSpout\Common\Entity\Style\Style;
use OpenSpout\Writer\XLSX\Writer;
use RuntimeException;
use Tests\TestCase;

class PersonenimportTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(MusterStammdatenSeeder::class);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rechte()->attach(Recht::query()->where('kuerzel', 'daten.importieren')->firstOrFail());
        $this->actingAs($benutzer);
    }

    public function test_aufbereitung_von_anschrift_rufnummer_datum_und_geschlecht(): void
    {
        $this->assertSame(['strasse' => 'Musterstraße', 'hausnummer_von' => 12, 'hausnummer_bis' => null, 'hausnummer_zusatz' => 'a', 'plz' => '77777', 'ort' => 'Musterstadt'],
            Personenimport::adresse('Musterstraße 12a', null, '77777 Musterstadt', null));
        $this->assertSame(['strasse' => 'Am Hang', 'hausnummer_von' => 3, 'hausnummer_bis' => 5, 'hausnummer_zusatz' => null, 'plz' => '01234', 'ort' => 'Musterdorf'],
            Personenimport::adresse('Am Hang', '3-5', '1234', 'Musterdorf'));
        $this->assertSame('Straße des 17. Juni', Personenimport::adresse('Straße des 17. Juni', null, null, null)['strasse']);

        $this->assertSame(['landesvorwahl' => null, 'vorwahl' => '07777', 'rufnummer' => '123456'], Personenimport::rufnummer('07777/12 34 56'));
        $this->assertSame(['landesvorwahl' => '+49', 'vorwahl' => '07777', 'rufnummer' => '123456'], Personenimport::rufnummer('+49 7777 123456'));
        $this->assertSame(['landesvorwahl' => null, 'vorwahl' => null, 'rufnummer' => '123456'], Personenimport::rufnummer('123456'));

        $this->assertSame('2012-02-01', Personenimport::datum('01.02.2012'));
        $this->assertSame('2012-02-01', Personenimport::datum('1.2.12'));
        $this->assertSame('1998-02-01', Personenimport::datum('1.2.98'));
        $this->assertSame('2012-02-01', Personenimport::datum('2012-02-01'));
        $this->assertSame('2012-02-01', Personenimport::datum('40940'));
        $this->assertNull(Personenimport::datum('31.02.2012'));

        $this->assertSame(10, Personenimport::geschlechtAusAngabe('Herr'));
        $this->assertSame(20, Personenimport::geschlechtAusAngabe('w'));
        $this->assertNull(Personenimport::geschlechtAusAngabe('?'));

        $this->assertSame(['nachname' => 0, 'vorname' => 1, 'plz' => 2, 'email' => 3, 'mobil' => 4],
            Personenimport::zuordnungVorschlagen(['Pers_Nachname', 'Vorname', 'PLZ Ort', 'E-Mail', 'Handy']));
    }

    public function test_geschlecht_aus_den_vornamen_der_erfassten_personen(): void
    {
        foreach ([['Kim', 10], ['Kim', 20], ['Jonas', 10], ['Jonas', 10], ['Mia', 20]] as [$vorname, $geschlecht]) {
            Person::query()->create(['nachname' => 'Muster', 'vorname' => $vorname, 'geschlecht' => $geschlecht]);
        }
        $import = new Personenimport;
        $this->assertSame(10, $import->geschlechtAusVorname('Jonas'));
        $this->assertSame(10, $import->geschlechtAusVorname('jonas-peter'));
        $this->assertSame(20, $import->geschlechtAusVorname('Mia'));
        $this->assertNull($import->geschlechtAusVorname('Kim'), 'nicht eindeutig');
        $this->assertNull($import->geschlechtAusVorname('Unbekannt'));
    }

    public function test_csv_lesen_pruefen_und_importieren(): void
    {
        Person::query()->create(['nachname' => 'Muster', 'vorname' => 'Mia', 'geschlecht' => 20, 'geburtsdatum' => '2010-05-05']);
        $vorhanden = Adresse::query()->create(['strasse' => 'Musterstraße', 'hausnummer_von' => 1, 'plz' => '77777', 'ort' => 'Musterstadt']);
        $csv = "Nachname;Vorname;Geb.dat.;Anrede;Straße;PLZ;Ort;Telefon;E-Mail\r\n"
            ."Beispiel;Mia;03.04.2012;;Musterstraße 1;77777;Musterstadt;07777 123456;mia@example.org\r\n"
            ."Muster;Mia;05.05.2010;Frau;;;;;\r\n"
            .";Ohne;;;;;;;\r\n"
            ."Beispiel;Mia;03.04.2012;;;;;;\r\n"
            ."Größer;Jörg;;Herr;Weg 2;77777;Musterstadt;;keine-adresse\r\n";
        $pfad = tempnam(sys_get_temp_dir(), 'imp');
        file_put_contents($pfad, mb_convert_encoding($csv, 'Windows-1252', 'UTF-8'));

        $gelesen = Personenimport::lesen($pfad, 'liste.csv');
        @unlink($pfad);
        $this->assertSame('Straße', $gelesen['kopf'][4]);
        $this->assertCount(5, $gelesen['zeilen']);

        $import = new Personenimport;
        $geprueft = $import->pruefen($gelesen['zeilen'], Personenimport::zuordnungVorschlagen($gelesen['kopf']));
        $this->assertSame(20, $geprueft[0]['daten']['geschlecht']);
        $this->assertSame('Vorname', $geprueft[0]['geschlecht_aus']);
        $this->assertNotSame([], $geprueft[1]['dubletten']);
        $this->assertSame(['Nachname fehlt'], $geprueft[2]['fehler']);
        $this->assertStringStartsWith('Doppelt in der Datei', $geprueft[3]['fehler'][0]);
        $this->assertStringContainsString('ungültig', $geprueft[4]['hinweise'][0]);

        $ergebnis = $import->importieren($geprueft, 'liste.csv');
        $this->assertCount(2, $ergebnis['angelegt']);
        $this->assertSame(1, $ergebnis['vorhanden']);
        $this->assertSame(2, $ergebnis['fehlerhaft']);

        $mia = Person::query()->where('nachname', 'Beispiel')->firstOrFail();
        $this->assertSame('2012-04-03', $mia->geburtsdatum->toDateString());
        $this->assertSame($vorhanden->id, $mia->adressen()->first()->id, 'vorhandene Adresse verknüpft');
        $this->assertSame('123456', $mia->rufnummern()->first()->rufnummer);
        $this->assertSame('mia@example.org', $mia->emailadressen()->first()->adresse);
        $joerg = Person::query()->where('nachname', 'Größer')->firstOrFail();
        $this->assertSame(10, $joerg->geschlecht);
        $this->assertSame(2, $joerg->adressen()->first()->hausnummer_von);
        $this->assertTrue(Protokolleintrag::query()->where('hinweis', 'like', 'Import aus „liste.csv“: 2 Personen angelegt%')->exists());
    }

    /** @return list<array{zeile: int, daten: array<string, mixed>, geschlecht_aus: string|null, dubletten: list<int>, fehler: list<string>, hinweise: list<string>}> */
    private function gepruefteZeilen(string $csv): array
    {
        $pfad = tempnam(sys_get_temp_dir(), 'imp');
        file_put_contents($pfad, $csv);
        $gelesen = Personenimport::lesen($pfad, 'liste.csv');
        @unlink($pfad);

        return (new Personenimport)->pruefen($gelesen['zeilen'], Personenimport::zuordnungVorschlagen($gelesen['kopf']));
    }

    public function test_zuordnung_zu_einer_gemeinde_mit_aufgabe(): void
    {
        $gemeinde = Gemeinde::query()->where('name', 'Gemeinde Nord')->firstOrFail();
        // Vorhandene Person schon in der Gemeinde (Mitglied), ohne Aufgabe
        $vorhanden = Person::query()->create(['nachname' => 'Muster', 'vorname' => 'Mia', 'geschlecht' => 20, 'geburtsdatum' => '2010-05-05']);
        PersonGemeinde::query()->create(['person_id' => $vorhanden->id, 'gemeinde_id' => $gemeinde->id, 'mitglied' => true, 'quelle' => 'Telefonat']);
        // Zwei gleiche Personen: mehrdeutig
        foreach ([1, 2] as $_) {
            Person::query()->create(['nachname' => 'Doppelt', 'vorname' => 'Dora', 'geschlecht' => 20, 'geburtsdatum' => '2011-01-01']);
        }

        $geprueft = $this->gepruefteZeilen("Nachname;Vorname;Geburtsdatum;Geschlecht\r\n"
            ."Neu;Nina;02.02.2012;w\r\nMuster;Mia;05.05.2010;w\r\nDoppelt;Dora;01.01.2011;w\r\n");
        $zuordnung = Importzuordnung::ausFormular(['ziel' => 'gemeinde', 'gemeinde_id' => (string) $gemeinde->id,
            'freundesliste' => true, 'funktion' => '10200', 'art' => '10', 'vorhandene' => true]);
        $ergebnis = (new Personenimport)->importieren($geprueft, 'gemeinde.csv', $zuordnung);

        $nina = Person::query()->where('vorname', 'Nina')->firstOrFail();
        $this->assertSame([$nina->id, $vorhanden->id], $ergebnis['zugeordnet']);
        $this->assertSame([4], $ergebnis['mehrdeutig'], 'Zeile 4 (Dora) gibt es zweimal');

        $neu = PersonGemeinde::query()->where('person_id', $nina->id)->sole();
        $this->assertSame([$gemeinde->id, true, false, 'Import'], [$neu->gemeinde_id, $neu->freundesliste, (bool) $neu->mitglied, $neu->quelle]);
        $this->assertSame(['Jungschararbeit (Ehrenamtlicher Mitarbeiter)'], $neu->aufgaben->map->bezeichnung()->all());
        $this->assertSame(today()->toDateString(), $neu->aufgaben->first()->beginn->toDateString());

        // Vorhandene Zuordnung ergänzt, nicht verdoppelt
        $alt = PersonGemeinde::query()->where('person_id', $vorhanden->id)->sole();
        $this->assertSame([true, true, 'Telefonat', 1], [$alt->mitglied, $alt->freundesliste, $alt->quelle, $alt->aufgaben()->count()]);
        $this->assertSame(0, PersonGemeinde::query()->whereIn('person_id', Person::query()->where('nachname', 'Doppelt')->pluck('id'))->count());
        $this->assertTrue(Protokolleintrag::query()->where('hinweis', 'like', '%2 zugeordnet: Gemeinde Nord Musterstadt (Freundesliste, Jungschararbeit (Ehrenamtlicher Mitarbeiter))')->exists());

        // Ein zweiter Import derselben Datei ändert nichts mehr
        $wieder = (new Personenimport)->importieren($this->gepruefteZeilen("Nachname;Vorname;Geburtsdatum\r\nNeu;Nina;02.02.2012\r\n"), 'gemeinde.csv', $zuordnung);
        $this->assertSame([[], []], [$wieder['angelegt'], $wieder['zugeordnet']]);
        $this->assertSame(1, PersonGemeinde::query()->where('person_id', $nina->id)->sole()->aufgaben()->count());
    }

    public function test_zuordnung_zu_einer_organisation_und_ohne_vorhandene(): void
    {
        $organisation = Organisation::query()->where('name', 'Musterdruckerei GmbH')->firstOrFail();
        $vorhanden = Person::query()->create(['nachname' => 'Muster', 'vorname' => 'Max', 'geschlecht' => 10, 'geburtsdatum' => '1980-03-03']);

        $zuordnung = Importzuordnung::ausFormular(['ziel' => 'organisation', 'organisation_id' => $organisation->id,
            'organisation_art' => 3, 'zusatz' => 'Vertrieb', 'vorhandene' => false]);
        $this->assertSame('Musterdruckerei GmbH (Ansprechpartner, Vertrieb)', $zuordnung->beschreibung());
        $ergebnis = (new Personenimport)->importieren($this->gepruefteZeilen("Nachname;Vorname;Geburtsdatum\r\n"
            ."Neu;Nils;04.04.1990\r\nMuster;Max;03.03.1980\r\n"), 'firma.csv', $zuordnung);

        $nils = Person::query()->where('vorname', 'Nils')->firstOrFail();
        $this->assertSame([$nils->id], $ergebnis['zugeordnet']);
        $this->assertSame([$organisation->id, 3, 'Vertrieb'], array_values(PersonOrganisation::query()->where('person_id', $nils->id)->sole()
            ->only(['organisation_id', 'art', 'zusatz'])));
        $this->assertSame(0, PersonOrganisation::query()->where('person_id', $vorhanden->id)->count(), 'Vorhandene nicht zugeordnet');

        // Ohne Auswahl: keine Zuordnung
        $this->assertNull(Importzuordnung::ausFormular(['ziel' => null]));
        $this->assertNull(Importzuordnung::ausFormular(['ziel' => 'gemeinde', 'gemeinde_id' => null]));
    }

    public function test_xlsx_mit_datumszellen(): void
    {
        $pfad = tempnam(sys_get_temp_dir(), 'imp').'.xlsx';
        $schreiber = new Writer;
        $schreiber->openToFile($pfad);
        $schreiber->addRow(Row::fromValues(['Name', 'Vorname', 'Geburtstag']));
        $schreiber->addRow(Row::fromValues(['Muster', 'Max', new \DateTimeImmutable('2011-06-07')], (new Style)->setFormat('dd.mm.yyyy')));
        $schreiber->close();

        $gelesen = Personenimport::lesen($pfad, 'liste.xlsx');
        @unlink($pfad);
        $this->assertSame([['Muster', 'Max', '2011-06-07']], $gelesen['zeilen']);

        $this->expectException(RuntimeException::class);
        Personenimport::lesen($pfad, 'liste.pdf');
    }

    public function test_seite_mit_upload_und_import(): void
    {
        Storage::fake('local');
        $this->get(ImportSeite::getUrl())->assertOk();

        $datei = UploadedFile::fake()->createWithContent('personen.csv', "Nachname;Vorname;Geschlecht\r\nMuster;Lena;w\r\n");
        Livewire::test(ImportSeite::class)
            ->fillForm(['upload' => $datei])
            ->assertSet('kopf', ['Nachname', 'Vorname', 'Geschlecht'])
            ->assertSchemaStateSet(['zuordnung.nachname' => 0, 'zuordnung.geschlecht' => 2])
            ->assertSee('wird angelegt')
            ->assertDontSee('zugeordnet')
            ->fillForm(['zuweisung.ziel' => 'gemeinde'])
            ->call('importieren')
            ->assertHasFormErrors(['zuweisung.gemeinde_id' => 'required'])
            ->fillForm(['zuweisung.gemeinde_id' => Gemeinde::query()->where('name', 'Gemeinde im Tal')->value('id'), 'zuweisung.mitglied' => true])
            ->assertSee('wird angelegt und zugeordnet')
            ->call('importieren')
            ->assertHasNoFormErrors()
            ->assertSee('Zugeordnet: 1 Person zu Gemeinde im Tal Talhausen (Mitglied).')
            ->assertSet('kopf', []);
        $this->assertSame(20, Person::query()->where('vorname', 'Lena')->value('geschlecht'));
        $this->assertTrue(Person::query()->where('vorname', 'Lena')->firstOrFail()->personGemeinde()->sole()->mitglied);
        $this->assertSame([], Storage::disk('local')->allFiles(ImportSeite::ORDNER), 'Datei nach dem Import gelöscht');

        $ohne = Benutzer::factory()->create();
        $this->flushSession();
        $this->actingAs($ohne)->get(ImportSeite::getUrl())->assertForbidden();
    }
}

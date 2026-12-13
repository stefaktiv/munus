<?php

namespace Tests\Feature;

use App\Filament\Pages\Listen;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Gemeinden\Seiten\GemeindeBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Filament\Resources\Verbaende\Seiten\VerbandBearbeiten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Listen\Ausgabe;
use App\Listen\Stammdaten\GemeindeMitarbeiter;
use App\Listen\Stammdaten\GemeindeMitarbeiterKurz;
use App\Listen\Stammdaten\GemeindeMitarbeiterPersonen;
use App\Listen\Stammdaten\GemeindeMitglieder;
use App\Listen\Stammdaten\OrganisationPersonen;
use App\Listen\Stammdaten\PersonFreizeiten;
use App\Listen\Stammdaten\PersonUebersicht;
use App\Listen\Stammdaten\Stammdatenliste;
use App\Listen\Stammdaten\VerbandAdressliste;
use App\Listen\Uebersicht\GemeindenAdressen;
use App\Listen\Uebersicht\GemeindenMitarbeiter;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Gemeinde;
use App\Models\Katalogwert;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;
use App\Models\PersonOrganisation;
use App\Models\PersonVerband;
use App\Models\Protokolleintrag;
use App\Models\Rolle;
use App\Models\Verband;
use App\Versand\Teilnahmezertifikat;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Livewire\Livewire;
use Tests\TestCase;

class StammdatenlistenTest extends TestCase
{
    use RefreshDatabase;

    private Gemeinde $gemeinde;

    private int $funktion;

    private int $art;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-12 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        $benutzer = Benutzer::factory()->create(['vorname' => 'Admin', 'nachname' => 'Munus']);
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);

        $this->gemeinde = Gemeinde::query()->where('name', 'Gemeinde am Markt')->firstOrFail();
        $this->funktion = (int) array_key_first(Katalogwert::auswahl(PersonGemeindeAufgabe::KATALOG_FUNKTION));
        $this->art = (int) array_key_first(Katalogwert::auswahl(PersonGemeindeAufgabe::KATALOG_ART));
        $max = $this->zuordnen('Max', ['mitglied' => true]);
        $max->aufgaben()->create(['art' => $this->art, 'funktion' => $this->funktion, 'beginn' => '2020-01-01']);
        $max->aufgaben()->create(['art' => $this->art, 'funktion' => PersonGemeindeAufgabe::FUNKTION_FREITEXT, 'funktion_freitext' => 'Hausmeister', 'ende' => '2025-12-31']);
        $this->zuordnen('Erika', ['freundesliste' => true]);
        $this->zuordnen('Paul', ['mitglied' => true, 'inaktuell' => true]);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function person(string $vorname): Person
    {
        return Person::query()->where('vorname', $vorname)->firstOrFail();
    }

    private function zuordnen(string $vorname, array $daten): PersonGemeinde
    {
        return PersonGemeinde::query()->create(['person_id' => $this->person($vorname)->id, 'gemeinde_id' => $this->gemeinde->id, ...$daten]);
    }

    /** @return list<list<string>> */
    private function zellen(object $liste): array
    {
        return array_values(array_map(fn (array $z): array => $z['zellen'], array_filter(Ausgabe::zeilen($liste), fn (array $z): bool => isset($z['zellen']))));
    }

    /** @return list<string> */
    private function abschnitte(object $liste): array
    {
        return array_values(array_map(fn (array $z): string => $z['abschnitt'], array_filter(Ausgabe::zeilen($liste), fn (array $z): bool => isset($z['abschnitt']))));
    }

    public function test_auswahl_je_art(): void
    {
        $benutzer = auth()->user();
        $this->assertSame(['gemeinde-mitarbeiter', 'gemeinde-mitglieder', 'gemeinde-mitarbeiter-kurz', 'gemeinde-mitarbeiter-personen'],
            array_keys(Stammdatenliste::auswahl(Gemeinde::class, $benutzer)));
        $this->assertSame(['verband-adressliste'], array_keys(Stammdatenliste::auswahl(Verband::class, $benutzer)));
        $this->assertSame(['person-uebersicht', 'person-freizeiten'], array_keys(Stammdatenliste::auswahl(Person::class, $benutzer)));
        $this->assertNull(Stammdatenliste::klasse(Verband::class, 'gemeinde-mitglieder'));
        $this->assertFalse(Stammdatenliste::wertPruefen(VerbandAdressliste::class, null));
        $this->assertFalse(Stammdatenliste::wertPruefen(VerbandAdressliste::class, 'unbekannt'));
        $this->assertSame('vorstand', Stammdatenliste::wertPruefen(VerbandAdressliste::class, 'vorstand'));
        $this->assertNull(Stammdatenliste::wertPruefen(PersonFreizeiten::class, ''));
    }

    public function test_gemeindelisten(): void
    {
        $art = Katalogwert::klartext(PersonGemeindeAufgabe::KATALOG_ART, $this->art);
        $funktion = Katalogwert::klartext(PersonGemeindeAufgabe::KATALOG_FUNKTION, $this->funktion).' ('.$art.')';

        $mitarbeiter = new GemeindeMitarbeiter($this->gemeinde);
        $this->assertSame([$funktion], $this->abschnitte($mitarbeiter));
        $zeilen = $this->zellen($mitarbeiter);
        $this->assertCount(1, $zeilen);
        $this->assertSame(['1', 'Mustermann, Max', '12.04.1978', 'Musterstraße 1', '77777 Musterstadt'], array_slice($zeilen[0], 0, 5));
        $this->assertSame('Gemeinde am Markt Musterstadt', $mitarbeiter->kopfdaten()['freizeit']);

        $mitglieder = $this->zellen(new GemeindeMitglieder($this->gemeinde));
        $this->assertSame(['Mustermann, Erika', 'Mustermann, Max'], array_column($mitglieder, 1));
        $this->assertSame(['', '✓', '', ''], [$mitglieder[0][7], $mitglieder[1][7], $mitglieder[0][9], $mitglieder[1][9]]);

        $this->assertSame([['1', 'Mustermann, Max', '(0170) 1234567', 'max.mustermann@example.org', $funktion]], $this->zellen(new GemeindeMitarbeiterKurz($this->gemeinde)));

        $personen = new GemeindeMitarbeiterPersonen($this->gemeinde);
        $this->assertSame(['Mustermann, Max'], $this->abschnitte($personen));
        $zeilen = $this->zellen($personen);
        $this->assertSame([$funktion, '01.01.2020', '', 'aktuell'], array_slice($zeilen[1], 1));
        $this->assertSame(['Hausmeister ('.$art.')', '', '31.12.2025', 'beendet'], array_slice($zeilen[0], 1));
        $this->assertSame('808080', $personen->farbe($personen->datensaetze()[0]));
    }

    public function test_verband_und_organisation(): void
    {
        $verband = Verband::query()->where('kuerzel', 'MJV')->firstOrFail();
        PersonVerband::query()->create(['person_id' => $this->person('Max')->id, 'verband_id' => $verband->id, 'vorstand' => true]);
        PersonVerband::query()->create(['person_id' => $this->person('Anna')->id, 'verband_id' => $verband->id, 'hauptamtlich' => true]);
        PersonVerband::query()->create(['person_id' => $this->person('Erika')->id, 'verband_id' => $verband->id]);
        PersonVerband::query()->create(['person_id' => $this->person('Jonas')->id, 'verband_id' => $verband->id, 'inaktuell' => true]);

        $name = fn (string $wert): array => array_column($this->zellen(new VerbandAdressliste($verband, $wert)), 2);
        $this->assertSame(['Max'], $name('vorstand'));
        $this->assertSame(['Anna'], $name('hauptamtlich'));
        $this->assertSame(['Erika'], $name('ehrenamtlich'));
        $this->assertSame(['Anna', 'Erika', 'Max'], $name('funktion'));
        $vorstand = $this->zellen(new VerbandAdressliste($verband, 'vorstand'))[0];
        $this->assertSame("Musterstraße 1\n77777 Musterstadt", $vorstand[3]);
        $this->assertSame('Gemeinde am Markt Musterstadt', end($vorstand));
        $this->assertSame(['ohne Funktion'], $this->abschnitte(new VerbandAdressliste($verband, 'funktion')));
        $this->assertSame('Adressliste Vorstand', (new VerbandAdressliste($verband, 'vorstand'))->ueberschrift());

        $organisation = Organisation::query()->where('name', 'Musterdruckerei GmbH')->firstOrFail();
        PersonOrganisation::query()->create(['person_id' => $this->person('Anna')->id, 'organisation_id' => $organisation->id, 'zusatz' => 'Ansprechpartner']);
        $zeilen = $this->zellen(new OrganisationPersonen($organisation));
        $this->assertSame('Beispiel, Anna', $zeilen[0][1]);
        $this->assertSame('Ansprechpartner', end($zeilen[0]));
    }

    public function test_personenlisten(): void
    {
        $max = $this->person('Max');
        $sommer = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'art' => 1000, 'ort' => 'Musterstadt', 'beginn' => '2027-07-26 10:00', 'ende' => '2027-08-06 16:00']);
        $schulung = Freizeit::query()->create(['titel' => 'Grundkurs', 'art' => Freizeit::ART_SCHULUNG, 'beginn' => '2026-03-01 09:00', 'ende' => '2026-03-01 17:00']);
        Anmeldung::query()->create(['freizeit_id' => $sommer->id, 'person_id' => $max->id, 'status' => Anmeldung::STATUS_MITARBEITER]);
        Anmeldung::query()->create(['freizeit_id' => $schulung->id, 'person_id' => $max->id, 'absage' => true]);

        $alle = $this->zellen(new PersonFreizeiten($max));
        $this->assertSame(['Grundkurs', 'Sommerfreizeit'], array_column($alle, 2));
        $this->assertStringContainsString('abgesagt', $alle[0][6]);
        $this->assertSame(['Grundkurs'], array_column($this->zellen(new PersonFreizeiten($max, (string) Freizeit::ART_SCHULUNG)), 2));

        $uebersicht = new PersonUebersicht($max);
        $werte = array_column($uebersicht->datensaetze(), 'Wert', 'Angabe');
        $this->assertSame('Max Mustermann', $werte['Name']);
        $this->assertSame('DE02 1203 0000 0000 2020 51 (Musterbank)', $werte['Konto']);
        $this->assertSame('Musterstraße 1, 77777 Musterstadt', $werte['Adresse']);
        $this->assertStringContainsString('Mitglied', $werte['Gemeinde am Markt Musterstadt']);
        $this->assertStringNotContainsString('Hausmeister', $werte['Gemeinde am Markt Musterstadt']);
        $this->assertArrayNotHasKey('Religion', $werte);
        $this->assertSame(['Person', 'Kontakt', 'Gemeinden', 'Konten'], $this->abschnitte($uebersicht));

        [$inhalt] = Ausgabe::erzeugen($uebersicht, 'pdf');
        $this->assertStringStartsWith('%PDF', $inhalt);
        $this->assertSame(1, Protokolleintrag::query()->where('tabelle', 'personen')->where('datensatz_id', $max->id)->where('hinweis', 'Übersichtsblatt der Person (pdf)')->count());
    }

    public function test_uebergreifende_gemeindelisten(): void
    {
        $anna = PersonGemeinde::query()->create(['person_id' => $this->person('Anna')->id, 'gemeinde_id' => Gemeinde::query()->where('name', 'Gemeinde Nord')->value('id')]);
        $andere = (int) array_keys(Katalogwert::auswahl(PersonGemeindeAufgabe::KATALOG_FUNKTION))[1];
        $anna->aufgaben()->create(['art' => $this->art, 'funktion' => $andere]);

        $this->assertSame(['Beispiel, Anna', 'Mustermann, Max'], collect($this->zellen(new GemeindenMitarbeiter([])))->pluck(1)->sort()->values()->all());
        $nur = $this->zellen(new GemeindenMitarbeiter(['funktionen' => [$this->funktion]]));
        $this->assertSame(['Mustermann, Max'], array_column($nur, 1));
        $this->assertSame('Gemeinde am Markt Musterstadt', end($nur[0]));

        $adressen = $this->zellen(new GemeindenAdressen([]));
        $this->assertCount(5, $adressen);
        $markt = collect($adressen)->firstWhere(1, 'Gemeinde am Markt');
        $this->assertSame(['Marktplatz 2', '77777', 'Musterstadt'], array_slice($markt, 2, 3));

        Livewire::test(Listen::class)
            ->fillForm(['liste' => 'gemeinden-mitarbeiter', 'funktionen' => [$this->funktion], 'format' => 'xlsx'])
            ->assertFormFieldVisible('funktionen')->assertFormFieldHidden('jahr')
            ->call('erstellen')->assertFileDownloaded('mitarbeiter-aller-gemeinden.xlsx');
    }

    public function test_oberflaeche_und_zertifikat(): void
    {
        Livewire::test(GemeindeBearbeiten::class, ['record' => $this->gemeinde->getRouteKey()])
            ->callAction('listen', ['liste' => 'gemeinde-mitglieder', 'format' => 'pdf'])
            ->assertHasNoActionErrors()->assertFileDownloaded();
        $verband = Verband::query()->where('kuerzel', 'MJV')->firstOrFail();
        Livewire::test(VerbandBearbeiten::class, ['record' => $verband->getRouteKey()])
            ->callAction('listen', ['liste' => 'verband-adressliste', 'wert' => null, 'format' => 'pdf'])
            ->assertHasActionErrors(['wert' => 'required']);
        Livewire::test(PersonBearbeiten::class, ['record' => $this->person('Max')->getRouteKey()])
            ->callAction('listen', ['liste' => 'person-freizeiten', 'format' => 'xlsx'])
            ->assertHasNoActionErrors()->assertFileDownloaded();

        $schulung = Freizeit::query()->create(['titel' => 'Grundkurs', 'art' => Freizeit::ART_SCHULUNG, 'ort' => 'Talhausen',
            'beginn' => '2027-03-01 09:00', 'ende' => '2027-03-02 17:00', 'leitung' => 'Lena Leitung']);
        $paul = Anmeldung::query()->create(['freizeit_id' => $schulung->id, 'person_id' => $this->person('Paul')->id]);
        $lena = Anmeldung::query()->create(['freizeit_id' => $schulung->id, 'person_id' => $this->person('Lena')->id]);

        $vorbelegung = Teilnahmezertifikat::vorbelegung($schulung);
        $this->assertSame(['Talhausen', '2027-03-02', 'Lena Leitung', 'Freizeitleitung'],
            [$vorbelegung['ort'], $vorbelegung['datum'], $vorbelegung['unterzeichner'], $vorbelegung['funktion']]);
        Anmeldung::query()->create(['freizeit_id' => $schulung->id, 'person_id' => $this->person('Anna')->id, 'status' => Teilnahmezertifikat::STATUS_REFERENT]);
        $this->assertSame(['Anna Beispiel', 'Referent'], Teilnahmezertifikat::unterzeichner($schulung));
        $this->assertSame('Hiermit wird bescheinigt, dass Paul Mustermann, geboren am 01.02.2011, vom 01.03.2027 bis 02.03.2027 in Talhausen an der Veranstaltung „Grundkurs“ teilgenommen hat.',
            Teilnahmezertifikat::text($vorbelegung['text'], $paul->load('person', 'freizeit')));

        Livewire::test(AnmeldungenRelationManager::class, ['ownerRecord' => $schulung, 'pageClass' => FreizeitBearbeiten::class])
            ->selectTableRecords([$paul->id, $lena->id])
            ->callAction(TestAction::make('zertifikat')->table()->bulk(), $vorbelegung)
            ->assertHasNoFormErrors()
            ->assertFileDownloaded('zertifikate-grundkurs.pdf');
    }
}

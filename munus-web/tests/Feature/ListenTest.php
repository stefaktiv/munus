<?php

namespace Tests\Feature;

use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Listen\Ausgabe;
use App\Listen\Freizeitliste;
use App\Listen\Freizeitstatistik;
use App\Listen\FreizeitstatistikVerband;
use App\Listen\Geburtstagsliste;
use App\Listen\GesamtlisteAlleAngaben;
use App\Listen\GesamtlisteEmail;
use App\Listen\Gruppenleiterliste;
use App\Listen\Krankheitenliste;
use App\Listen\Mitarbeiterliste;
use App\Listen\MitarbeiterlisteAlleAngaben;
use App\Listen\MitarbeiterlisteErweitert;
use App\Listen\MitarbeiterlisteFuehrungszeugnisse;
use App\Listen\MitarbeiterlisteJugendring;
use App\Listen\MitarbeiterlisteQualifikation;
use App\Listen\MitarbeiterlisteZusatzoptionen;
use App\Listen\MitarbeiterSchulungsliste;
use App\Listen\Teilnehmerliste;
use App\Listen\TeilnehmerlisteAnmeldedatum;
use App\Listen\TeilnehmerlisteGruppenanmeldung;
use App\Listen\TeilnehmerlisteJugendring;
use App\Listen\TeilnehmerlisteWohnortkreis;
use App\Listen\TeilnehmerlisteZusatzoptionen;
use App\Listen\Warteliste;
use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Fuehrungszeugnis;
use App\Models\Person;
use App\Models\Postleitzahl;
use App\Models\Protokolleintrag;
use App\Models\Qualifikation;
use App\Models\Ressource;
use App\Models\Rolle;
use App\Models\Verband;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use OpenSpout\Reader\XLSX\Reader;
use Tests\TestCase;

class ListenTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        $this->freizeit = Freizeit::query()->create([
            'titel' => 'Testfreizeit', 'ort' => 'Musterstadt', 'beginn' => '2027-07-26 10:00', 'ende' => '2027-08-06 16:00',
            'preis' => 100, 'teilnehmer_min' => 5, 'teilnehmer_max' => 20,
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

    private function anmeldung(string $vorname, array $daten = []): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person($vorname)->id, ...$daten]);
    }

    /** Werte einer Spalte über alle Datenzeilen. */
    private function spalte(Freizeitliste $liste, string $feld): array
    {
        return array_column($liste->datensaetze(), $feld);
    }

    private function musteranmeldungen(): void
    {
        $this->anmeldung('Paul', ['angemeldet_am' => '2027-05-27']);
        $this->anmeldung('Lena', ['status' => Anmeldung::STATUS_BEGLEITPERSON]);
        $this->anmeldung('Erika', ['warteliste' => true, 'angemeldet_am' => '2027-07-16']);
        $this->anmeldung('Jonas', ['absage' => true]);
        $this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);
    }

    public function test_auswahl_nach_gruppen_und_rechten(): void
    {
        $auswahl = Freizeitliste::auswahl(auth()->user());
        $this->assertSame(['Teilnehmerlisten', 'Mitarbeiterlisten', 'Gesamtlisten', 'Statistik', 'Weitere Listen', 'Buchhaltung'], array_keys($auswahl));
        $this->assertCount(12, $auswahl['Teilnehmerlisten']);
        $this->assertCount(9, $auswahl['Mitarbeiterlisten']);
        $this->assertArrayHasKey('krankheitenliste', $auswahl['Weitere Listen']);
        $this->assertArrayHasKey('mitarbeiterliste-fuehrungszeugnisse', $auswahl['Mitarbeiterlisten']);
        $this->assertSame([1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 14, 17, 51, 52, 53, 55, 56, 58, 59, 61, 75, 80, 81, 77, 82, 79, 74, 13, 60, 71, 72],
            array_values(array_filter(array_map(fn (string $k): ?int => $k::nummer(), Freizeitliste::ARTEN))));

        $this->anmelden('mitarbeiter');
        $this->assertArrayNotHasKey('krankheitenliste', Freizeitliste::auswahl(auth()->user())['Weitere Listen']);
        $this->assertFalse(MitarbeiterlisteFuehrungszeugnisse::erlaubt(null));
    }

    public function test_teilnehmerliste_wie_munus1(): void
    {
        $this->musteranmeldungen();
        $max = $this->person('Paul');
        $adresse = Adresse::query()->create(['strasse' => 'Neue Straße', 'hausnummer_von' => 7, 'hausnummer_zusatz' => 'b', 'plz' => '77777', 'ort' => 'Musterstadt']);
        $max->adressen()->attach($adresse->id);

        $liste = new Teilnehmerliste($this->freizeit);
        // Teilnehmer und Begleitpersonen, ohne Warteliste, Absage und Mitarbeiter
        $this->assertSame(['Lena', 'Paul'], $this->spalte($liste, 'Vorname'));
        $this->assertSame(['Nr.', 'G', 'Nachname', 'Vorname', 'Geb.dat.', 'Straße', 'Nr.', '', 'PLZ', 'Ort', 'Vorwahl', 'Rufnummer'],
            array_map(fn ($s) => $s->titel, $liste->spalten()));
        $paul = Ausgabe::zeilen($liste)[1]['zellen'];
        $this->assertSame(['2', 'M', 'Mustermann', 'Paul'], array_slice($paul, 0, 4));
        $this->assertSame(['Neue Straße', '7', 'b'], array_slice($paul, 5, 3));
        $this->assertSame('Mustermann, Paul', $liste->datensaetze()[1]['Name']);
    }

    public function test_warteliste_und_anmeldedatum(): void
    {
        $this->musteranmeldungen();
        $this->assertSame(['Erika'], $this->spalte(new Warteliste($this->freizeit), 'Vorname'));
        $this->assertSame([10], $this->spalte(new Warteliste($this->freizeit), 'Tage vor Freizeit'));
        $this->assertSame(60, $this->spalte(new TeilnehmerlisteAnmeldedatum($this->freizeit), 'Tage vor Freizeit')[1]);
    }

    public function test_wohnortkreis_sortiert_nach_bundesland(): void
    {
        $this->anmeldung('Paul');
        $this->anmeldung('Lena');
        foreach (['Paul' => 'Bayern', 'Lena' => 'Baden-Württemberg'] as $vorname => $land) {
            $adresse = Adresse::query()->create(['plz' => '11111', 'ort' => 'Musterdorf']);
            // Die regionalen Felder kommen sonst aus der Postleitzahl
            Adresse::query()->whereKey($adresse->id)->update(['bundesland' => $land, 'kreis' => 'Musterkreis']);
            $this->person($vorname)->adressen()->attach($adresse->id);
        }

        $this->assertSame(['Baden-Württemberg', 'Bayern'], $this->spalte(new TeilnehmerlisteWohnortkreis($this->freizeit), 'Bundesland'));
    }

    public function test_jugendring_format(): void
    {
        $this->anmeldung('Paul');
        $liste = new TeilnehmerlisteJugendring($this->freizeit);
        $this->assertSame('B. Teilnehmer', $liste->ueberschrift());
        $this->assertSame(14, mb_substr_count($liste->datensaetze()[0]['Anwesenheit'], '☐'));
        $this->assertStringContainsString('Antragsteller: ', $this->wordtext(Ausgabe::word($liste)));
    }

    public function test_zusatzoptionen_je_option(): void
    {
        $paul = $this->anmeldung('Paul');
        $lena = $this->anmeldung('Lena', ['status' => Anmeldung::STATUS_BEGLEITPERSON]);
        $shirt = $this->freizeit->optionen()->create(['titel' => 'T-Shirt']);
        $m = $shirt->ressourcen()->create(['titel' => 'M']);
        $l = $shirt->ressourcen()->create(['titel' => 'L']);
        $ausflug = $this->freizeit->optionen()->create(['titel' => 'Ausflug']);
        $kanu = $ausflug->ressourcen()->create(['titel' => 'Kanu']);
        $paul->ressourcen()->attach([$m->id, $kanu->id]);
        $lena->ressourcen()->attach([$l->id]);

        $liste = new TeilnehmerlisteZusatzoptionen($this->freizeit);
        $zeilen = Ausgabe::zeilen($liste);
        $this->assertSame(['abschnitt' => 'Ausflug'], $zeilen[0]);
        $this->assertSame(['abschnitt' => 'T-Shirt'], $zeilen[2]);
        $this->assertSame(['L', 'M'], [$zeilen[3]['zellen'][6], $zeilen[4]['zellen'][6]]);
        $this->assertSame('J', $zeilen[3]['zellen'][1]);
        $this->assertSame(['1', '2'], [$zeilen[3]['zellen'][0], $zeilen[4]['zellen'][0]]);
    }

    public function test_gruppenleiter_und_gruppenanmeldung(): void
    {
        $gruppe = $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Füchse', 'person_id' => $this->person('Max')->id]);
        $this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER])->ressourcen()->attach($gruppe->id);
        $this->anmeldung('Paul')->ressourcen()->attach($gruppe->id);
        $this->anmeldung('Lena', ['status' => Anmeldung::STATUS_BEGLEITPERSON])->ressourcen()->attach($gruppe->id);
        $this->anmeldung('Erika');

        $leiter = (new Gruppenleiterliste($this->freizeit))->datensaetze();
        $this->assertSame([['Max', 'Füchse', $gruppe->id]], array_map(fn ($d) => [$d['Vorname'], $d['Gruppe'], $d['Gruppen-ID']], $leiter));

        $liste = new TeilnehmerlisteGruppenanmeldung($this->freizeit);
        $this->assertSame(['Lena', 'Max', 'Paul'], $this->spalte($liste, 'Vorname'));
        $this->assertSame([null, 'GL', null], $this->spalte($liste, 'GL'));
        $this->assertSame(['BP', null, null], $this->spalte($liste, 'BP'));
        $this->assertSame(['Gruppenmitglieder' => 3, 'Begleitpersonen' => 1, 'Männlich' => 2, 'Weiblich' => 1], $liste->eckdaten());
    }

    public function test_geburtstage_waehrend_der_freizeit(): void
    {
        $this->person('Lena')->update(['geburtsdatum' => '2015-07-26']);   // erster Tag
        $this->person('Paul')->update(['geburtsdatum' => '2014-08-06']);   // letzter Tag
        $this->person('Erika')->update(['geburtsdatum' => '1980-08-07']);  // einen Tag danach
        $this->anmeldung('Paul');
        $this->anmeldung('Lena');
        $this->anmeldung('Erika', ['status' => Anmeldung::STATUS_MITARBEITER]);

        $liste = new Geburtstagsliste($this->freizeit);
        $this->assertSame(['Lena', 'Paul'], $this->spalte($liste, 'Vorname'));
        $this->assertSame(['Mo, 26.07.2027', 'Fr, 06.08.2027'], $this->spalte($liste, 'Geburtstag'));
        $this->assertSame([12, 13], $this->spalte($liste, 'Wird'));
        $this->assertSame('geburtstage-waehrend-der-freizeit-testfreizeit-2027.pdf', $liste->dateiname('pdf'));
    }

    public function test_geburtstage_ueber_den_jahreswechsel_und_am_29_februar(): void
    {
        $winter = Freizeit::query()->create(['titel' => 'Winter', 'beginn' => '2027-12-28', 'ende' => '2028-03-01', 'preis' => 0]);
        $this->person('Lena')->update(['geburtsdatum' => '2012-02-29']);
        $this->person('Paul')->update(['geburtsdatum' => '2014-01-02']);
        foreach (['Lena', 'Paul'] as $vorname) {
            Anmeldung::query()->create(['freizeit_id' => $winter->id, 'person_id' => $this->person($vorname)->id]);
        }

        $this->assertSame(['So, 02.01.2028', 'Di, 29.02.2028'], $this->spalte(new Geburtstagsliste($winter), 'Geburtstag'));
    }

    public function test_krankheiten_nur_eingetragene_auch_mitarbeiter(): void
    {
        $this->person('Lena')->update(['krankheiten' => 'Laktoseunverträglichkeit']);
        $this->person('Max')->update(['krankheiten' => 'Pollenallergie']);
        $this->anmeldung('Lena');
        $this->anmeldung('Paul');
        $this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);

        $liste = new Krankheitenliste($this->freizeit);
        $this->assertSame(['Laktoseunverträglichkeit', 'Pollenallergie'], $this->spalte($liste, 'Krankheiten'));
        $this->assertFalse(Krankheitenliste::erlaubt(Benutzer::factory()->create()));
    }

    // ------------------------------------------------------------ Teil 2: Mitarbeiter, Gesamtlisten, Statistik

    /** Max ist Freizeitleiter, Erika Mitarbeiterin auf der Warteliste, Lena minderjährige Mitarbeiterin. */
    private function mitarbeiter(): void
    {
        $this->anmeldung('Paul', ['angemeldet_am' => '2027-05-27']);
        $this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER, 'aufgaben' => [Anmeldung::AUFGABE_FREIZEITLEITER]]);
        $this->anmeldung('Lena', ['status' => Anmeldung::STATUS_MITARBEITER]);
        $this->anmeldung('Erika', ['status' => Anmeldung::STATUS_MITARBEITER, 'warteliste' => true]);
        $this->anmeldung('Jonas', ['status' => Anmeldung::STATUS_MITARBEITER, 'absage' => true]);
    }

    public function test_mitarbeiterliste_wie_munus1(): void
    {
        $this->mitarbeiter();
        $liste = new Mitarbeiterliste($this->freizeit);
        // Nur angemeldete Mitarbeiter, ohne Warteliste und Absage
        $this->assertSame(['Lena', 'Max'], $this->spalte($liste, 'Vorname'));
        $zeilen = Ausgabe::zeilen($liste);
        $this->assertSame([null, Freizeitliste::ROT], array_column($zeilen, 'farbe'));
        $this->assertSame('Freizeitleiter in roter Schrift', $liste->fussnote());
        $this->assertSame('Mitarbeiterlisten', Freizeitliste::GRUPPEN[$liste::gruppe()]);

        $jugendring = new MitarbeiterlisteJugendring($this->freizeit);
        $this->assertSame('A. Referenten, verantwortliche Mitarbeiter', $jugendring->ueberschrift());
        $this->assertSame(['Nr.', 'Zuname, Vorname', 'PLZ, Ort', "Anwesenheitstag (Kalendertage)\nbitte ankreuzen", 'Eigenhändige Unterschrift'],
            array_map(fn ($s) => $s->titel, $jugendring->spalten()));
        $this->assertSame([null, null], array_column(Ausgabe::zeilen($jugendring), 'farbe'));
        $this->assertStringContainsString('color: #C00000', view('listen.pdf', ['liste' => $liste, 'kopf' => Ausgabe::kopf($liste),
            'zeilen' => $zeilen, 'faktor' => 1, 'schrift' => 8])->render());
    }

    public function test_mitarbeiterliste_erweitert(): void
    {
        $this->freizeit->update(['fuehrungszeugnis_erforderlich' => true]);
        $this->mitarbeiter();
        Fuehrungszeugnis::query()->create(['person_id' => $this->person('Lena')->id, 'ausgestellt_am' => '2026-10-01']);

        $liste = new MitarbeiterlisteErweitert($this->freizeit);
        $daten = collect($liste->datensaetze())->keyBy('Vorname');
        $this->assertSame([null, 'X'], [$daten['Lena']['Führungszeugnis fehlt'], $daten['Max']['Führungszeugnis fehlt']]);
        // Lena ist zu Beginn 14 und hat keine Elternbestätigung
        $this->assertSame(['X', null], [$daten['Lena']['Elternbestätigung fehlt'], $daten['Max']['Elternbestätigung fehlt']]);
        $this->assertStringContainsString('EB fehlt: der minderjährige Mitarbeiter', $liste->fussnote());
    }

    public function test_schulungsliste_mit_filter(): void
    {
        $this->mitarbeiter();
        $grundkurs = Freizeit::query()->create(['titel' => 'Grundkurs Mitarbeiter', 'ort' => 'Talhausen', 'art' => Freizeit::ART_SCHULUNG, 'beginn' => '2026-03-06', 'ende' => '2026-03-08']);
        $hilfe = Freizeit::query()->create(['titel' => 'Erste Hilfe', 'art' => Freizeit::ART_SCHULUNG, 'beginn' => '2025-10-10', 'ende' => '2025-10-10']);
        $ausflug = Freizeit::query()->create(['titel' => 'Grundkurs ohne Schulung', 'beginn' => '2026-05-01']);
        foreach ([$grundkurs, $hilfe, $ausflug] as $f) {
            Anmeldung::query()->create(['freizeit_id' => $f->id, 'person_id' => $this->person('Max')->id]);
        }

        $liste = new MitarbeiterSchulungsliste($this->freizeit);
        $this->assertSame([['Lena', null], ['Max', 'Erste Hilfe'], ['Max', 'Grundkurs Mitarbeiter']],
            array_map(fn (array $d): array => [$d['Vorname'], $d['Schulung']], $liste->datensaetze()));
        $this->assertSame(Freizeitliste::LILA, Ausgabe::zeilen($liste)[1]['farbe']);

        $gefiltert = new MitarbeiterSchulungsliste($this->freizeit, 'Grund');
        $this->assertSame([null, 'Grundkurs Mitarbeiter'], $this->spalte($gefiltert, 'Schulung'));
        $this->assertSame(['Talhausen', '06.03.2026'], [$gefiltert->datensaetze()[1]['Schulungsort'], $gefiltert->datensaetze()[1]['Schulungsbeginn']]);
    }

    public function test_mitarbeiter_mit_qualifikation_und_zusatzoptionen(): void
    {
        $this->mitarbeiter();
        $art = array_key_first(MitarbeiterlisteQualifikation::wertfeld()['optionen']);
        Qualifikation::query()->create(['person_id' => $this->person('Max')->id, 'art' => (int) $art]);
        Qualifikation::query()->create(['person_id' => $this->person('Lena')->id, 'art' => (int) $art, 'gueltig_bis' => '2027-06-30']);

        $liste = new MitarbeiterlisteQualifikation($this->freizeit, $art);
        $klartext = MitarbeiterlisteQualifikation::wertfeld()['optionen'][$art];
        $this->assertSame('Liste der Mitarbeiter mit Qualifikation: '.$klartext, $liste->ueberschrift());
        // Lenas Qualifikation läuft vor Beginn der Freizeit ab
        $this->assertSame(['Qualifikation nicht vorhanden', 'Qualifikation vorhanden: '.$klartext], $this->spalte($liste, 'Qualifikation vorhanden'));
        $this->assertFalse(Freizeitliste::wertPruefen(MitarbeiterlisteQualifikation::class, null));
        $this->assertFalse(Freizeitliste::wertPruefen(MitarbeiterlisteQualifikation::class, '99999'));
        $this->assertNull(Freizeitliste::wertPruefen(Mitarbeiterliste::class, 'egal'));

        $shirt = $this->freizeit->optionen()->create(['titel' => 'T-Shirt']);
        Anmeldung::query()->where('person_id', $this->person('Max')->id)->sole()->ressourcen()->attach($shirt->ressourcen()->create(['titel' => 'XL'])->id);
        Anmeldung::query()->where('person_id', $this->person('Paul')->id)->sole()->ressourcen()->attach($shirt->ressourcen()->create(['titel' => 'S'])->id);
        $zeilen = Ausgabe::zeilen(new MitarbeiterlisteZusatzoptionen($this->freizeit));
        $this->assertSame(['abschnitt' => 'T-Shirt'], $zeilen[0]);
        $this->assertCount(2, $zeilen);
        $this->assertSame(['1', 'Mustermann', 'Max'], array_slice($zeilen[1]['zellen'], 0, 3));
    }

    public function test_fuehrungszeugnisliste_vertraulich(): void
    {
        $this->mitarbeiter();
        Fuehrungszeugnis::query()->create(['person_id' => $this->person('Max')->id, 'ausgestellt_am' => '2025-01-10', 'eingesehen_am' => '2025-02-01', 'eingesehen_durch' => 'Admin Munus']);
        Fuehrungszeugnis::query()->create(['person_id' => $this->person('Max')->id, 'ausgestellt_am' => '2026-01-10', 'eingesehen_durch' => 'Mitarbeiter Munus']);

        $liste = new MitarbeiterlisteFuehrungszeugnisse($this->freizeit);
        $this->assertTrue($liste->vertraulich());
        // Wie in Munus 1 auch Mitarbeiter auf der Warteliste; das neueste Führungszeugnis
        $this->assertSame(['Erika', 'Lena', 'Max'], $this->spalte($liste, 'Vorname'));
        $this->assertSame([null, null, '10.01.2026'], $this->spalte($liste, 'Führungszeugnis vom'));
        $this->assertSame('Mitarbeiter Munus', $liste->datensaetze()[2]['Eingesehen durch']);

        Ausgabe::erzeugen($liste, 'pdf');
        $this->assertSame(1, Protokolleintrag::query()->where('aktion', Protokolleintrag::AUSGEGEBEN)->count());
    }

    public function test_gesamtlisten_und_mitarbeiter_alle_angaben(): void
    {
        $this->mitarbeiter();
        $this->anmeldung('Anna', ['status' => Anmeldung::STATUS_BEGLEITPERSON]);

        $this->assertSame(['Anna', 'Lena', 'Max', 'Paul'], $this->spalte(new GesamtlisteEmail($this->freizeit), 'Vorname'));
        $this->assertSame(['Anna', 'Lena', 'Max', 'Paul'], $this->spalte(new GesamtlisteAlleAngaben($this->freizeit), 'Vorname'));
        $this->assertSame(['Lena', 'Max'], $this->spalte(new MitarbeiterlisteAlleAngaben($this->freizeit), 'Vorname'));
        $this->assertSame('A3', (new GesamtlisteAlleAngaben($this->freizeit))->papier());
        $this->assertSame('Gesamtlisten', Freizeitliste::GRUPPEN[GesamtlisteEmail::gruppe()]);
    }

    public function test_freizeitstatistik(): void
    {
        $this->mitarbeiter();
        $this->anmeldung('Anna', ['status' => Anmeldung::STATUS_BEGLEITPERSON, 'angemeldet_am' => '2027-01-02']);

        $liste = new Freizeitstatistik($this->freizeit);
        $this->assertFalse($liste->querformat());
        // Alter ohne Begleitpersonen: nur Paul (16)
        $this->assertSame([['Alter' => 16, 'Anzahl' => 1]], $liste->datensaetze());
        [$zahlen, $wochen] = $liste->vortabellen();
        $this->assertSame(['Teilnehmerzahl:', 2, '(mit Begleitpersonen)', 'Mitarbeiterzahl:', 2], $zahlen['zeilen'][0]);
        $this->assertSame(['Darunter männlich:', 1, '', 'Darunter männlich:', 1], $zahlen['zeilen'][1]);
        $this->assertSame(['Darunter weiblich:', 1, '', 'Darunter weiblich:', 1], $zahlen['zeilen'][2]);
        $this->assertSame('16,00', $zahlen['zeilen'][3][1]);
        // Paul hat sich am 27.05.2027 angemeldet (gut 8 Wochen vor Beginn), Anna im Januar
        $this->assertSame(['Wochen v. FZ:', 20, 16, 12, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0], $wochen['zeilen'][0]);
        $this->assertSame(['Teilnehmer:', 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2], $wochen['zeilen'][1]);
        $this->assertStringContainsString('Entwicklung der Teilnehmerzahlen', $this->wordtext(Ausgabe::word($liste)));
    }

    public function test_freizeitstatistik_nach_verband(): void
    {
        $verband = Verband::query()->firstOrFail();
        $this->mitarbeiter();
        $this->anmeldung('Anna', ['status' => Anmeldung::STATUS_BEGLEITPERSON]);
        $liste = new FreizeitstatistikVerband($this->freizeit);
        // Ohne Zuordnung der Gemeinde zu einem Verband zählt niemand
        $this->assertSame([], $liste->datensaetze());

        // Die Mustermanns wohnen in Musterstadt (Gemeinde 08999001), Anna hat keine Adresse
        Postleitzahl::query()->where('plz', '77777')->update(['verband_id' => $verband->id]);
        $this->assertSame([['VER-ID' => $verband->id, 'Verband' => $verband->name, 'Gesamt' => 3, 'Teilnehmer' => 1, 'Mitarbeiter' => 2, 'Begleitpersonen' => 0]],
            (new FreizeitstatistikVerband($this->freizeit))->datensaetze());
    }

    public function test_liste_mit_angabe_ueber_aktion_und_route(): void
    {
        $this->mitarbeiter();
        $art = array_key_first(MitarbeiterlisteQualifikation::wertfeld()['optionen']);

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->id])
            ->callAction('listen', ['liste' => 'mitarbeiterliste-qualifikation', 'format' => 'xlsx', 'wert_auswahl' => $art])
            ->assertFileDownloaded();
        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->id])
            ->callAction('listen', ['liste' => 'mitarbeiterliste-qualifikation', 'format' => 'xlsx'])
            ->assertHasFormErrors(['wert_auswahl' => 'required']);
        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->id])
            ->callAction('listen', ['liste' => 'mitarbeiter-schulungsliste', 'format' => 'pdf', 'wert_text' => 'Grund'])
            ->assertFileDownloaded('mitarbeiter-schulungsliste-testfreizeit-2027.pdf');

        $this->get(route('freizeiten.liste', [$this->freizeit, 'mitarbeiterliste-qualifikation', 'pdf']))->assertNotFound();
        $this->get(route('freizeiten.liste', [$this->freizeit, 'mitarbeiterliste-qualifikation', 'pdf']).'?wert='.$art)->assertOk();
    }

    public function test_alle_listen_in_allen_formaten(): void
    {
        $this->musteranmeldungen();
        $this->person('Paul')->update(['nachname' => 'Ärger']);

        foreach (Freizeitliste::ARTEN as $klasse) {
            $liste = new $klasse($this->freizeit);
            $this->assertStringStartsWith('%PDF', Ausgabe::pdf($liste), $klasse);
            $this->assertStringStartsWith('PK', Ausgabe::excel($liste), $klasse);
            $this->assertStringStartsWith('PK', Ausgabe::rohdaten($liste), $klasse);
            $this->assertStringStartsWith('PK', Ausgabe::word($liste), $klasse);
        }
    }

    public function test_excel_und_rohdaten_inhalt(): void
    {
        $this->anmeldung('Paul');
        $this->person('Paul')->update(['nachname' => 'Ärger']);
        $liste = new Teilnehmerliste($this->freizeit);

        $excel = $this->lesen(Ausgabe::excel($liste));
        $this->assertSame('Teilnehmerliste', $excel[0][0]);
        $this->assertSame('Testfreizeit in Musterstadt vom 26.07.2027 bis 06.08.2027', $excel[1][0]);
        $kopf = array_search('Nr.', array_column($excel, 0), true);
        $this->assertSame(['1', 'M', 'Ärger', 'Paul'], array_slice($excel[$kopf + 1], 0, 4));

        $rohdaten = $this->lesen(Ausgabe::rohdaten($liste));
        $this->assertContains('Nachname', $rohdaten[0]);
        $this->assertContains('Bundesland', $rohdaten[0]);
        $this->assertCount(2, $rohdaten);

        $word = $this->wordtext(Ausgabe::word($liste));
        $this->assertStringContainsString('Ärger', $word);
        $this->assertStringContainsString('Teilnehmerzahl: 1', $word);
    }

    public function test_herunterladen_ueber_die_route(): void
    {
        $this->anmeldung('Paul');
        $this->get(route('freizeiten.liste', [$this->freizeit, 'teilnehmerliste', 'pdf']))
            ->assertOk()->assertHeader('Content-Type', 'application/pdf')
            ->assertHeader('Content-Disposition', 'attachment; filename="teilnehmerliste-testfreizeit-2027.pdf"');
        $this->get(route('freizeiten.liste', [$this->freizeit, 'unbekannt', 'pdf']))->assertNotFound();
        $this->get(route('freizeiten.liste', [$this->freizeit, 'teilnehmerliste', 'unbekannt']))->assertNotFound();
        $this->get(route('freizeiten.liste', [$this->freizeit, 'teilnehmerliste', 'vorschau']))->assertNotFound();
    }

    public function test_krankheiten_ohne_recht_nicht_ueber_die_route(): void
    {
        $this->anmelden('mitarbeiter');
        $this->get(route('freizeiten.liste', [$this->freizeit, 'krankheitenliste', 'pdf']))->assertNotFound();
    }

    public function test_herunterladen_ueber_die_aktion_und_protokoll(): void
    {
        $this->person('Lena')->update(['krankheiten' => 'Asthma']);
        $this->anmeldung('Lena');

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->id])
            ->callAction('listen', ['liste' => 'teilnehmerliste', 'format' => 'docx'])
            ->assertFileDownloaded('teilnehmerliste-testfreizeit-2027.docx');
        $this->assertSame(0, Protokolleintrag::query()->where('aktion', Protokolleintrag::AUSGEGEBEN)->count());

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->id])
            ->callAction('listen', ['liste' => 'krankheitenliste', 'format' => 'rohdaten'])
            ->assertFileDownloaded('krankheiten-testfreizeit-2027-rohdaten.xlsx');
        $eintrag = Protokolleintrag::query()->where('aktion', Protokolleintrag::AUSGEGEBEN)->sole();
        $this->assertSame(['freizeiten', $this->freizeit->id], [$eintrag->tabelle, $eintrag->datensatz_id]);
        $this->assertStringNotContainsString('Asthma', json_encode($eintrag->aenderungen));

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->id])
            ->callAction('listen', ['liste' => 'warteliste', 'format' => 'pdf'])
            ->assertFileDownloaded('warteliste-testfreizeit-2027.pdf');
    }

    public function test_krankheitenliste_ohne_recht_nicht_auswaehlbar(): void
    {
        $this->anmelden('mitarbeiter');
        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->id])
            ->callAction('listen', ['liste' => 'krankheitenliste', 'format' => 'pdf'])
            ->assertHasFormErrors(['liste']);
    }

    /** @return list<list<mixed>> */
    private function lesen(string $inhalt): array
    {
        $datei = tempnam(sys_get_temp_dir(), 'test').'.xlsx';
        file_put_contents($datei, $inhalt);
        $reader = new Reader;
        $reader->open($datei);
        $zeilen = [];
        foreach ($reader->getSheetIterator() as $blatt) {
            foreach ($blatt->getRowIterator() as $zeile) {
                $zeilen[] = array_map(fn ($w) => is_int($w) ? (string) $w : $w, $zeile->toArray());
            }
        }
        $reader->close();
        unlink($datei);

        return $zeilen;
    }

    private function wordtext(string $inhalt): string
    {
        $datei = tempnam(sys_get_temp_dir(), 'test');
        file_put_contents($datei, $inhalt);
        $zip = new \ZipArchive;
        $zip->open($datei);
        $text = strip_tags((string) $zip->getFromName('word/document.xml'));
        $zip->close();
        unlink($datei);

        return $text;
    }
}

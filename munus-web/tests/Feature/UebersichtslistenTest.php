<?php

namespace Tests\Feature;

use App\Filament\Pages\Listen;
use App\Listen\Ausgabe;
use App\Listen\BelegungAuswahl;
use App\Listen\TeilnehmerJeAuswahl;
use App\Listen\Uebersicht\BezahlteBetraege;
use App\Listen\Uebersicht\FreizeitenAnmeldestand;
use App\Listen\Uebersicht\Freizeitenuebersicht;
use App\Listen\Uebersicht\FreizeitmitarbeiterJahr;
use App\Listen\Uebersicht\JahresprogrammDetails;
use App\Listen\Uebersicht\JahresprogrammListe;
use App\Listen\Uebersicht\TeilnehmerlisteGlobal;
use App\Listen\Uebersicht\Uebersichtsliste;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Protokolleintrag;
use App\Models\Ressource;
use App\Models\Rolle;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Livewire\Livewire;
use Tests\TestCase;

class UebersichtslistenTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $sommer;

    private Freizeit $herbst;

    private Freizeit $vorjahr;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-12 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $this->sommer = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'art' => 1000, 'ort' => 'Musterstadt', 'beginn' => '2027-07-26 10:00',
            'ende' => '2027-08-06 16:00', 'preis' => 300, 'anzahlung' => 100, 'teilnehmer_max' => 20, 'alter_min' => 8, 'alter_max' => 12,
            'veroeffentlichung' => Freizeit::VEROEFFENTLICHUNG_JAHRESPROGRAMM, 'beschreibung' => 'Zwei Wochen Zeltlager', 'leitung' => 'Max Mustermann']);
        $this->herbst = Freizeit::query()->create(['titel' => 'Herbstschulung', 'art' => Freizeit::ART_SCHULUNG, 'beginn' => '2027-10-02 09:00',
            'ende' => '2027-10-03 16:00', 'preis' => 50, 'teilnehmer_max' => 10, 'geschlecht_egal' => false,
            'teilnehmer_max_maennlich' => 5, 'teilnehmer_max_weiblich' => 5]);
        $this->vorjahr = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'art' => 1000, 'beginn' => '2026-07-27 10:00',
            'ende' => '2026-08-07 16:00', 'preis' => 280]);
        $benutzer = Benutzer::factory()->create(['vorname' => 'Admin', 'nachname' => 'Munus']);
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function anmelden(Freizeit $freizeit, string $vorname, array $daten = []): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => $freizeit->id,
            'person_id' => Person::query()->where('vorname', $vorname)->value('id'), ...$daten]);
    }

    /** @return list<list<string>> */
    private function zellen(object $liste): array
    {
        return array_values(array_map(fn (array $z): array => $z['zellen'], array_filter(Ausgabe::zeilen($liste), fn (array $z): bool => isset($z['zellen']))));
    }

    public function test_anmeldestand_und_freizeitenliste(): void
    {
        $this->anmelden($this->sommer, 'Paul');
        $this->anmelden($this->sommer, 'Lena', ['warteliste' => true]);
        $this->anmelden($this->herbst, 'Lena');
        $this->anmelden($this->herbst, 'Max', ['status' => Anmeldung::STATUS_MITARBEITER]);

        $zeilen = $this->zellen(new FreizeitenAnmeldestand);
        $this->assertCount(3, $zeilen); // Vorjahr fehlt, dazu die Summe
        $this->assertSame([(string) $this->sommer->id, 'Sommerfreizeit', '20', '1', '1'], [$zeilen[0][0], $zeilen[0][1], $zeilen[0][5], $zeilen[0][6], $zeilen[0][11]]);
        $this->assertSame(['5', '0', '5', '1'], [$zeilen[1][7], $zeilen[1][8], $zeilen[1][9], $zeilen[1][10]]);
        $this->assertSame(['Gesamtsumme', '30', '2'], [$zeilen[2][1], $zeilen[2][5], $zeilen[2][6]]);

        $liste = new Freizeitenuebersicht(['jahr' => 2027, 'arten' => [Freizeit::ART_SCHULUNG]]);
        $zeilen = $this->zellen($liste);
        $this->assertSame(['Herbstschulung', 'Gesamtsumme'], array_column($zeilen, 1));
        $this->assertSame('50,00 €', $zeilen[0][7]);
        $this->assertStringContainsString('Jahr 2027', (string) $liste->untertitel());
        $this->assertCount(3, $this->zellen(new Freizeitenuebersicht(['jahr' => 2027])));
    }

    public function test_jahresprogramm(): void
    {
        $this->assertSame(['Sommerfreizeit', 'Gesamtsumme'], array_column($this->zellen(new JahresprogrammListe(['jahr' => 2027])), 1));
        $this->sommer->update(['status' => Freizeit::STATUS_ABGESAGT]);
        $this->assertSame([], $this->zellen(new JahresprogrammListe(['jahr' => 2027])));
        $this->sommer->update(['status' => 1, 'fruehbucherrabatt' => true, 'fruehbucherpreis' => 280, 'fruehbucherrabatt_bis' => '2027-01-31']);

        $details = (new JahresprogrammDetails(['jahr' => 2027]))->datensaetze();
        $this->assertCount(1, $details);
        $this->assertSame("300,00 €\nAnzahlung 100,00 €\nFrühbucher 280,00 € bis 31.01.2027", $details[0]['Preis']);
        $this->assertSame('8–12 Jahre', $details[0]['Alter']);
        $this->assertSame('Zwei Wochen Zeltlager', $details[0]['Beschreibung']);
    }

    public function test_mitarbeiter_eines_jahres_nach_aufgabe(): void
    {
        $this->anmelden($this->sommer, 'Max', ['status' => Anmeldung::STATUS_MITARBEITER, 'aufgaben' => [Anmeldung::AUFGABE_FREIZEITLEITER]]);
        $this->anmelden($this->herbst, 'Max', ['status' => Anmeldung::STATUS_MITARBEITER]);
        $this->anmelden($this->herbst, 'Erika', ['status' => Anmeldung::STATUS_MITARBEITER]);
        $this->anmelden($this->vorjahr, 'Erika', ['status' => Anmeldung::STATUS_MITARBEITER]);

        $zeilen = (new FreizeitmitarbeiterJahr(['jahr' => 2027]))->datensaetze();
        $this->assertSame(['Erika', 'Max', 'Max'], array_column($zeilen, 'Vorname'));
        $this->assertSame('Freizeitleiter', $zeilen[1]['Aufgaben']);
        $this->assertSame('max.mustermann@example.org', $zeilen[1]['E-Mail']);

        $leiter = new FreizeitmitarbeiterJahr(['jahr' => 2027, 'aufgaben' => [Anmeldung::AUFGABE_FREIZEITLEITER]]);
        $this->assertSame(['Max'], array_column($leiter->datensaetze(), 'Vorname'));
        $this->assertStringContainsString('Aufgaben: Freizeitleiter', (string) $leiter->untertitel());
    }

    public function test_teilnehmerliste_ueber_mehrere_freizeiten(): void
    {
        $this->anmelden($this->sommer, 'Paul');
        $this->anmelden($this->vorjahr, 'Paul');
        $this->anmelden($this->vorjahr, 'Lena', ['stornierung' => true]);
        $this->anmelden($this->herbst, 'Erika');

        $zeilen = (new TeilnehmerlisteGlobal(['titel' => 'sommer']))->datensaetze();
        $this->assertSame(['Mustermann, Paul'], array_column($zeilen, 'Name'));
        $this->assertSame('Sommerfreizeit 2026, Sommerfreizeit 2027', $zeilen[0]['Freizeiten']);
        $this->assertSame('Musterstraße 1', $zeilen[0]['Straße, Nr.']);

        $this->assertCount(1, (new TeilnehmerlisteGlobal(['titel' => 'som*zeit', 'von' => '2027-01-01']))->datensaetze());
        $this->assertSame([], (new TeilnehmerlisteGlobal(['titel' => 'so']))->datensaetze());
        $this->assertSame([], (new TeilnehmerlisteGlobal(['titel' => 'sommer', 'status' => Anmeldung::STATUS_MITARBEITER]))->datensaetze());
    }

    public function test_bezahlte_betraege_der_kommenden_freizeiten(): void
    {
        $paul = $this->anmelden($this->sommer, 'Paul');
        Buchung::query()->create(['datum' => '2026-12-12', 'betrag' => 120, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $paul->id]);
        $this->anmelden($this->sommer, 'Lena');
        $this->anmelden($this->vorjahr, 'Erika');

        $liste = new BezahlteBetraege;
        $zeilen = Ausgabe::zeilen($liste);
        $this->assertSame(['abschnitt' => 'Sommerfreizeit (26.07.–06.08.2027)'], $zeilen[0]);
        $this->assertSame(['Lena', '300,00 €', '0,00 €', '300,00 €', '100,00 €'], [$zeilen[1]['zellen'][2], $zeilen[1]['zellen'][4], $zeilen[1]['zellen'][6], $zeilen[1]['zellen'][7], $zeilen[1]['zellen'][8]]);
        $this->assertSame(['Paul', '120,00 €', '180,00 €', '0,00 €'], [$zeilen[2]['zellen'][2], $zeilen[2]['zellen'][6], $zeilen[2]['zellen'][7], $zeilen[2]['zellen'][8]]);
        $this->assertSame(['Summe', '600,00 €', '480,00 €'], [$zeilen[3]['zellen'][1], $zeilen[3]['zellen'][4], $zeilen[3]['zellen'][7]]);
        $this->assertCount(4, $zeilen);

        $mitarbeiter = Benutzer::factory()->create();
        $mitarbeiter->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->assertFalse(BezahlteBetraege::erlaubt($mitarbeiter));
        $this->assertArrayNotHasKey('bezahlte-betraege', Uebersichtsliste::auswahlliste($mitarbeiter)['Freizeiten']);
    }

    public function test_belegung_und_personen_je_auswahl(): void
    {
        $paul = $this->anmelden($this->sommer, 'Paul');
        $lena = $this->anmelden($this->sommer, 'Lena');
        $max = $this->anmelden($this->sommer, 'Max', ['status' => Anmeldung::STATUS_MITARBEITER]);
        $this->sommer->update(['gruppen' => true]);
        $gruppe = $this->sommer->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Adler', 'max_gesamt' => 6]);
        $workshops = $this->sommer->optionen()->create(['titel' => 'Workshop']);
        $kanu = $workshops->ressourcen()->create(['titel' => 'Kanu', 'max_gesamt' => 4, 'aufpreis' => 15, 'freizeit_id' => $this->sommer->id]);
        $tanz = $workshops->ressourcen()->create(['titel' => 'Tanz', 'freizeit_id' => $this->sommer->id]);
        $paul->ressourcen()->attach([$gruppe->id, $kanu->id]);
        $lena->ressourcen()->attach([$kanu->id]);
        $max->ressourcen()->attach([$tanz->id]);

        $zeilen = Ausgabe::zeilen(new BelegungAuswahl($this->sommer));
        $this->assertSame(['abschnitt' => 'Gruppen'], $zeilen[0]);
        $this->assertSame(['Adler', '6', '1', '5'], [$zeilen[1]['zellen'][1], $zeilen[1]['zellen'][3], $zeilen[1]['zellen'][6], $zeilen[1]['zellen'][9]]);
        $this->assertSame(['abschnitt' => 'Workshop'], $zeilen[3]);
        $this->assertSame(['Kanu', '15,00 €', '2', '2'], [$zeilen[4]['zellen'][1], $zeilen[4]['zellen'][2], $zeilen[4]['zellen'][6], $zeilen[4]['zellen'][9]]);
        $this->assertSame(['Summe', '3'], [$zeilen[6]['zellen'][1], $zeilen[6]['zellen'][6]]);

        $zeilen = Ausgabe::zeilen(new TeilnehmerJeAuswahl($this->sommer));
        $this->assertSame(['abschnitt' => 'Workshop: Kanu'], $zeilen[0]);
        $this->assertSame(['Lena', 'Paul'], [$zeilen[1]['zellen'][2], $zeilen[2]['zellen'][2]]);
        $this->assertSame('Adler', $zeilen[2]['zellen'][5]);
        $this->assertSame(['abschnitt' => 'Workshop: Tanz'], $zeilen[3]);
    }

    public function test_seite_und_alle_formate(): void
    {
        $this->anmelden($this->sommer, 'Paul');
        $this->anmelden($this->sommer, 'Max', ['status' => Anmeldung::STATUS_MITARBEITER]);
        foreach (Uebersichtsliste::ARTEN as $klasse) {
            $liste = new $klasse(['jahr' => 2027, 'titel' => 'Sommer']);
            $this->assertStringStartsWith('%PDF', Ausgabe::pdf($liste), $klasse);
            $this->assertStringStartsWith('PK', Ausgabe::excel($liste), $klasse);
            $this->assertStringStartsWith('PK', Ausgabe::word($liste), $klasse);
        }

        Livewire::test(Listen::class)
            ->fillForm(['liste' => 'freizeitenuebersicht', 'jahr' => 2027, 'format' => 'xlsx'])
            ->call('erstellen')
            ->assertFileDownloaded('freizeitenliste-eines-jahres-2027.xlsx');
        Livewire::test(Listen::class)
            ->fillForm(['liste' => 'teilnehmerliste-global', 'titel' => 'so', 'format' => 'pdf'])
            ->call('erstellen')
            ->assertHasFormErrors(['titel']);
        Livewire::test(Listen::class)
            ->fillForm(['liste' => 'teilnehmerliste-global', 'titel' => 'Sommer', 'format' => 'pdf'])
            ->call('erstellen')
            ->assertHasNoFormErrors();
        $eintrag = Protokolleintrag::query()->where('aktion', Protokolleintrag::AUSGEGEBEN)->sole();
        $this->assertSame('Teilnehmerliste über mehrere Freizeiten (PDF): Titel enthält „Sommer“', $eintrag->hinweis);

        $this->get(Listen::getUrl())->assertOk()->assertSee('Listen');
    }
}

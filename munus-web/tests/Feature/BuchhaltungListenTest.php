<?php

namespace Tests\Feature;

use App\Buchhaltung\Kostenrahmen;
use App\Filament\Buchhaltung\BuchungenRelationManager;
use App\Filament\Pages\BuchhaltungListen;
use App\Filament\Resources\Buchungskonten\Seiten\BuchungskontenVerwalten;
use App\Filament\Resources\Gemeinden\Seiten\GemeindeBearbeiten;
use App\Filament\Resources\Organisationen\Seiten\OrganisationBearbeiten;
use App\Listen\Ausgabe;
use App\Listen\Buchhaltung\Buchhaltungsliste;
use App\Listen\Buchhaltung\BuchungskontoBuchungen;
use App\Listen\Buchhaltung\BuchungslisteEuerFreizeit;
use App\Listen\Buchhaltung\Euer;
use App\Listen\Buchhaltung\EuerKostenrahmen;
use App\Listen\Buchhaltung\FehlendeBelege;
use App\Listen\Buchhaltung\Finanzkontenuebersicht;
use App\Listen\Buchhaltung\Finanzuebersicht;
use App\Listen\Buchhaltung\GeloeschteBuchungen;
use App\Listen\Buchhaltung\Jahreswechsel;
use App\Listen\Buchhaltung\MitarbeiterlisteBezahldaten;
use App\Listen\Buchhaltung\OffeneTeilnehmerbetraege;
use App\Listen\Buchhaltung\OffeneUmsaetze;
use App\Listen\Buchhaltung\SchlagworteUebersicht;
use App\Listen\Buchhaltung\TeilnehmerlisteBezahldaten;
use App\Listen\Buchhaltung\Umsatzliste;
use App\Listen\Freizeitliste;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungsjahr;
use App\Models\Buchungskategorie;
use App\Models\Buchungskonto;
use App\Models\Buchungsschlagwort;
use App\Models\Freizeit;
use App\Models\Gemeinde;
use App\Models\Konto;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\Rolle;
use App\Models\Umsatz;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class BuchhaltungListenTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    private Konto $bank;

    private int $porto;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $this->anmelden('kassierer');

        $this->freizeit = Freizeit::query()->create(['titel' => 'Testfreizeit', 'ort' => 'Musterstadt',
            'beginn' => '2026-07-01 10:00', 'ende' => '2026-07-10 16:00', 'preis' => 290, 'mitarbeiterpreis' => 60]);
        $lena = $this->anmeldung('Lena');
        $this->anmeldung('Paul', ['stornierung' => true]);
        $this->anmeldung('Erika', ['warteliste' => true]);
        $this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);

        $this->bank = Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'zusatz' => 'Girokonto', 'onlinebanking' => true]);
        Umsatz::query()->create(['konto_id' => $this->bank->id, 'buchungstag' => '2025-12-30', 'betrag' => 500, 'verwendungszweck' => 'Bestand']);
        $eingang = Umsatz::query()->create(['konto_id' => $this->bank->id, 'buchungstag' => '2026-06-01', 'betrag' => 100,
            'gegenkonto_name' => 'Lena Muster', 'verwendungszweck' => 'Testfreizeit']);
        Umsatz::query()->create(['konto_id' => $this->bank->id, 'buchungstag' => '2026-06-02', 'betrag' => -40, 'verwendungszweck' => 'Offen']);
        $porto = Umsatz::query()->create(['konto_id' => $this->bank->id, 'buchungstag' => '2026-12-31', 'betrag' => -12.5, 'verwendungszweck' => 'Briefmarken']);

        Buchung::query()->create(['umsatz_id' => $eingang->id, 'datum' => '2026-06-01', 'betrag' => 100,
            'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $lena->id, 'text' => 'Überweisung']);
        $this->porto = Buchungskonto::query()->where('titel', 'Portokosten')->value('id');
        Buchung::query()->create(['datum' => '2026-01-01', 'betrag' => -200, 'buchungsart_id' => Buchungsart::KOSTENRAHMEN,
            'buchungskonto_id' => $this->porto, 'text' => 'Kostenrahmen']);
        Buchung::query()->create(['umsatz_id' => $porto->id, 'datum' => '2027-01-02', 'betrag' => -12.5, 'buchungsart_id' => Buchungsart::AUSGABE,
            'buchungskonto_id' => $this->porto, 'text' => 'Briefmarken', 'belegnummer' => 'K-1']);
        Buchung::query()->create(['datum' => '2026-07-05', 'betrag' => -80, 'buchungsart_id' => Buchungsart::AUSGABE,
            'freizeit_id' => $this->freizeit->id, 'text' => 'Bastelmaterial', 'beleg_fehlt' => true,
            'buchungsschlagwort_id' => Buchungsschlagwort::query()->where('titel', 'Bastelmaterial aller Freizeiten')->value('id')]);
        Buchung::query()->create(['datum' => '2026-05-01', 'betrag' => -300, 'buchungsart_id' => 134,
            'freizeit_id' => $this->freizeit->id, 'text' => 'Busfahrt']);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function anmelden(string $rolle): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    private function anmeldung(string $vorname, array $daten = []): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id,
            'person_id' => Person::query()->where('vorname', $vorname)->value('id'), ...$daten]);
    }

    /** Zeile einer Liste, deren Feld den Wert hat. @return array<string, mixed>|null */
    private function zeile(array $datensaetze, string $feld, string $wert): ?array
    {
        foreach ($datensaetze as $z) {
            if (($z[$feld] ?? null) === $wert) {
                return $z;
            }
        }

        return null;
    }

    public function test_bezahldaten_der_teilnehmer_und_mitarbeiter(): void
    {
        $d = (new TeilnehmerlisteBezahldaten($this->freizeit))->datensaetze();
        $this->assertSame('Lena', $d[0]['Vorname']);
        $this->assertSame(['290,00 €', '100,00 €', '190,00 €'], [$d[0]['Fällige Gebühren'], $d[0]['Bezahlter Betrag'], $d[0]['Restbetrag']]);
        $this->assertNull($this->zeile($d, 'Vorname', 'Erika'), 'Warteliste fehlt');
        $this->assertSame('Stornierte Anmeldungen', $this->zeile($d, 'Vorname', 'Paul')['_abschnitt']);

        $m = (new MitarbeiterlisteBezahldaten($this->freizeit))->datensaetze();
        $this->assertSame('60,00 €', $this->zeile($m, 'Vorname', 'Max')['Restbetrag']);
    }

    public function test_finanzuebersicht_und_buchungsliste_der_freizeit(): void
    {
        $f = (new Finanzuebersicht($this->freizeit))->datensaetze();
        $this->assertNotNull($this->zeile($f, 'Text', 'Busfahrt'));
        $b = (new BuchungslisteEuerFreizeit($this->freizeit))->datensaetze();
        $this->assertSame('fehlt', $this->zeile($b, 'Text', 'Bastelmaterial')['Beleg']);
        $this->assertNull($this->zeile($b, 'Text', 'Busfahrt'), 'Planwerte gehören nicht in die EÜR');
    }

    public function test_freizeitlisten_der_buchhaltung_nur_mit_recht(): void
    {
        $this->assertArrayHasKey('Buchhaltung', Freizeitliste::auswahl(auth()->user()));
        $this->anmelden('mitarbeiter');
        $this->assertArrayNotHasKey('Buchhaltung', Freizeitliste::auswahl(auth()->user()));
    }

    public function test_euer_mit_konten_freizeiten_und_kostenrahmen(): void
    {
        $d = (new Euer(2026))->datensaetze();
        $freizeit = $this->zeile($d, 'Konto', '2026');
        $this->assertSame(['Freizeiten ohne Buchungskategorie', '100,00 €', '-80,00 €'], [$freizeit['_abschnitt'], $freizeit['Einnahmen'], $freizeit['Ausgaben']]);

        // In die Kategorien eingehängt: Einnahmen unter 80, Ausgaben unter 30, Nummer wie in Munus 1
        $this->assertSame(Freizeit::vorgabeKategorien(), [
            'buchungskategorie_einnahmen_id' => Buchungskategorie::query()->where('nummer', 80)->value('id'),
            'buchungskategorie_ausgaben_id' => Buchungskategorie::query()->where('nummer', 30)->value('id')]);
        $this->freizeit->update(Freizeit::vorgabeKategorien());
        $id = $this->freizeit->id;
        $d = (new Euer(2026))->datensaetze();
        $einnahmen = $this->zeile($d, 'Konto', '80 00-'.$id);
        $ausgaben = $this->zeile($d, 'Konto', '30 00-'.$id);
        $this->assertSame(['80 Freizeiten Einnahmen', '100,00 €', '0,00 €'], [$einnahmen['_abschnitt'], $einnahmen['Einnahmen'], $einnahmen['Ausgaben']]);
        $this->assertSame(['30 Freizeiten Ausgaben', '0,00 €', '-80,00 €'], [$ausgaben['_abschnitt'], $ausgaben['Einnahmen'], $ausgaben['Ausgaben']]);
        $this->assertNull($this->zeile($d, 'Konto', '2026'));
        $this->assertSame('100,00 €', $this->zeile($d, 'Bezeichnung', 'Summe Freizeiten Einnahmen')['Einnahmen']);
        $this->assertSame('20,00 €', $this->zeile($d, 'Bezeichnung', 'Ergebnis der EÜR 2026')['Saldo']);
        $this->assertSame('80 00-'.$id, $this->freizeit->refresh()->kontonummer(true));
        $this->assertNull($this->zeile($d, 'Konto', '4121'), 'Die Portobuchung liegt in 2027');

        $k = (new EuerKostenrahmen(2027))->datensaetze();
        $this->assertSame('-12,50 €', $this->zeile($k, 'Konto', '4121')['Ausgaben']);
        $this->assertNotNull($this->zeile($k, 'Bezeichnung', 'Ergebnis der EÜR 2027'));
        $k26 = (new EuerKostenrahmen(2026))->datensaetze();
        $this->assertSame('-200,00 €', $this->zeile($k26, 'Konto', '4121')['Kostenrahmen']);
    }

    public function test_listen_eines_jahres(): void
    {
        $konto = (new BuchungskontoBuchungen(2026, $this->porto))->datensaetze();
        $this->assertSame('Kostenrahmen', $konto[0]['Text']);

        $s = (new SchlagworteUebersicht(2026))->datensaetze();
        $this->assertSame([1, '-80,00 €'], [$s[0]['Buchungen'], $s[0]['Saldo']]);

        $u = (new Umsatzliste(2026, $this->bank->id))->datensaetze();
        $this->assertSame('500,00 €', $u[0]['Stand']);
        $this->assertSame('547,50 €', end($u)['Stand']);
        $this->assertSame('verbucht', $this->zeile($u, 'Verwendungszweck', 'Testfreizeit')['Verbucht']);

        $f = (new Finanzkontenuebersicht(2026))->datensaetze();
        $this->assertSame(['500,00 €', '100,00 €', '-52,50 €', '547,50 €', '-40,00 €'],
            array_values(array_intersect_key($f[0], array_flip(['Stand 01.01.', 'Eingänge', 'Ausgänge', 'Stand 31.12.', 'Nicht verbucht']))));
    }

    public function test_geloeschte_buchungen_aus_dem_protokoll(): void
    {
        Buchung::query()->where('text', 'Busfahrt')->firstOrFail()->delete();
        $d = (new GeloeschteBuchungen(2026))->datensaetze();
        $this->assertSame(['Busfahrt', '-300,00 €', '01.05.2026'], [$d[0]['Text'], $d[0]['Betrag'], $d[0]['Datum']]);
    }

    public function test_prueflisten(): void
    {
        $this->assertSame(['Offen'], array_column((new OffeneUmsaetze(2026))->datensaetze(), 'Verwendungszweck'));
        $this->assertSame(['Bastelmaterial'], array_column((new FehlendeBelege(2026))->datensaetze(), 'Text'));
        $offen = (new OffeneTeilnehmerbetraege(2026))->datensaetze();
        $this->assertSame('190,00 €', $this->zeile($offen, 'Vorname', 'Lena')['Offen']);
        $this->assertSame(['Briefmarken'], array_column((new Jahreswechsel(2026))->datensaetze(), 'Text'));
        $this->assertSame(['Briefmarken'], array_column((new Jahreswechsel(2027))->datensaetze(), 'Text'));
    }

    public function test_alle_listen_in_allen_formaten(): void
    {
        foreach ([TeilnehmerlisteBezahldaten::class, MitarbeiterlisteBezahldaten::class, Finanzuebersicht::class, BuchungslisteEuerFreizeit::class] as $klasse) {
            foreach (array_keys(Ausgabe::FORMATE) as $format) {
                $this->assertNotEmpty(Ausgabe::erzeugen(new $klasse($this->freizeit), $format)[0], $klasse.' '.$format);
            }
        }
        foreach (Buchhaltungsliste::ARTEN as $klasse) {
            $auswahl = $klasse::auswahlfeld() ? array_key_first($klasse::auswahlfeld()['optionen']) : null;
            foreach (array_keys(Ausgabe::FORMATE) as $format) {
                $this->assertNotEmpty(Ausgabe::erzeugen(new $klasse(2026, $auswahl), $format)[0], $klasse.' '.$format);
            }
        }
    }

    public function test_seite_listen_mit_download_und_recht(): void
    {
        Livewire::test(BuchhaltungListen::class)
            ->fillForm(['liste' => 'euer', 'jahr' => 2026, 'format' => 'xlsx'])
            ->call('erstellen')
            ->assertFileDownloaded('einnahmen-ueberschuss-rechnung-2026.xlsx');
        Livewire::test(BuchhaltungListen::class)
            ->fillForm(['liste' => 'umsatzliste', 'jahr' => 2026, 'format' => 'pdf'])
            ->call('erstellen')
            ->assertHasFormErrors(['auswahl']);

        $this->anmelden('mitarbeiter');
        $this->get(BuchhaltungListen::getUrl())->assertForbidden();
    }

    public function test_kostenrahmen_uebernehmen(): void
    {
        $kostenrahmen = fn (int $jahr): array => Buchung::query()->where('buchungsart_id', Buchungsart::KOSTENRAHMEN)
            ->whereYear('datum', $jahr)->get()->map(fn (Buchung $b): array => [$b->buchungskonto_id, (float) $b->betrag])->all();

        // Soll 2026 → 2027 über die Seite der Buchungskonten
        Livewire::test(BuchungskontenVerwalten::class)
            ->callAction('kostenrahmen', ['quelljahr' => 2026, 'zieljahr' => 2027, 'basis' => Kostenrahmen::SOLL])
            ->assertHasNoActionErrors()->assertNotified('Kostenrahmen 2027 für 1 Buchungskonten übernommen');
        $this->assertSame([[$this->porto, -200.0]], $kostenrahmen(2027));

        // Ist 2027 überschreibt den Kostenrahmen 2026 desselben Kontos
        $this->assertSame(1, Kostenrahmen::uebernehmen(2027, 2026, Kostenrahmen::IST));
        $this->assertSame([[$this->porto, -12.5]], $kostenrahmen(2026));

        // Ohne Werte im Quelljahr oder in ein abgeschlossenes Jahr: nichts
        Livewire::test(BuchungskontenVerwalten::class)
            ->callAction('kostenrahmen', ['quelljahr' => 2020, 'zieljahr' => 2027, 'basis' => Kostenrahmen::IST])
            ->assertNotified('Im Jahr 2020 gibt es keine Buchungen auf Buchungskonten, die sich übernehmen lassen.');
        Buchungsjahr::sperren(2025);
        $this->expectException(ValidationException::class);
        Kostenrahmen::uebernehmen(2026, 2025, Kostenrahmen::SOLL);
    }

    public function test_buchungen_an_gemeinde_und_organisation(): void
    {
        $gemeinde = Gemeinde::query()->create(['name' => 'Musterkirchengemeinde', 'ort' => 'Musterstadt']);
        $organisation = Organisation::query()->create(['name' => 'Musterstiftung']);
        $spende = Buchung::query()->create(['datum' => '2026-03-01', 'betrag' => -50, 'buchungsart_id' => Buchungsart::AUSGABE,
            'buchungskonto_id' => $this->porto, 'text' => 'Zuschuss', 'beleg_fehlt' => true, 'gemeinde_id' => $gemeinde->id]);

        Livewire::test(BuchungenRelationManager::class, ['ownerRecord' => $gemeinde, 'pageClass' => GemeindeBearbeiten::class])
            ->assertCanSeeTableRecords([$spende]);
        Livewire::test(BuchungenRelationManager::class, ['ownerRecord' => $organisation, 'pageClass' => OrganisationBearbeiten::class])
            ->assertCanNotSeeTableRecords([$spende])
            ->callAction(TestAction::make('create')->table(), ['zuordnung' => 'konto', 'datum' => '2026-04-01', 'betrag' => -20,
                'buchungsart_id' => Buchungsart::AUSGABE, 'buchungskonto_id' => $this->porto, 'text' => 'Porto', 'beleg_fehlt' => true])
            ->assertHasNoFormErrors();
        $this->assertSame([$organisation->id], Buchung::query()->where('text', 'Porto')->pluck('organisation_id')->all());
    }
}

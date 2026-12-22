<?php

namespace Tests\Feature;

use App\Buchhaltung\Teilnehmerkonto;
use App\Buchhaltung\Ueberweisung;
use App\Buchhaltung\Ueberweisungen;
use App\Filament\Kontaktdaten\KontenRelationManager;
use App\Filament\Pages\OffeneVorgaenge;
use App\Filament\Pages\Recherche;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Einstellung;
use App\Models\Freizeit;
use App\Models\Konto;
use App\Models\Person;
use App\Models\Rolle;
use App\Models\Verband;
use App\Stammdaten\Recherche as Suche;
use App\Versand\Druck;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use InvalidArgumentException;
use Livewire\Livewire;
use Tests\TestCase;

class RechercheUeberweisungTest extends TestCase
{
    use RefreshDatabase;

    private Benutzer $benutzer;

    private Konto $verbandskonto;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-12 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $verband = Verband::query()->create(['name' => 'Musterjugendverband e.V.']);
        Einstellung::setzen(Druck::EINSTELLUNG_ABSENDER, $verband->id);
        $this->verbandskonto = Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'iban' => 'DE89370400440532013000', 'bic' => 'COBADEFFXXX', 'bank' => 'Musterbank']);
        $verband->konten()->attach($this->verbandskonto);
        $this->benutzer = Benutzer::factory()->create(['vorname' => 'Admin', 'nachname' => 'Munus']);
        $this->benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($this->benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    /** @return list<string> */
    private function inhaber(string $art, array $angaben, bool $inaktuelle = false): array
    {
        return collect(Suche::suchen($art, $angaben, $inaktuelle))->pluck('inhaber')->unique()->sort()->values()->all();
    }

    public function test_recherche(): void
    {
        // Rufnummer mit Landesvorwahl, Leerzeichen und Strichen
        $this->assertSame(['Mustermann, Erika', 'Mustermann, Lena', 'Mustermann, Max', 'Mustermann, Paul'],
            $this->inhaber('rufnummer', ['begriff' => '+49 7777 / 12 34 56']));
        $this->assertSame(['Mustermann, Max'], $this->inhaber('rufnummer', ['begriff' => '0170-1234567']));
        $this->assertSame(['Mustermann, Erika'], $this->inhaber('rufnummer', ['begriff' => '7654321']));
        $this->assertSame('1701234', Suche::rufnummerNormalisiert('0049 170 1234'));
        $this->assertFalse(Suche::ausreichend('rufnummer', ['begriff' => '12']));

        // E-Mail-Adresse, auch für Gemeinden; ohne Beachtung der Groß- und Kleinschreibung
        $this->assertSame(['Mustermann, Erika', 'Mustermann, Max'], $this->inhaber('emailadresse', ['begriff' => 'MUSTERMANN@example']));
        $zeile = collect(Suche::suchen('emailadresse', ['begriff' => 'gemeinde1']))->first();
        $this->assertSame('Gemeinde', $zeile['typ']);
        $this->assertStringContainsString('/gemeinden/', (string) $zeile['url']);

        // Adresse: Straße abgekürzt, Hausnummer im Bereich
        $this->assertCount(4, $this->inhaber('adresse', ['strasse' => 'Musterstr.', 'hausnummer' => 1]));
        $this->assertSame(['Beispiel, Anna'], $this->inhaber('adresse', ['strasse' => 'Beispielweg', 'hausnummer' => 13]));
        $this->assertSame([], $this->inhaber('adresse', ['strasse' => 'Beispielweg', 'hausnummer' => 15]));

        // Nicht mehr aktuelle Zuordnungen nur auf Wunsch
        $this->assertSame([], $this->inhaber('adresse', ['strasse' => 'Alte Gasse']));
        $treffer = Suche::suchen('adresse', ['strasse' => 'Alte Gasse'], true);
        $this->assertSame(['Mustermann, Max', false], [$treffer[0]['inhaber'], $treffer[0]['zuordnung_aktuell']]);

        // Konto über IBAN (mit Leerzeichen) oder Kontoinhaber
        $this->assertSame(['Mustermann, Max'], $this->inhaber('konto', ['begriff' => 'de02 1203 0000']));
        $this->assertSame(['Musterjugendverband e.V.'], $this->inhaber('konto', ['begriff' => 'musterjugend']));
    }

    public function test_recherche_seite(): void
    {
        Livewire::test(Recherche::class)
            ->fillForm(['art' => 'rufnummer', 'begriff' => '12'])
            ->call('suchen')
            ->assertNotified('Bitte mehr angeben')
            ->assertSet('suche', null)
            ->fillForm(['art' => 'emailadresse', 'begriff' => 'erika.'])
            ->call('suchen')
            ->assertSee('erika.mustermann@example.org')
            ->assertSee('Mustermann, Erika')
            ->assertDontSee('Mustermann, Max');

        $mitarbeiter = Benutzer::factory()->create();
        $mitarbeiter->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($mitarbeiter);
        $this->assertTrue(Recherche::canAccess());
    }

    public function test_sepa_datei(): void
    {
        $xml = Ueberweisungen::sepa($this->verbandskonto, [
            new Ueberweisung('Jürgen Müller & Söhne', 'DE02 1203 0000 0000 2020 51', 'byladem1001', 12.5, 'Rückzahlung „Sommerfreizeit“'),
            new Ueberweisung('Erika Mustermann', 'DE02120300000000202051', null, 7.25, ''),
        ], Carbon::parse('2026-12-15'));

        $dom = new \DOMDocument;
        $dom->loadXML($xml);
        $x = new \DOMXPath($dom);
        $x->registerNamespace('p', Ueberweisungen::NAMENSRAUM);
        $wert = fn (string $pfad): string => (string) $x->evaluate("string({$pfad})");

        $this->assertSame('2', $wert('//p:GrpHdr/p:NbOfTxs'));
        $this->assertSame('19.75', $wert('//p:GrpHdr/p:CtrlSum'));
        $this->assertSame('2026-12-15', $wert('//p:ReqdExctnDt/p:Dt'));
        $this->assertSame('DE89370400440532013000', $wert('//p:DbtrAcct/p:Id/p:IBAN'));
        $this->assertSame('COBADEFFXXX', $wert('//p:DbtrAgt/p:FinInstnId/p:BICFI'));
        $this->assertSame('Juergen Mueller + Soehne', $wert('(//p:CdtTrfTxInf)[1]/p:Cdtr/p:Nm'));
        $this->assertSame('BYLADEM1001', $wert('(//p:CdtTrfTxInf)[1]/p:CdtrAgt/p:FinInstnId/p:BICFI'));
        $this->assertSame('12.50', $wert('(//p:CdtTrfTxInf)[1]/p:Amt/p:InstdAmt'));
        $this->assertSame('EUR', $wert('(//p:CdtTrfTxInf)[1]/p:Amt/p:InstdAmt/@Ccy'));
        $this->assertSame('Rueckzahlung Sommerfreizeit', $wert('(//p:CdtTrfTxInf)[1]/p:RmtInf/p:Ustrd'));
        $this->assertSame(0.0, $x->evaluate('count((//p:CdtTrfTxInf)[2]/p:RmtInf)'));
        $this->assertSame(0.0, $x->evaluate('count((//p:CdtTrfTxInf)[2]/p:CdtrAgt)'));

        $this->expectException(InvalidArgumentException::class);
        new Ueberweisung('Erika Mustermann', 'DE00120300000000202051', null, 5, 'falsche Prüfziffer');
    }

    public function test_rueckzahlungen(): void
    {
        $freizeit = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'titel_geschlecht' => 'die', 'art' => 1000, 'ort' => 'Musterstadt',
            'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00', 'preis' => 290, 'anzahlung' => 50]);
        $anmeldungen = [];
        foreach (['Max' => 300, 'Erika' => 320] as $vorname => $betrag) {
            $anmeldungen[$vorname] = $a = Anmeldung::query()->create(['freizeit_id' => $freizeit->id,
                'person_id' => Person::query()->where('vorname', $vorname)->value('id'), 'angemeldet_am' => '2026-11-20 12:00']);
            Buchung::query()->create(['datum' => '2026-12-01', 'betrag' => $betrag, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $a->id]);
        }
        $this->assertSame(-10.0, Teilnehmerkonto::offen($anmeldungen['Max']));

        [$ueberweisungen, $hinweise] = Ueberweisungen::rueckzahlungen(collect($anmeldungen));
        $this->assertCount(1, $ueberweisungen);
        $this->assertSame(['Max Mustermann', 'DE02120300000000202051', 10.0], [$ueberweisungen[0]->empfaenger, $ueberweisungen[0]->iban, $ueberweisungen[0]->betrag]);
        $this->assertStringStartsWith('Rückzahlung', $ueberweisungen[0]->verwendungszweck);
        $this->assertStringEndsWith(', Max Mustermann', $ueberweisungen[0]->verwendungszweck);
        $this->assertSame(['Mustermann, Erika: kein aktuelles Konto mit gültiger IBAN'], $hinweise);

        Livewire::withQueryParams(['activeTab' => 'rueckzahlungen'])->test(OffeneVorgaenge::class)
            ->assertCanSeeTableRecords(array_values($anmeldungen))
            ->selectTableRecords([$anmeldungen['Max']->id, $anmeldungen['Erika']->id])
            ->callAction(TestAction::make('rueckzahlungUeberweisen')->table()->bulk(),
                ['ausgabe' => 'sepa', 'absender' => $this->verbandskonto->id, 'ausfuehrung' => '2026-12-14', 'zweck' => 'Rückzahlung {Teilnehmer}'])
            ->assertHasNoActionErrors()
            ->assertFileDownloaded('rueckzahlungen-2026-12-12.xml')
            ->assertNotified('1 Anmeldungen übersprungen');

        Livewire::withQueryParams(['activeTab' => 'rueckzahlungen'])->test(OffeneVorgaenge::class)
            ->selectTableRecords([$anmeldungen['Max']->id])
            ->callAction(TestAction::make('rueckzahlungUeberweisen')->table()->bulk(), ['ausgabe' => 'girocode', 'zweck' => 'Rückzahlung'])
            ->assertHasNoActionErrors()
            ->assertFileDownloaded('rueckzahlungen-2026-12-12.pdf');
    }

    public function test_ueberweisung_an_konto(): void
    {
        $max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $konto = $max->konten()->firstOrFail();

        Livewire::test(KontenRelationManager::class, ['ownerRecord' => $max, 'pageClass' => PersonBearbeiten::class])
            ->assertActionVisible(TestAction::make('ueberweisung')->table($konto))
            ->callAction(TestAction::make('ueberweisung')->table($konto),
                ['empfaenger' => 'Max Mustermann', 'betrag' => '25,5', 'zweck' => 'Auslagen', 'ausgabe' => 'sepa', 'absender' => $this->verbandskonto->id, 'ausfuehrung' => '2026-12-12'])
            ->assertHasActionErrors(['betrag']);
        Livewire::test(KontenRelationManager::class, ['ownerRecord' => $max, 'pageClass' => PersonBearbeiten::class])
            ->callAction(TestAction::make('ueberweisung')->table($konto),
                ['empfaenger' => 'Max Mustermann', 'betrag' => '25.50', 'zweck' => 'Auslagen', 'ausgabe' => 'sepa', 'absender' => $this->verbandskonto->id, 'ausfuehrung' => '2026-12-12'])
            ->assertHasNoActionErrors()
            ->assertFileDownloaded('ueberweisung-2026-12-12.xml');

        // Ohne Buchhaltungsrecht keine Überweisung
        $mitarbeiter = Benutzer::factory()->create();
        $mitarbeiter->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($mitarbeiter);
        Livewire::test(KontenRelationManager::class, ['ownerRecord' => $max, 'pageClass' => PersonBearbeiten::class])
            ->assertActionHidden(TestAction::make('ueberweisung')->table($konto));
    }
}

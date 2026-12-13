<?php

namespace Tests\Feature;

use App\Buchhaltung\Kontoauszug;
use App\Filament\Resources\Umsaetze\Seiten\UmsaetzeListe;
use App\Filament\Widgets\EinrichtungBuchhaltung;
use App\Listen\Buchhaltung\Finanzkontenuebersicht;
use App\Listen\Buchhaltung\OffeneUmsaetze;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungskonto;
use App\Models\Konto;
use App\Models\Rolle;
use App\Models\Umsatz;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class AnfangsbestandTest extends TestCase
{
    use RefreshDatabase;

    private Konto $bank;

    private Konto $kasse;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $this->bank = Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'iban' => 'DE89 3704 0044 0532 0130 00', 'onlinebanking' => true]);
        $this->kasse = Konto::query()->create(['zusatz' => 'Handkasse', 'barkonto' => true]);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'kassierer')->firstOrFail());
        $this->actingAs($benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function umsatz(Konto $konto, string $tag, float $betrag): Umsatz
    {
        return Umsatz::query()->create(['konto_id' => $konto->id, 'buchungstag' => $tag, 'betrag' => $betrag, 'verwendungszweck' => 'Test']);
    }

    private function fehler(callable $aktion, string $text): void
    {
        try {
            $aktion();
            $this->fail('Erwartete Ablehnung: '.$text);
        } catch (ValidationException $e) {
            $this->assertStringContainsString($text, implode(' ', $e->validator->errors()->all()));
        }
    }

    public function test_anfangsbestand_zaehlt_im_kassenstand_aber_nicht_als_umsatz(): void
    {
        Umsatz::anfangsbestandErfassen($this->bank->id, '2026-01-01', 500);
        $this->umsatz($this->bank, '2026-03-01', 100);
        $this->umsatz($this->bank, '2026-04-01', -40);

        $anfang = Umsatz::anfangsbestandVon($this->bank->id);
        $this->assertSame('anfangsbestand', $anfang->stand());
        $this->assertSame(0.0, $anfang->restbetrag());
        $this->assertSame(560.0, Umsatz::kassenstand($this->bank));

        $f = (new Finanzkontenuebersicht(2026))->datensaetze();
        $this->assertSame(['500,00 €', '100,00 €', '-40,00 €', '560,00 €', '60,00 €'],
            array_values(array_intersect_key($f[0], array_flip(['Stand 01.01.', 'Eingänge', 'Ausgänge', 'Stand 31.12.', 'Nicht verbucht']))));
        $this->assertNotContains('Anfangsbestand', array_column((new OffeneUmsaetze(2026))->datensaetze(), 'Verwendungszweck'));

        // Im Folgejahr steckt der Anfangsbestand im Stand zum 01.01.
        $this->assertSame('560,00 €', (new Finanzkontenuebersicht(2027))->datensaetze()[0]['Stand 01.01.']);
    }

    public function test_regeln_fuer_den_anfangsbestand(): void
    {
        Umsatz::anfangsbestandErfassen($this->bank->id, '2026-02-01', 500);
        $this->fehler(fn () => Umsatz::anfangsbestandErfassen($this->bank->id, '2026-02-01', 10), 'schon ein Anfangsbestand');
        $this->fehler(fn () => $this->umsatz($this->bank, '2026-01-15', 10), 'vor dem Anfangsbestand');

        // Solange keine weiteren Umsätze da sind, lässt er sich ändern
        $anfang = Umsatz::anfangsbestandVon($this->bank->id);
        $anfang->update(['betrag' => 520]);
        $this->assertSame(520.0, (float) $anfang->fresh()->betrag);

        $normal = $this->umsatz($this->bank, '2026-02-01', 10);
        $this->fehler(fn () => $anfang->update(['betrag' => 530]), 'schon Umsätze');
        $this->fehler(fn () => $anfang->delete(), 'nicht löschen');
        $this->fehler(fn () => $normal->forceFill(['anfangsbestand' => true])->save(), 'nachträglich');

        // Ein Betrag von 0 ist nur beim Anfangsbestand zulässig
        Umsatz::anfangsbestandErfassen($this->kasse->id, '2026-01-01', 0);
        $this->assertSame(0.0, Umsatz::kassenstand($this->kasse));
    }

    public function test_anfangsbestand_wird_nicht_verbucht(): void
    {
        $anfang = Umsatz::anfangsbestandErfassen($this->bank->id, '2026-01-01', 500);
        $this->fehler(fn () => Buchung::query()->create(['umsatz_id' => $anfang->id, 'datum' => '2026-01-01', 'betrag' => 500,
            'text' => 'Test', 'buchungsart_id' => Buchungsart::query()->value('id'), 'buchungskonto_id' => Buchungskonto::query()->value('id')]),
            'Ein Anfangsbestand wird nicht verbucht.');
    }

    public function test_anfangssaldo_aus_dem_kontoauszug(): void
    {
        $xml = str_replace(['ANMELDUNG', '<Acct><Id><IBAN>DE89370400440532013000</IBAN></Id></Acct>'], ['0',
            '<Acct><Id><IBAN>DE89370400440532013000</IBAN></Id></Acct>'
            .'<Bal><Tp><CdOrPrtry><Cd>OPBD</Cd></CdOrPrtry></Tp><Amt Ccy="EUR">1250.00</Amt><CdtDbtInd>CRDT</CdtDbtInd><Dt><Dt>2026-12-01</Dt></Dt></Bal>'
            .'<Bal><Tp><CdOrPrtry><Cd>CLBD</Cd></CdOrPrtry></Tp><Amt Ccy="EUR">9999.00</Amt><CdtDbtInd>CRDT</CdtDbtInd><Dt><Dt>2026-12-06</Dt></Dt></Bal>',
        ], (string) file_get_contents(base_path('tests/Dateien/camt053_muster.xml')));

        $einlesen = (new Kontoauszug)->xml($xml);
        $anfang = Umsatz::anfangsbestandVon($this->bank->id);
        $this->assertNotNull($anfang);
        $this->assertSame([1250.0, '2026-12-01'], [(float) $anfang->betrag, $anfang->buchungstag->toDateString()]);
        $this->assertTrue($anfang->importiert);
        $this->assertStringContainsString('Anfangsbestand', implode(' ', $einlesen->hinweise));
        $this->assertSame(4, $einlesen->eingelesen);

        // Beim zweiten Einlesen hat das Konto schon Umsätze: kein weiterer Anfangsbestand
        (new Kontoauszug)->xml($xml);
        $this->assertSame(1, Umsatz::query()->where('anfangsbestand', true)->count());
    }

    public function test_einrichtungskasten_und_aktion(): void
    {
        $texte = fn (): string => implode(' ', array_column(EinrichtungBuchhaltung::offen(), 0));
        $this->assertStringContainsString('Anfangsbestand erfassen: Handkasse', $texte());
        $this->assertSame([$this->bank->id, $this->kasse->id], array_keys(UmsaetzeListe::kontenOhneAnfangsbestand()));

        Livewire::test(UmsaetzeListe::class)
            ->callAction('anfangsbestand', ['konto_id' => $this->kasse->id, 'buchungstag' => '2026-11-02', 'betrag' => 200])
            ->assertHasNoActionErrors();
        $this->assertSame(200.0, (float) Umsatz::anfangsbestandVon($this->kasse->id)->betrag);
        $this->assertStringNotContainsString('Handkasse', $texte());
        $this->assertSame([$this->bank->id], array_keys(UmsaetzeListe::kontenOhneAnfangsbestand()));

        $this->umsatz($this->bank, '2026-12-01', 10);
        $this->assertStringNotContainsString('Anfangsbestand erfassen', $texte());
    }
}

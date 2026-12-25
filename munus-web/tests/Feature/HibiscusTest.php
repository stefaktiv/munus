<?php

namespace Tests\Feature;

use App\Buchhaltung\Hibiscus;
use App\Filament\Pages\Einstellungen;
use App\Filament\Resources\Umsaetze\Seiten\UmsaetzeListe;
use App\Models\Benutzer;
use App\Models\Konto;
use App\Models\Rolle;
use App\Models\Umsatz;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Umsätze direkt aus Hibiscus. Die Tabellen konto und umsatz von Hibiscus werden in der
 * Testdatenbank mit eigenem Präfix nachgebaut (nur die Spalten, die Munus liest).
 */
class HibiscusTest extends TestCase
{
    use RefreshDatabase;

    private const IBAN = 'DE89370400440532013000';

    private Konto $bank;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        config(['database.connections.hibiscus' => [...config('database.connections.'.config('database.default')), 'prefix' => 'hibtest_']]);
        DB::purge('hibiscus');
        $this->tabellenEntfernen();
        Schema::connection('hibiscus')->create('konto', function (Blueprint $t) {
            $t->id();
            $t->string('iban', 40)->nullable();
        });
        Schema::connection('hibiscus')->create('umsatz', function (Blueprint $t) {
            $t->id();
            $t->unsignedBigInteger('konto_id');
            $t->string('empfaenger_konto', 40)->nullable();
            $t->string('empfaenger_blz', 15)->nullable();
            $t->string('empfaenger_name', 255)->nullable();
            $t->string('empfaenger_name2', 255)->nullable();
            $t->decimal('betrag', 16, 2);
            $t->string('zweck', 255)->nullable();
            $t->string('zweck2', 255)->nullable();
            $t->text('zweck3')->nullable();
            $t->date('datum');
            $t->date('valuta')->nullable();
            $t->decimal('saldo', 16, 2)->nullable();
            $t->string('endtoendid', 100)->nullable();
            $t->integer('flags')->nullable();
        });
        $this->bank = Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'iban' => 'DE89 3704 0044 0532 0130 00', 'onlinebanking' => true]);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'kassierer')->firstOrFail());
        $this->actingAs($benutzer);
    }

    protected function tearDown(): void
    {
        $this->tabellenEntfernen();
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function tabellenEntfernen(): void
    {
        Schema::connection('hibiscus')->dropIfExists('umsatz');
        Schema::connection('hibiscus')->dropIfExists('konto');
    }

    /** @param  array<string, mixed>  $daten */
    private function hibiscusUmsatz(int $konto, string $datum, float $betrag, float $saldo, array $daten = []): int
    {
        return (int) DB::connection('hibiscus')->table('umsatz')->insertGetId(['konto_id' => $konto, 'datum' => $datum, 'valuta' => $datum,
            'betrag' => $betrag, 'saldo' => $saldo, ...$daten]);
    }

    public function test_umsaetze_werden_geholt_und_nicht_doppelt(): void
    {
        $konto = (int) DB::connection('hibiscus')->table('konto')->insertGetId(['iban' => self::IBAN]);
        $fremd = (int) DB::connection('hibiscus')->table('konto')->insertGetId(['iban' => 'DE02120300000000202051']);
        $this->hibiscusUmsatz($konto, '2026-12-01', 150, 1150, ['empfaenger_name' => 'Max Mustermann', 'empfaenger_konto' => 'DE02 1203 0000 0000 2020 51',
            'empfaenger_blz' => 'BYLADEM1001', 'zweck' => 'EREF+123 SVWZ+Anmeldung 17 Freizeit', 'zweck2' => ' Max IBAN: DE021203', 'endtoendid' => 'E2E-1']);
        $this->hibiscusUmsatz($konto, '2026-12-02', -40, 1110, ['empfaenger_name' => 'Musterbus', 'zweck' => "Rechnung\n4711"]);
        $this->hibiscusUmsatz($konto, '2026-12-03', 99, 1209, ['flags' => 2]);
        $this->hibiscusUmsatz($fremd, '2026-12-03', 5, 5);

        $abruf = (new Hibiscus)->abholen();
        $this->assertSame(2, $abruf->eingelesen);
        $this->assertStringContainsString('DE02 1203 0000 0000 2020 51', implode(' ', $abruf->hinweise));

        $anfang = Umsatz::anfangsbestandVon($this->bank->id);
        $this->assertSame(1000.0, (float) $anfang->betrag);
        $this->assertSame('2026-12-01', $anfang->buchungstag->toDateString());

        $erster = Umsatz::query()->where('konto_id', $this->bank->id)->where('anfangsbestand', false)->orderBy('id')->firstOrFail();
        $this->assertTrue($erster->importiert);
        $this->assertSame('Anmeldung 17 Freizeit Max', $erster->verwendungszweck);
        $this->assertSame('DE02120300000000202051', $erster->gegenkonto_iban);
        $this->assertSame('BYLADEM1001', $erster->gegenkonto_bic);
        $this->assertSame('E2E-1', $erster->referenz);
        $this->assertSame(1150.0, (float) $erster->kontostand);
        $this->assertSame('Rechnung4711', Umsatz::query()->where('betrag', -40)->value('verwendungszweck'));

        // zweiter Abruf: nur Neues
        $this->hibiscusUmsatz($konto, '2026-12-04', 10, 1120);
        $zweiter = (new Hibiscus)->abholen();
        $this->assertSame(1, $zweiter->eingelesen);
        $this->assertSame(4, Umsatz::query()->where('konto_id', $this->bank->id)->count());
        $this->assertSame(1120.0, Umsatz::kassenstand($this->bank));
    }

    public function test_nach_kontoauszug_nur_spaetere_umsaetze(): void
    {
        $konto = (int) DB::connection('hibiscus')->table('konto')->insertGetId(['iban' => self::IBAN]);
        (new Umsatz(['konto_id' => $this->bank->id, 'buchungstag' => '2026-12-02', 'betrag' => 20]))->alsImportiert('camt-1')->save();
        $this->hibiscusUmsatz($konto, '2026-12-02', 20, 20);
        $this->hibiscusUmsatz($konto, '2026-12-05', 30, 50);

        $abruf = (new Hibiscus)->abholen();
        $this->assertSame(1, $abruf->eingelesen);
        $this->assertSame(1, $abruf->doppelt);
        $this->assertSame([20.0, 30.0], Umsatz::query()->where('konto_id', $this->bank->id)->orderBy('id')->pluck('betrag')->map(fn ($b) => (float) $b)->all());
    }

    public function test_zweck_bereinigen(): void
    {
        $this->assertSame('Beitrag 2026', Hibiscus::zweckBereinigen("KREF+1 SVWZ+Beitrag\n 2026 ABWA+Musterfrau"));
        $this->assertSame('Spende', Hibiscus::zweckBereinigen('Spende EREF: 99'));
        $this->assertSame('IBAN: DE02', Hibiscus::zweckBereinigen('IBAN: DE02'));
    }

    public function test_knopf_und_einstellungen(): void
    {
        DB::connection('hibiscus')->table('konto')->insert(['iban' => self::IBAN]);
        Livewire::test(UmsaetzeListe::class)->assertActionVisible('hibiscus')->callAction('hibiscus')->assertNotified('Umsätze aus Hibiscus');

        $verwaltung = Benutzer::factory()->create();
        $verwaltung->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($verwaltung);
        Livewire::test(Einstellungen::class)->assertSee('Angebunden')
            ->callAction(TestAction::make('hibiscusPruefen')->schemaComponent('hibiscusknoepfe', 'form'))
            ->assertNotified();

        config(['database.connections.hibiscus.database' => null]);
        Livewire::test(Einstellungen::class)->assertSee('Nicht angebunden');
        $this->assertFalse(Hibiscus::eingerichtet());
    }
}

<?php

namespace Tests\Feature;

use App\Buchhaltung\Kontenrahmenvorlage;
use App\Filament\Resources\Buchungskategorien\Seiten\BuchungskategorienVerwalten;
use App\Filament\Widgets\EinrichtungBuchhaltung;
use App\Listen\Buchhaltung\AusserhalbEuer;
use App\Listen\Buchhaltung\Euer;
use App\Listen\Buchhaltung\EuerEinzelposten;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungskategorie;
use App\Models\Buchungskonto;
use App\Models\Rolle;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class KontenrahmenvorlageTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed(MusterStammdatenSeeder::class);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'kassierer')->firstOrFail());
        $this->actingAs($benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function konto(string $nummer): Buchungskonto
    {
        return Buchungskonto::query()->with('kategorie')->get()->first(fn (Buchungskonto $k): bool => $k->kontonummer() === $nummer);
    }

    public function test_vorlage_wird_einmal_uebernommen(): void
    {
        $this->assertStringContainsString('Kontenrahmen anlegen', implode(' ', array_column(EinrichtungBuchhaltung::offen(), 0)));

        Livewire::test(BuchungskategorienVerwalten::class)->assertActionVisible('vorlage')
            ->callAction('vorlage')->assertHasNoActionErrors();

        $this->assertSame(count(Kontenrahmenvorlage::KATEGORIEN), Buchungskategorie::query()->count());
        $this->assertSame(array_sum(array_map(fn (array $k): int => count($k[2]), Kontenrahmenvorlage::KATEGORIEN)), Buchungskonto::query()->count());
        $this->assertSame('Porto', $this->konto('4121')->titel);
        $this->assertTrue(Buchungskategorie::query()->where('nummer', 30)->value('freizeiten'));
        $this->assertSame(['9999'], Buchungskonto::query()->where('ausserhalb_euer', true)->with('kategorie')->get()->map->kontonummer()->all());
        $this->assertSame(0, Buchungskategorie::query()->where('ausserhalb_euer', true)->count());
        $this->assertStringNotContainsString('Kontenrahmen anlegen', implode(' ', array_column(EinrichtungBuchhaltung::offen(), 0)));

        Livewire::test(BuchungskategorienVerwalten::class)->assertActionHidden('vorlage');
        $this->expectException(ValidationException::class);
        Kontenrahmenvorlage::uebernehmen();
    }

    public function test_konto_99_liegt_wie_in_munus_1_ausserhalb_der_euer(): void
    {
        Kontenrahmenvorlage::uebernehmen();
        $buchen = fn (string $konto, float $betrag, string $text) => Buchung::query()->create(['datum' => '2026-03-01', 'betrag' => $betrag,
            'buchungsart_id' => Buchungsart::AUSGABE, 'buchungskonto_id' => $this->konto($konto)->id, 'text' => $text]);
        $buchen('4121', -10, 'Briefmarken');
        $buchen('9999', -50, 'Extern');
        $buchen('9998', -20, 'Doppelt');

        $euer = array_column((new Euer(2026))->datensaetze(), 'Bezeichnung');
        $this->assertContains('Porto', $euer);
        $this->assertContains('Ausgleich doppelter Umsätze', $euer);
        $this->assertNotContains('Externes Buchungskonto', $euer);
        $this->assertSame(['Briefmarken', 'Doppelt'], collect((new EuerEinzelposten(2026))->datensaetze())->pluck('Text')->filter()->sort()->values()->all());

        $aussen = (new AusserhalbEuer(2026))->datensaetze();
        $this->assertSame(['Externes Buchungskonto', 'Summe Externe Buchungskategorie', 'Summe außerhalb der EÜR 2026'], array_column($aussen, 'Bezeichnung'));
        $this->assertSame('-50,00 €', end($aussen)['Saldo']);

        // Das Merkmal der Kategorie gilt weiter für alle ihre Konten
        Buchungskategorie::query()->where('nummer', 99)->update(['ausserhalb_euer' => true]);
        $this->assertNotContains('Ausgleich doppelter Umsätze', array_column((new Euer(2026))->datensaetze(), 'Bezeichnung'));
        $this->assertCount(2, array_filter(array_column((new AusserhalbEuer(2026))->datensaetze(), 'Konto')));
    }
}

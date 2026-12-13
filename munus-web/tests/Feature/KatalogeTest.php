<?php

namespace Tests\Feature;

use App\Filament\Resources\Kataloge\Beziehungen\WerteRelationManager;
use App\Filament\Resources\Kataloge\Seiten\KatalogBearbeiten;
use App\Models\Benutzer;
use App\Models\Katalog;
use App\Models\Katalogwert;
use App\Models\Rolle;
use Filament\Actions\DeleteAction;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class KatalogeTest extends TestCase
{
    use RefreshDatabase;

    private function anmelden(string $rolle = 'verwaltung'): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    private function katalog(int $nummer): Katalog
    {
        return Katalog::query()->where('wert', $nummer)->firstOrFail();
    }

    public function test_grunddaten_aus_munus1_sind_vorhanden(): void
    {
        $this->assertSame(47, Katalog::query()->count()); // 1 bis 46 ohne 20 und 21, dazu 47 bis 49
        $this->assertSame(['Jugendverband', 'Erwachsenenverband'], $this->katalog(42)->werte()->orderBy('wert')->pluck('klartext')->all());
        $this->assertSame(4, $this->katalog(37)->werte()->count());
        $this->assertSame('Mitarbeiter', Katalogwert::klartext(3, 300));
        $this->assertTrue(Katalogwert::query()->where('katalog', 7)->where('kuerzel', 'V')->count() > 1);
    }

    public function test_auswahl_zeigt_nur_aktuelle_werte(): void
    {
        $wert = Katalogwert::query()->where('katalog', 42)->where('wert', 20)->first();
        $wert->update(['inaktuell' => true]);

        $this->assertSame([10 => 'Jugendverband'], Katalogwert::auswahl(42));
        $this->assertSame([20 => 'Erwachsenenverband', 10 => 'Jugendverband'], Katalogwert::auswahl(42, 20));
    }

    public function test_katalogverwaltung_nur_mit_recht(): void
    {
        $this->anmelden('mitarbeiter');
        $this->get('/kataloge')->assertForbidden();

        $this->flushSession();
        $this->anmelden();
        $this->get('/kataloge')->assertOk()->assertSee('Art des Verbands')->assertDontSee('Rolle</');
        $this->get('/kataloge/'.$this->katalog(42)->id)->assertOk();
        $this->get('/kataloge')->assertSee('Wird unter „Rechte“ gepflegt.', false);
        $this->get('/kataloge/'.$this->katalog(47)->id)->assertRedirect('/rechte');
        $this->get('/kataloge/'.$this->katalog(1)->id)->assertNotFound();
    }

    public function test_wert_anlegen_mit_naechster_nummer_und_eindeutiger_nummer(): void
    {
        $this->anmelden();
        $katalog = $this->katalog(42);

        Livewire::test(WerteRelationManager::class, ['ownerRecord' => $katalog, 'pageClass' => KatalogBearbeiten::class])
            ->callAction(TestAction::make('create')->table(), ['klartext' => 'Fachverband'])
            ->assertHasNoFormErrors();

        $this->assertSame('Fachverband', Katalogwert::klartext(42, 21));

        Livewire::test(WerteRelationManager::class, ['ownerRecord' => $katalog, 'pageClass' => KatalogBearbeiten::class])
            ->callAction(TestAction::make('create')->table(), ['wert' => 10, 'klartext' => 'Doppelt'])
            ->assertHasFormErrors(['wert' => 'unique']);
    }

    public function test_feste_werte_lassen_sich_nicht_loeschen(): void
    {
        $this->anmelden();
        $fest = Katalogwert::query()->where('katalog', 2)->where('wert', 1000)->first();
        $frei = Katalogwert::query()->where('katalog', 42)->where('wert', 20)->first();
        $this->assertTrue($fest->nicht_loeschbar);

        Livewire::test(WerteRelationManager::class, ['ownerRecord' => $this->katalog(2), 'pageClass' => KatalogBearbeiten::class])
            ->assertActionHidden(TestAction::make(DeleteAction::class)->table($fest));

        Livewire::test(WerteRelationManager::class, ['ownerRecord' => $this->katalog(42), 'pageClass' => KatalogBearbeiten::class])
            ->callAction(TestAction::make(DeleteAction::class)->table($frei));
        $this->assertModelMissing($frei);
    }

    public function test_verwendete_werte_lassen_sich_nicht_loeschen(): void
    {
        $this->anmelden();
        config(['munus.katalogverwendung.42' => [['katalogwerte', 'wert']]]);
        $wert = Katalogwert::query()->where('katalog', 42)->where('wert', 20)->first();

        $this->assertTrue($wert->wirdVerwendet());
        Livewire::test(WerteRelationManager::class, ['ownerRecord' => $this->katalog(42), 'pageClass' => KatalogBearbeiten::class])
            ->callAction(TestAction::make(DeleteAction::class)->table($wert));
        $this->assertModelExists($wert);
    }
}

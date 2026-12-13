<?php

namespace Tests\Feature;

use App\Models\Benutzer;
use App\Models\Gemeinde;
use App\Models\PersonBeziehung;
use App\Models\PersonGemeinde;
use App\Models\Rolle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class MusterdatenTest extends TestCase
{
    use RefreshDatabase;

    public function test_musterdaten_werden_in_produktion_verweigert(): void
    {
        $this->app['env'] = 'production';

        $this->artisan('munus:musterdaten', ['--force' => true])->assertFailed();
    }

    public function test_nur_wenn_leer_laesst_vorhandene_daten_unberuehrt(): void
    {
        Benutzer::factory()->create(['emailadresse' => 'eigener@example.org'])
            ->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->first());

        $this->artisan('munus:musterdaten', ['--nur-wenn-leer' => true])->assertSuccessful();

        $this->assertSame(1, Benutzer::query()->count());
    }

    public function test_nur_wenn_leer_ergaenzt_musterbenutzer_wenn_niemand_verwalten_darf(): void
    {
        Benutzer::factory()->create(['emailadresse' => 'eigener@example.org']);

        $this->artisan('munus:musterdaten', ['--nur-wenn-leer' => true])->assertSuccessful();

        $this->assertSame(3, Benutzer::query()->count());
        $this->assertTrue(Benutzer::query()->where('emailadresse', 'admin@example.org')->first()->darf('benutzer.verwalten'));
    }

    public function test_nur_wenn_leer_fuellt_eine_leere_datenbank(): void
    {
        $this->artisan('munus:musterdaten', ['--nur-wenn-leer' => true])->assertSuccessful();

        $this->assertSame(2, Benutzer::query()->count());
        $this->assertSame(6, Gemeinde::query()->count());
        $this->assertSame(14, PersonBeziehung::query()->count());
        $this->assertSame(6, PersonGemeinde::query()->count());

        // Beim zweiten Mal kommt nichts doppelt dazu
        $this->artisan('munus:musterdaten', ['--nur-wenn-leer' => true])->assertSuccessful();
        $this->assertSame(14, PersonBeziehung::query()->count());
    }
}

<?php

namespace Tests\Feature;

use App\Models\Benutzer;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class BenutzerTest extends TestCase
{
    use RefreshDatabase;

    public function test_kennwort_wird_als_hash_gespeichert(): void
    {
        $benutzer = Benutzer::factory()->create(['kennwort' => 'geheim123']);

        $this->assertNotSame('geheim123', $benutzer->getAuthPassword());
        $this->assertTrue(Hash::check('geheim123', $benutzer->getAuthPassword()));
    }

    public function test_anmeldung_mit_emailadresse_und_kennwort(): void
    {
        Benutzer::factory()->create(['emailadresse' => 'lena.muster@example.org', 'kennwort' => 'geheim123']);

        $this->assertTrue(Auth::attempt(['emailadresse' => 'lena.muster@example.org', 'password' => 'geheim123']));
        $this->assertFalse(Auth::attempt(['emailadresse' => 'lena.muster@example.org', 'password' => 'falsch']));
    }

    public function test_zeitstempel_und_bearbeiter_werden_gesetzt(): void
    {
        $admin = Benutzer::factory()->create();
        $this->actingAs($admin);

        $neu = Benutzer::factory()->create();
        $this->assertNotNull($neu->angelegt_am);
        $this->assertSame($admin->id, $neu->angelegt_von);
        $this->assertSame($admin->id, $neu->geaendert_von);

        $zweiter = Benutzer::factory()->create();
        $this->actingAs($zweiter);
        $neu->update(['vorname' => 'Paul']);

        $this->assertSame($admin->id, $neu->fresh()->angelegt_von);
        $this->assertSame($zweiter->id, $neu->fresh()->geaendert_von);
    }

    public function test_musterdaten_nur_mit_example_org(): void
    {
        $this->seed();

        $this->assertSame(2, Benutzer::query()->count());
        foreach (Benutzer::all() as $benutzer) {
            $this->assertStringEndsWith('@example.org', $benutzer->emailadresse);
        }
    }
}

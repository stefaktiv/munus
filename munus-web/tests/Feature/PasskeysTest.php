<?php

namespace Tests\Feature;

use App\Filament\Pages\Auth\Anmeldung;
use App\Filament\Pages\Auth\Profil;
use App\Filament\Resources\Benutzer\Seiten\BenutzerBearbeiten;
use App\Filament\Resources\Benutzer\Seiten\BenutzerListe;
use App\Models\Benutzer;
use App\Models\Rolle;
use App\Models\Zugangsschluessel;
use App\Sicherheit\Passkeys;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\Passkeygeraet;
use Tests\TestCase;

class PasskeysTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        config(['app.url' => 'http://localhost']);
        $this->seed(MusterStammdatenSeeder::class);
    }

    private function fehler(callable $aufruf): string
    {
        try {
            $aufruf();
        } catch (ValidationException $e) {
            return $e->getMessage();
        }
        $this->fail('Keine Ablehnung');
    }

    public function test_passkey_anlegen_und_damit_anmelden(): void
    {
        $benutzer = Benutzer::factory()->create();
        $geraet = new Passkeygeraet;

        $schluessel = Passkeys::registrieren($benutzer, $geraet->registrieren(Passkeys::registrierungsoptionen($benutzer)), 'Laptop Büro');
        $this->assertSame('Laptop Büro', $schluessel->bezeichnung);
        $this->assertSame(Passkeygeraet::kodieren($geraet->kennung), $schluessel->kennung);
        $this->assertStringNotContainsString($benutzer->emailadresse, (string) $geraet->benutzerkennung);

        $this->assertTrue(Passkeys::anmelden($geraet->anmelden(Passkeys::anmeldeoptionen()))->is($benutzer));
        $this->assertNotNull($schluessel->fresh()->zuletzt_genutzt_am);
        // Herausforderung gilt nur einmal
        $this->assertStringContainsString('abgelaufen', $this->fehler(fn () => Passkeys::anmelden($geraet->anmelden('{"challenge":"x","rpId":"localhost"}'))));
        // zweite Anmeldung mit höherem Zähler
        $this->assertTrue(Passkeys::anmelden($geraet->anmelden(Passkeys::anmeldeoptionen()))->is($benutzer));
        // derselbe Passkey lässt sich nicht noch einmal hinterlegen
        $this->assertStringContainsString('schon hinterlegt', $this->fehler(fn () => Passkeys::registrieren($benutzer,
            $geraet->registrieren(Passkeys::registrierungsoptionen($benutzer)), 'Doppelt')));
        $this->assertSame(1, Zugangsschluessel::query()->count());
    }

    public function test_domain_folgt_der_aufgerufenen_adresse(): void
    {
        // APP_URL weicht ab (z. B. andere Schreibweise der Domain): maßgeblich ist die Adresse im Browser
        config(['app.url' => 'https://www.example.org/munus']);
        $benutzer = Benutzer::factory()->create();
        $geraet = new Passkeygeraet;
        $optionen = Passkeys::registrierungsoptionen($benutzer);
        $this->assertSame('localhost', json_decode($optionen, true)['rp']['id']);
        Passkeys::registrieren($benutzer, $geraet->registrieren($optionen), 'Laptop');
        $this->assertTrue(Passkeys::anmelden($geraet->anmelden(Passkeys::anmeldeoptionen()))->is($benutzer));
    }

    public function test_abgelehnte_anmeldungen(): void
    {
        $benutzer = Benutzer::factory()->create();
        $geraet = new Passkeygeraet;
        Passkeys::registrieren($benutzer, $geraet->registrieren(Passkeys::registrierungsoptionen($benutzer)), 'Handy');

        // fremde Adresse, fremde Domain, unbekanntes Gerät
        $this->assertStringContainsString('fehlgeschlagen', $this->fehler(fn () => Passkeys::anmelden(
            $geraet->anmelden(Passkeys::anmeldeoptionen(), 'https://boese.example.org'))));
        $this->assertStringContainsString('fehlgeschlagen', $this->fehler(fn () => Passkeys::anmelden(
            $geraet->anmelden(Passkeys::anmeldeoptionen(), null, 'boese.example.org'))));
        $this->assertStringContainsString('nicht (mehr) hinterlegt', $this->fehler(fn () => Passkeys::anmelden(
            (new Passkeygeraet)->anmelden(Passkeys::anmeldeoptionen()))));
        // Zähler, der zurückgeht (kopierter Schlüssel)
        Passkeys::anmelden($geraet->anmelden(Passkeys::anmeldeoptionen()));
        $geraet->zaehler = 0;
        $this->assertStringContainsString('fehlgeschlagen', $this->fehler(fn () => Passkeys::anmelden($geraet->anmelden(Passkeys::anmeldeoptionen()))));
        // inaktiver Benutzer
        $benutzer->update(['aktiv' => false]);
        $geraet->zaehler = 10;
        $this->assertStringContainsString('fehlgeschlagen', $this->fehler(fn () => Passkeys::anmelden($geraet->anmelden(Passkeys::anmeldeoptionen()))));
        // Registrierung von einer fremden Adresse
        $this->assertStringContainsString('nicht prüfen', $this->fehler(fn () => Passkeys::registrieren($benutzer,
            (new Passkeygeraet)->registrieren(Passkeys::registrierungsoptionen($benutzer), 'https://boese.example.org'), 'X')));
    }

    public function test_passkey_im_profil_anlegen_umbenennen_entfernen(): void
    {
        $benutzer = Benutzer::factory()->create();
        $this->actingAs($benutzer);
        $geraet = new Passkeygeraet;

        $seite = Livewire::test(Profil::class)->assertSee('Noch kein Passkey hinterlegt.')
            ->callAction(TestAction::make('passkeyHinzufuegen')->schemaComponent('passkeyaktionen', 'content'), ['bezeichnung' => 'Laptop', 'kennwort' => 'falsch'])
            ->assertHasActionErrors(['kennwort'])
            ->assertSet('passkeyOptionen', null);
        $seite->callAction(TestAction::make('passkeyHinzufuegen')->schemaComponent('passkeyaktionen', 'content'), ['bezeichnung' => 'Laptop', 'kennwort' => 'munus'])
            ->assertHasNoActionErrors()->assertSee('Gerät jetzt verwenden');
        $this->assertSame(null, $seite->call('passkeySpeichern', $geraet->registrieren($seite->get('passkeyOptionen')))->effects['returns'][0] ?? null);
        $seite->assertSet('passkeyOptionen', null)->assertNotified('Passkey „Laptop“ hinzugefügt');
        $schluessel = $benutzer->zugangsschluessel()->sole();

        $seite = Livewire::test(Profil::class)->assertSee('Laptop')->assertSee('noch nicht genutzt')
            ->callAction(TestAction::make('passkeyUmbenennen'.$schluessel->id)->schemaComponent('passkey_'.$schluessel->id, 'content'), ['bezeichnung' => 'Laptop Büro']);
        $this->assertSame('Laptop Büro', $schluessel->fresh()->bezeichnung);
        $seite->callAction(TestAction::make('passkeyEntfernen'.$schluessel->id)->schemaComponent('passkey_'.$schluessel->id, 'content'));
        $this->assertSame(0, Zugangsschluessel::query()->count());
        $this->assertDatabaseHas('protokoll', ['tabelle' => 'zugangsschluessel', 'aktion' => 'geloescht']);
    }

    public function test_anmeldeseite_mit_passkey(): void
    {
        $benutzer = Benutzer::factory()->create();
        $geraet = new Passkeygeraet;
        Passkeys::registrieren($benutzer, $geraet->registrieren(Passkeys::registrierungsoptionen($benutzer)), 'Handy');

        $this->get('/login')->assertOk()->assertSee('Mit Passkey anmelden')->assertSee('username webauthn', false);
        $seite = Livewire::test(Anmeldung::class);
        $fehler = $seite->call('passkeyAnmelden', (new Passkeygeraet)->anmelden($seite->call('passkeyOptionen')->effects['returns'][0]))->effects['returns'][0];
        $this->assertStringContainsString('nicht (mehr) hinterlegt', $fehler['fehler']);
        $this->assertGuest();

        $seite = Livewire::test(Anmeldung::class);
        $seite->call('passkeyAnmelden', $geraet->anmelden($seite->call('passkeyOptionen')->effects['returns'][0]))->assertRedirect();
        $this->assertAuthenticatedAs($benutzer);
        $this->assertDatabaseHas('protokoll', ['tabelle' => 'benutzer', 'datensatz_id' => $benutzer->id, 'aktion' => 'angemeldet']);
    }

    public function test_verwaltung_entfernt_alle_passkeys_eines_benutzers(): void
    {
        $admin = Benutzer::factory()->create();
        $admin->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $benutzer = Benutzer::factory()->create();
        foreach (['Handy', 'Laptop'] as $name) {
            Passkeys::registrieren($benutzer, (new Passkeygeraet)->registrieren(Passkeys::registrierungsoptionen($benutzer)), $name);
        }
        $this->actingAs($admin);

        Livewire::test(BenutzerListe::class)->assertTableColumnStateSet('zugangsschluessel_count', 2, $benutzer);
        Livewire::test(BenutzerBearbeiten::class, ['record' => $benutzer->id])
            ->assertActionVisible('passkeysEntfernen')->callAction('passkeysEntfernen')->assertNotified('2 Passkeys entfernt');
        $this->assertSame(0, $benutzer->zugangsschluessel()->count());
    }
}

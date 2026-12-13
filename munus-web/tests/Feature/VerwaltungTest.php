<?php

namespace Tests\Feature;

use App\Filament\Pages\Auth\Anmeldung;
use App\Filament\Pages\Auth\Profil;
use App\Filament\Resources\Benutzer\Seiten\BenutzerAnlegen;
use App\Filament\Resources\Benutzer\Seiten\BenutzerBearbeiten;
use App\Filament\Resources\Rollen\Seiten\RolleBearbeiten;
use App\Models\Benutzer;
use App\Models\Rolle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Livewire\Livewire;
use Tests\TestCase;

class VerwaltungTest extends TestCase
{
    use RefreshDatabase;

    private function benutzerMitRolle(string $rolle, array $werte = []): Benutzer
    {
        $benutzer = Benutzer::factory()->create($werte);
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());

        return $benutzer;
    }

    public function test_ohne_anmeldung_geht_es_zur_anmeldeseite(): void
    {
        $this->get('/')->assertRedirect('/login');
        $this->get('/login')->assertOk()->assertSee('GNU Affero General Public License');
    }

    public function test_anmeldung_mit_mailadresse(): void
    {
        Benutzer::factory()->create(['emailadresse' => 'lena.muster@example.org', 'kennwort' => 'geheim123']);

        Livewire::test(Anmeldung::class)
            ->fillForm(['email' => 'lena.muster@example.org', 'password' => 'geheim123'])
            ->call('authenticate')
            ->assertHasNoFormErrors();

        $this->assertAuthenticated();
    }

    public function test_inaktive_benutzer_kommen_nicht_hinein(): void
    {
        $this->actingAs(Benutzer::factory()->create(['aktiv' => false]))->get('/')->assertForbidden();
    }

    public function test_benutzerverwaltung_nur_mit_recht(): void
    {
        $this->actingAs($this->benutzerMitRolle('mitarbeiter'));
        $this->get('/benutzer')->assertForbidden();
        $this->get('/rollen')->assertForbidden();
        $this->get('/protokoll')->assertForbidden();
        $this->get('/')->assertOk();

        // Neue Sitzung für den zweiten Benutzer (die Sitzung merkt sich den Kennwort-Hash).
        $this->flushSession();
        $this->actingAs($this->benutzerMitRolle('verwaltung'));
        $this->get('/benutzer')->assertOk();
        $this->get('/rollen')->assertOk();
        $this->get('/rechte')->assertOk();
        $this->get('/protokoll')->assertOk();
    }

    public function test_benutzer_anlegen_mit_startkennwort(): void
    {
        $this->actingAs($this->benutzerMitRolle('verwaltung'));
        $mitarbeiter = Rolle::query()->where('kuerzel', 'mitarbeiter')->first();

        Livewire::test(BenutzerAnlegen::class)
            ->fillForm([
                'vorname' => 'Paul', 'nachname' => 'Muster', 'emailadresse' => 'paul.muster@example.org',
                'kennwort' => 'Start1234', 'rollen' => [$mitarbeiter->id],
            ])
            ->call('create')
            ->assertHasNoFormErrors();

        $paul = Benutzer::query()->where('emailadresse', 'paul.muster@example.org')->firstOrFail();
        $this->assertTrue($paul->kennwort_aendern);
        $this->assertTrue(Hash::check('Start1234', $paul->getAuthPassword()));
        $this->assertTrue($paul->darf('daten.aendern'));
    }

    public function test_letzter_verwalter_kann_sich_nicht_aussperren(): void
    {
        $admin = $this->benutzerMitRolle('verwaltung');
        $this->actingAs($admin);

        Livewire::test(BenutzerBearbeiten::class, ['record' => $admin->getKey()])
            ->fillForm(['rollen' => []])
            ->call('save');
        $this->assertTrue($admin->rechteNeuLaden()->darf('benutzer.verwalten'));

        Livewire::test(BenutzerBearbeiten::class, ['record' => $admin->getKey()])
            ->fillForm(['aktiv' => false])
            ->call('save');
        $this->assertTrue($admin->fresh()->aktiv);

        $verwaltung = Rolle::query()->where('kuerzel', 'verwaltung')->first();
        Livewire::test(RolleBearbeiten::class, ['record' => $verwaltung->getKey()])
            ->fillForm(['inaktuell' => true])
            ->call('save');
        $this->assertFalse($verwaltung->fresh()->inaktuell);
    }

    public function test_zweiter_verwalter_darf_den_ersten_entfernen(): void
    {
        $admin = $this->benutzerMitRolle('verwaltung');
        $this->benutzerMitRolle('verwaltung');
        $this->actingAs($admin);

        Livewire::test(BenutzerBearbeiten::class, ['record' => $admin->getKey()])
            ->fillForm(['rollen' => []])
            ->call('save')
            ->assertHasNoFormErrors();

        $this->assertFalse($admin->rechteNeuLaden()->darf('benutzer.verwalten'));
    }

    public function test_startkennwort_muss_geaendert_werden(): void
    {
        $benutzer = $this->benutzerMitRolle('mitarbeiter', ['kennwort' => 'Start1234', 'kennwort_aendern' => true]);
        $this->actingAs($benutzer);

        $this->get('/')->assertRedirect('/profile');

        Livewire::test(Profil::class)
            ->fillForm(['password' => 'Start1234', 'passwordConfirmation' => 'Start1234', 'currentPassword' => 'Start1234'])
            ->call('save')
            ->assertHasFormErrors(['password'])
            ->assertSee('Das neue Kennwort muss sich vom bisherigen unterscheiden.');

        Livewire::test(Profil::class)
            ->fillForm(['password' => 'kurz', 'passwordConfirmation' => 'kurz', 'currentPassword' => 'Start1234'])
            ->call('save')
            ->assertSee('Das neue Kennwort muss mindestens 8 Zeichen lang sein.');

        Livewire::test(Profil::class)
            ->fillForm(['password' => 'NeuesKennwort-2026', 'passwordConfirmation' => 'Anderes-2026', 'currentPassword' => 'Start1234'])
            ->call('save')
            ->assertSee('Die beiden Eingaben des neuen Kennworts stimmen nicht überein.');

        Livewire::test(Profil::class)
            ->fillForm(['password' => 'NeuesKennwort-2026', 'passwordConfirmation' => 'NeuesKennwort-2026', 'currentPassword' => 'falsch'])
            ->call('save')
            ->assertSee('Das bisherige Kennwort ist nicht richtig.');

        Livewire::test(Profil::class)
            ->fillForm(['password' => 'NeuesKennwort-2026', 'passwordConfirmation' => 'NeuesKennwort-2026', 'currentPassword' => 'Start1234'])
            ->call('save')
            ->assertHasNoFormErrors();

        $benutzer->refresh();
        $this->assertFalse($benutzer->kennwort_aendern);
        $this->assertTrue(Hash::check('NeuesKennwort-2026', $benutzer->getAuthPassword()));
        $this->flushSession();
        $this->actingAs($benutzer)->get('/')->assertOk();
    }
}

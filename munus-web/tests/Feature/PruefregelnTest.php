<?php

namespace Tests\Feature;

use App\Filament\Resources\Freizeiten\Beziehungen\GruppenRelationManager;
use App\Filament\Resources\Freizeiten\Beziehungen\OptionenRelationManager;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitAnlegen;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonAnlegen;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchungsjahr;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Rolle;
use App\Online\Hochladen;
use App\Rules\Iban;
use App\Rules\Mailadresse;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\CreateAction;
use Filament\Actions\EditAction;
use Filament\Actions\Testing\TestAction;
use Filament\Forms\Components\Repeater;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

/** Prüfungen bei der Eingabe, die aus Munus 1 übernommen wurden (P1–P12, E1, E2). */
class PruefregelnTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        $this->freizeit = Freizeit::query()->create([
            'titel' => 'Testfreizeit', 'art' => 1000, 'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00', 'preis' => 290,
        ]);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);
    }

    private function parameter(): array
    {
        return ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class];
    }

    public function test_mailadressen_werden_streng_geprueft(): void
    {
        foreach (['max.mustermann@example.org', ' anna@sub.example.org '] as $gueltig) {
            $this->assertTrue(Mailadresse::gueltig($gueltig), $gueltig);
        }
        foreach (['jürgen@example.org', 'max@example', 'max mustermann@example.org', 'a@@example.org', 'max@example.org.',
            'max@.example.org', 'a,b@example.org', 'kein-mail', ''] as $ungueltig) {
            $this->assertFalse(Mailadresse::gueltig($ungueltig), $ungueltig);
        }
    }

    public function test_iban_mit_pruefziffer(): void
    {
        $this->assertTrue(Iban::gueltig('DE02120300000000202051'));
        $this->assertTrue(Iban::gueltig('de89 3704 0044 0532 0130 00'));
        $this->assertTrue(Iban::gueltig('GB82WEST12345698765432'));
        $this->assertFalse(Iban::gueltig('DE02120300000000202052'), 'falsche Prüfziffer');
        $this->assertFalse(Iban::gueltig('DE0212030000000020205'), 'zu kurz');
        $this->assertFalse(Iban::gueltig('XX'));
    }

    public function test_freizeit_pflichtangaben_und_preise(): void
    {
        Livewire::test(FreizeitAnlegen::class)
            ->fillForm(['titel' => 'Neu', 'art' => null, 'beginn' => null, 'ende' => null, 'preis' => 100, 'anzahlung' => 150])
            ->call('create')
            ->assertHasFormErrors(['art' => 'required', 'beginn' => 'required', 'ende' => 'required', 'anzahlung']);

        Livewire::test(FreizeitAnlegen::class)
            ->fillForm(['titel' => 'Neu', 'beginn' => '2027-08-01 10:00', 'ende' => '2027-08-01 18:00', 'veroeffentlichung' => Freizeit::VEROEFFENTLICHUNG_JAHRESPROGRAMM])
            ->call('create')
            ->assertHasFormErrors(['titel_zusatz' => 'required']);

        Livewire::test(FreizeitAnlegen::class)
            ->fillForm(['titel' => 'Tagesausflug', 'beginn' => '2027-08-01 10:00', 'ende' => '2027-08-01 18:00', 'preis' => 20, 'anzahlung' => 20])
            ->call('create')
            ->assertHasNoFormErrors();
    }

    public function test_plaetze_nach_geschlecht(): void
    {
        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->getRouteKey()])
            ->fillForm(['geschlecht_egal' => false, 'teilnehmer_max' => null])
            ->call('save')
            ->assertHasFormErrors(['teilnehmer_max' => 'required', 'teilnehmer_max_maennlich' => 'required', 'teilnehmer_max_weiblich' => 'required']);

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->getRouteKey()])
            ->fillForm(['geschlecht_egal' => false, 'teilnehmer_max' => 20, 'teilnehmer_max_maennlich' => 12, 'teilnehmer_max_weiblich' => 10])
            ->call('save')
            ->assertHasFormErrors(['teilnehmer_max_weiblich']);

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->getRouteKey()])
            ->fillForm(['geschlecht_egal' => false, 'teilnehmer_max' => 20, 'teilnehmer_max_maennlich' => 10, 'teilnehmer_max_weiblich' => 10])
            ->call('save')
            ->assertHasNoFormErrors();
        $this->assertSame(10, $this->freizeit->fresh()->teilnehmer_max_weiblich);

        $this->freizeit->update(['gruppen' => true]);
        Livewire::test(GruppenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make(CreateAction::class)->table(), [
                'titel' => 'Gruppe Nord', 'max_gesamt' => 8, 'geschlecht_egal' => false, 'max_maennlich' => 5, 'max_weiblich' => 5,
            ])
            ->assertHasFormErrors(['max_weiblich']);
    }

    public function test_negativer_aufpreis_ist_ein_rabatt(): void
    {
        $undo = Repeater::fake();
        Livewire::test(OptionenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make(CreateAction::class)->table(), [
                'titel' => 'Geschwister', 'anzahl_pro_person' => 1,
                'ressourcen' => [
                    ['titel' => 'Ohne', 'aufpreis' => 0, 'zielgruppe' => 7, 'aktuell' => true],
                    ['titel' => 'Geschwisterkind', 'aufpreis' => -30, 'zielgruppe' => 7, 'aktuell' => true],
                ],
            ])
            ->assertHasNoFormErrors();
        $undo();

        $this->assertSame('-30.00', $this->freizeit->ressourcen()->where('titel', 'Geschwisterkind')->value('aufpreis'));
    }

    public function test_person_braucht_geschlecht_und_begruendung_der_sperre(): void
    {
        Livewire::test(PersonAnlegen::class)
            ->fillForm(['nachname' => 'Neu', 'geschlecht' => null, 'freizeitsperre' => true, 'hinweistext' => null])
            ->call('create')
            ->assertHasFormErrors(['geschlecht' => 'required', 'hinweistext' => 'required']);

        Livewire::test(PersonAnlegen::class)
            ->fillForm(['nachname' => 'Neu', 'geschlecht' => 30, 'freizeitsperre' => true, 'hinweistext' => 'Begründung'])
            ->call('create')
            ->assertHasNoFormErrors();
    }

    public function test_anreise_und_abreise_innerhalb_der_freizeit(): void
    {
        $anmeldung = Anmeldung::query()->create([
            'freizeit_id' => $this->freizeit->id, 'person_id' => Person::query()->where('vorname', 'Max')->value('id'),
        ]);

        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make(EditAction::class)->table($anmeldung), [
                'spaetere_anreise' => '2027-06-30 10:00', 'fruehere_abreise' => '2027-07-11 10:00',
            ])
            ->assertHasFormErrors(['spaetere_anreise', 'fruehere_abreise']);

        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make(EditAction::class)->table($anmeldung), [
                'spaetere_anreise' => '2027-07-03 10:00', 'fruehere_abreise' => '2027-07-02 10:00',
            ])
            ->assertHasFormErrors(['fruehere_abreise']);

        // Eine Anreise zum Beginn ist keine spätere Anreise.
        $anmeldung->update(['spaetere_anreise' => '2027-07-01 10:00']);
        $this->assertNull($anmeldung->fresh()->spaetere_anreise);
        $anmeldung->update(['spaetere_anreise' => '2027-07-02 10:00']);
        $this->assertNotNull($anmeldung->fresh()->spaetere_anreise);
    }

    public function test_laufendes_jahr_laesst_sich_nicht_abschliessen(): void
    {
        $this->expectException(ValidationException::class);
        Buchungsjahr::sperren((int) today()->year);
    }

    public function test_hochladen_nennt_fehlende_pflichtangaben(): void
    {
        $this->freizeit->update(['online_einzelanmeldung' => true]);
        $this->assertContains('Es fehlen noch der Ort, das Land, das Mindestalter, das Höchstalter und die Höchstzahl der Teilnehmer.', Hochladen::pruefen($this->freizeit));

        $this->freizeit->update(['ort' => 'Musterstadt', 'land' => 0, 'alter_min' => 10, 'alter_max' => 14, 'teilnehmer_max' => 30]);
        $this->assertSame([], Hochladen::pruefen($this->freizeit->fresh()));
    }
}

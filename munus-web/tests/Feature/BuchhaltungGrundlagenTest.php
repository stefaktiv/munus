<?php

namespace Tests\Feature;

use App\Filament\Resources\Buchungsarten\BuchungsartResource;
use App\Filament\Resources\Buchungsarten\Seiten\BuchungsartenVerwalten;
use App\Filament\Resources\Buchungsjahre\BuchungsjahrResource;
use App\Filament\Resources\Buchungsjahre\Seiten\BuchungsjahreVerwalten;
use App\Filament\Resources\Buchungskategorien\BuchungskategorieResource;
use App\Filament\Resources\Buchungskategorien\Seiten\BuchungskategorienVerwalten;
use App\Filament\Resources\Buchungskonten\BuchungskontoResource;
use App\Filament\Resources\Buchungskonten\Seiten\BuchungskontenVerwalten;
use App\Filament\Resources\Buchungsschlagworte\BuchungsschlagwortResource;
use App\Models\Benutzer;
use App\Models\Buchungsart;
use App\Models\Buchungsjahr;
use App\Models\Buchungskategorie;
use App\Models\Buchungskonto;
use App\Models\Protokolleintrag;
use App\Models\Recht;
use App\Models\Rolle;
use Database\Seeders\MusterBuchhaltungSeeder;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class BuchhaltungGrundlagenTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(MusterBuchhaltungSeeder::class);
    }

    private function anmelden(string $rolle): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    public function test_buchungsarten_aus_munus1_sind_angelegt(): void
    {
        $this->assertSame(28, Buchungsart::query()->count());

        $geldeingang = Buchungsart::query()->findOrFail(Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG);
        $this->assertTrue($geldeingang->euer);
        $this->assertTrue($geldeingang->bei_anmeldung);
        $this->assertSame(7, $geldeingang->zielgruppe);

        $this->assertFalse(Buchungsart::query()->findOrFail(Buchungsart::TEILNEHMERGEBUEHREN)->euer);
        $this->assertTrue(Buchungsart::query()->findOrFail(21)->person_pflicht);
        $this->assertSame('10.00', Buchungsart::query()->findOrFail(152)->wert);
    }

    public function test_neues_recht_nur_fuer_verwaltung(): void
    {
        $verwaltung = Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail();
        $kassierer = Rolle::query()->where('kuerzel', 'kassierer')->firstOrFail();

        $this->assertTrue($verwaltung->rechte()->where('kuerzel', 'buchhaltung.jahresabschluss')->exists());
        $this->assertFalse($kassierer->rechte()->where('kuerzel', 'buchhaltung.jahresabschluss')->exists());
    }

    public function test_kontenrahmen_mit_vierstelliger_kontonummer(): void
    {
        $this->anmelden('kassierer');
        $porto = Buchungskonto::query()->where('titel', 'Portokosten')->firstOrFail();

        $this->assertSame('4121', $porto->kontonummer());
        $this->get(BuchungskontoResource::getUrl())->assertOk()
            ->assertSee('4121')->assertSee('Portokosten')->assertSee('41 Verwaltung, Organisation');
        $this->get(BuchungskategorieResource::getUrl())->assertOk()->assertSee('Freizeiten Einnahmen');
        $this->get(BuchungsschlagwortResource::getUrl())->assertOk()->assertSee('Sozialfonds');
        $this->get(BuchungsartResource::getUrl())->assertOk()->assertSee('Geschwisterrabatt');
    }

    public function test_konto_anlegen_und_nummer_je_kategorie_eindeutig(): void
    {
        $this->anmelden('kassierer');
        $verwaltung = Buchungskategorie::query()->where('nummer', 41)->firstOrFail();

        Livewire::test(BuchungskontenVerwalten::class)
            ->callAction(CreateAction::class, ['buchungskategorie_id' => $verwaltung->id, 'nummer' => 30, 'titel' => 'Druckkosten'])
            ->assertHasNoFormErrors();
        $this->assertSame('4130', Buchungskonto::query()->where('titel', 'Druckkosten')->firstOrFail()->kontonummer());

        Livewire::test(BuchungskontenVerwalten::class)
            ->callAction(CreateAction::class, ['buchungskategorie_id' => $verwaltung->id, 'nummer' => 21, 'titel' => 'Doppelt'])
            ->assertHasFormErrors(['nummer' => 'unique']);

        $spenden = Buchungskategorie::query()->where('nummer', 83)->firstOrFail();
        Livewire::test(BuchungskontenVerwalten::class)
            ->callAction(CreateAction::class, ['buchungskategorie_id' => $spenden->id, 'nummer' => 30, 'titel' => 'Spenden Sozialfonds'])
            ->assertHasNoFormErrors();
    }

    public function test_kategorie_mit_konten_laesst_sich_nicht_loeschen(): void
    {
        $this->anmelden('kassierer');
        $mitKonten = Buchungskategorie::query()->where('nummer', 41)->firstOrFail();
        $ohneKonten = Buchungskategorie::query()->where('nummer', 38)->firstOrFail();

        Livewire::test(BuchungskategorienVerwalten::class)
            ->assertActionHidden(TestAction::make(DeleteAction::class)->table($mitKonten))
            ->callAction(TestAction::make(DeleteAction::class)->table($ohneKonten));

        $this->assertModelExists($mitKonten);
        $this->assertModelMissing($ohneKonten);
    }

    public function test_buchungsart_nur_bezeichnung_und_wert_aenderbar(): void
    {
        $this->anmelden('kassierer');
        $rabatt = Buchungsart::query()->findOrFail(152);

        Livewire::test(BuchungsartenVerwalten::class)
            ->callAction(TestAction::make(EditAction::class)->table($rabatt), ['titel' => 'Geschwisterermäßigung', 'wert' => 15])
            ->assertHasNoFormErrors();

        $rabatt->refresh();
        $this->assertSame('Geschwisterermäßigung', $rabatt->titel);
        $this->assertSame('15.00', $rabatt->wert);
        $this->assertTrue($rabatt->bei_anmeldung);
        $this->assertFalse(auth()->user()->can('delete', $rabatt));
    }

    public function test_ohne_buchhaltungsrecht_kein_zugriff(): void
    {
        $this->anmelden('mitarbeiter');

        $this->get(BuchungskontoResource::getUrl())->assertForbidden();
        $this->get(BuchungsjahrResource::getUrl())->assertForbidden();
    }

    public function test_nur_lesen_mit_buchhaltung_sehen_darf_nichts_aendern(): void
    {
        $benutzer = $this->anmelden('nur_lesen');
        $benutzer->rechte()->attach(Recht::query()->where('kuerzel', 'buchhaltung.sehen')->firstOrFail());

        $this->get(BuchungskontoResource::getUrl())->assertOk();
        Livewire::test(BuchungskontenVerwalten::class)->assertActionHidden(CreateAction::class);
    }

    public function test_jahr_abschliessen_und_mit_begruendung_wieder_oeffnen(): void
    {
        $this->anmelden('verwaltung');

        Livewire::test(BuchungsjahreVerwalten::class)
            ->callAction('abschliessen', ['jahr' => 2025, 'begruendung' => ''])
            ->assertHasNoFormErrors();
        $this->assertTrue(Buchungsjahr::istGesperrt(2025));
        $this->assertFalse(Buchungsjahr::istGesperrt(2026));

        Livewire::test(BuchungsjahreVerwalten::class)
            ->callAction('abschliessen', ['jahr' => 2025])
            ->assertHasFormErrors(['jahr']);

        $jahr = Buchungsjahr::query()->where('jahr', 2025)->firstOrFail();
        Livewire::test(BuchungsjahreVerwalten::class)
            ->callAction(TestAction::make('oeffnen')->table($jahr), ['begruendung' => ''])
            ->assertHasFormErrors(['begruendung' => 'required']);
        $this->assertTrue(Buchungsjahr::istGesperrt(2025));

        Livewire::test(BuchungsjahreVerwalten::class)
            ->callAction(TestAction::make('oeffnen')->table($jahr), ['begruendung' => 'Beleg nachträglich gefunden'])
            ->assertHasNoFormErrors();
        $this->assertFalse(Buchungsjahr::istGesperrt(2025));
        $this->assertSame(1, Buchungsjahr::query()->where('jahr', 2025)->count());

        $eintrag = Protokolleintrag::query()->where('tabelle', 'buchungsjahre')->where('aktion', Protokolleintrag::GEAENDERT)->latest('id')->firstOrFail();
        $this->assertEquals(['alt' => true, 'neu' => false], $eintrag->aenderungen['gesperrt']);
        $this->assertSame('Beleg nachträglich gefunden', $eintrag->aenderungen['begruendung']['neu']);
        $this->assertSame(auth()->id(), $eintrag->benutzer_id);

        Livewire::test(BuchungsjahreVerwalten::class)
            ->callAction(TestAction::make('abschliessen')->table($jahr), ['begruendung' => 'Korrektur erledigt']);
        $this->assertTrue(Buchungsjahr::istGesperrt(2025));
    }

    public function test_entsperren_ohne_begruendung_wird_auch_im_modell_abgewiesen(): void
    {
        $jahr = Buchungsjahr::sperren(2024);

        $this->expectException(ValidationException::class);
        $jahr->update(['gesperrt' => false]);
    }

    public function test_buchungsjahr_wird_nie_geloescht(): void
    {
        $jahr = Buchungsjahr::sperren(2024);
        $jahr->delete();

        $this->assertModelExists($jahr);
    }

    public function test_kassierer_darf_jahr_nicht_abschliessen(): void
    {
        $this->anmelden('kassierer');
        $jahr = Buchungsjahr::sperren(2024);

        $this->get(BuchungsjahrResource::getUrl())->assertOk()->assertSee('2024');
        Livewire::test(BuchungsjahreVerwalten::class)
            ->assertActionHidden('abschliessen')
            ->assertActionHidden(TestAction::make('oeffnen')->table($jahr));
    }
}

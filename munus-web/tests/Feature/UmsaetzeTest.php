<?php

namespace Tests\Feature;

use App\Buchhaltung\Kontoauszug;
use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Buchhaltung\BuchungenRelationManager;
use App\Filament\Resources\Umsaetze\Seiten\UmsaetzeListe;
use App\Filament\Resources\Umsaetze\Seiten\UmsatzAnsehen;
use App\Filament\Resources\Umsaetze\UmsatzResource;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungsjahr;
use App\Models\Buchungskonto;
use App\Models\Freizeit;
use App\Models\Konto;
use App\Models\Person;
use App\Models\Rolle;
use App\Models\Umsatz;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\DeleteAction;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class UmsaetzeTest extends TestCase
{
    use RefreshDatabase;

    private Konto $bank;

    private Konto $kasse;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $this->bank = Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'iban' => 'DE89 3704 0044 0532 0130 00', 'onlinebanking' => true]);
        $this->kasse = Konto::query()->create(['zusatz' => 'Handkasse', 'barkonto' => true]);
        $this->freizeit = Freizeit::query()->create(['titel' => 'Testfreizeit', 'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00', 'preis' => 290]);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'kassierer')->firstOrFail());
        $this->actingAs($benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function umsatz(Konto $konto, string $tag, float $betrag, array $daten = []): Umsatz
    {
        return Umsatz::query()->create(['konto_id' => $konto->id, 'buchungstag' => $tag, 'betrag' => $betrag, ...$daten]);
    }

    private function anmeldungMitGebuehr(): Anmeldung
    {
        // Die Forderung über 290 € entsteht beim Anlegen automatisch
        return Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id,
            'person_id' => Person::query()->where('vorname', 'Max')->value('id'), 'status' => Anmeldung::STATUS_TEILNEHMER]);
    }

    private function auszug(?Anmeldung $anmeldung = null): string
    {
        return str_replace('ANMELDUNG', (string) ($anmeldung?->id ?? 0), (string) file_get_contents(base_path('tests/Dateien/camt053_muster.xml')));
    }

    public function test_kontoauszug_wird_eingelesen_und_doppelte_erkannt(): void
    {
        $einlesen = (new Kontoauszug)->xml($this->auszug());

        $this->assertSame(4, $einlesen->eingelesen);
        $this->assertSame(0, $einlesen->doppelt);
        $this->assertSame([290.0, -59.9, 10.0, 20.0], Umsatz::query()->orderBy('id')->pluck('betrag')->map(fn ($b) => (float) $b)->all());
        $erster = Umsatz::query()->orderBy('id')->firstOrFail();
        $this->assertSame('Max Mustermann', $erster->gegenkonto_name);
        $this->assertSame('DE02120300000000202051', $erster->gegenkonto_iban);
        $this->assertTrue($erster->importiert);
        $this->assertSame('Musterdruckerei', Umsatz::query()->where('betrag', -59.90)->value('gegenkonto_name'));

        $nochmal = (new Kontoauszug)->xml($this->auszug());
        $this->assertSame(0, $nochmal->eingelesen);
        $this->assertSame(4, $nochmal->doppelt);
        $this->assertSame(4, Umsatz::query()->count());
    }

    public function test_unbekanntes_konto_und_falsche_datei_werden_gemeldet(): void
    {
        $this->bank->update(['onlinebanking' => false]);
        $einlesen = (new Kontoauszug)->xml($this->auszug());
        $this->assertSame(0, $einlesen->eingelesen);
        $this->assertStringContainsString('DE89 3704 0044 0532 0130 00', $einlesen->hinweise[0]);

        $this->expectException(\RuntimeException::class);
        (new Kontoauszug)->xml('<Document><Etwas/></Document>', 'falsch.xml');
    }

    public function test_im_abgeschlossenen_jahr_wird_nichts_eingelesen(): void
    {
        Buchungsjahr::query()->create(['jahr' => 2026, 'gesperrt' => true]);
        $einlesen = (new Kontoauszug)->xml($this->auszug());

        $this->assertSame(0, $einlesen->eingelesen);
        $this->assertSame(4, $einlesen->uebergangen);
        $this->assertSame(['Das Buchungsjahr 2026 ist abgeschlossen.'], $einlesen->hinweise);
    }

    public function test_eingelesene_umsaetze_sind_fest(): void
    {
        (new Kontoauszug)->xml($this->auszug());
        $umsatz = Umsatz::query()->firstOrFail();

        $umsatz->update(['notiz' => 'geprüft']);
        $this->assertSame('geprüft', $umsatz->fresh()->notiz);

        $this->expectException(ValidationException::class);
        $umsatz->update(['betrag' => 1]);
    }

    public function test_umsaetze_nur_auf_finanzkonten(): void
    {
        $privat = Konto::query()->create(['iban' => 'DE02120300000000202051']);
        $this->expectException(ValidationException::class);
        $this->umsatz($privat, '2026-12-01', 10);
    }

    public function test_kassenstand_darf_nicht_negativ_werden(): void
    {
        $this->umsatz($this->kasse, '2026-11-01', 50);
        $this->umsatz($this->kasse, '2026-11-10', -30);

        try {
            $this->umsatz($this->kasse, '2026-11-05', -40);
            $this->fail('Negativer Kassenstand wurde nicht abgewiesen.');
        } catch (ValidationException $fehler) {
            // 50 − 40 am 05.11., dann − 30 am 10.11.
            $this->assertStringContainsString('10.11.2026', $fehler->getMessage());
        }

        $this->expectException(ValidationException::class);
        $this->umsatz($this->kasse, '2026-11-20', -20.01);
    }

    public function test_nur_der_juengste_kassenumsatz_ist_aenderbar(): void
    {
        $erster = $this->umsatz($this->kasse, '2026-11-01', 50);
        $zweiter = $this->umsatz($this->kasse, '2026-11-10', -10);

        $zweiter->update(['betrag' => -12]);
        $this->assertSame('-12.00', $zweiter->fresh()->betrag);

        try {
            $erster->update(['betrag' => 60]);
            $this->fail('Älterer Kassenumsatz wurde geändert.');
        } catch (ValidationException) {
        }
        try {
            $erster->refresh()->delete();
            $this->fail('Älterer Kassenumsatz wurde gelöscht.');
        } catch (ValidationException) {
        }
        $erster->refresh()->update(['notiz' => 'Anfangsbestand']);

        $zweiter->delete();
        $this->assertSoftDeleted($zweiter);
        $this->assertSame(50.0, Umsatz::kassenstand($this->kasse));
    }

    public function test_aufteilen_und_restbetrag(): void
    {
        $umsatz = $this->umsatz($this->bank, '2026-12-01', -100);
        $porto = Buchungskonto::query()->where('titel', 'Portokosten')->firstOrFail();
        $buchen = fn (float $betrag): Buchung => $umsatz->buchungen()->create(['datum' => '2026-12-01', 'betrag' => $betrag,
            'buchungsart_id' => Buchungsart::AUSGABE, 'buchungskonto_id' => $porto->id]);

        $buchen(-60);
        $this->assertSame('teilweise', $umsatz->stand());
        $this->assertSame(-40.0, $umsatz->restbetrag());

        foreach ([-50, 10] as $falsch) {
            try {
                $buchen($falsch);
                $this->fail("Buchung über {$falsch} wurde angenommen.");
            } catch (ValidationException) {
            }
        }

        $rest = $buchen(-40);
        $this->assertSame('verbucht', $umsatz->stand());

        // Verbuchte Umsätze sind fest und lassen sich nicht löschen
        try {
            $umsatz->delete();
            $this->fail('Verbuchter Umsatz wurde gelöscht.');
        } catch (ValidationException) {
        }

        // Ein Storno gibt den Betrag wieder frei
        $rest->stornieren('Falsch zugeordnet');
        $this->assertSame(-40.0, $umsatz->restbetrag());
    }

    public function test_vorschlag_erkennt_anmeldung_im_verwendungszweck(): void
    {
        $anmeldung = $this->anmeldungMitGebuehr();
        (new Kontoauszug)->xml($this->auszug($anmeldung));
        $umsatz = Umsatz::query()->where('betrag', 290)->firstOrFail();

        $vorschlag = $umsatz->vorschlag();
        $this->assertSame(Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, $vorschlag['buchungsart_id']);
        $this->assertSame($anmeldung->id, $vorschlag['anmeldung_id']);
        $this->assertSame(290.0, $vorschlag['betrag']);

        // Bezahlt: kein Vorschlag mehr für diese Anmeldung
        $umsatz->buchungen()->create($vorschlag);
        $zweiter = $this->umsatz($this->bank, '2026-12-08', 290, ['verwendungszweck' => 'Anmeldung '.$anmeldung->id]);
        $this->assertSame(Buchungsart::EINNAHME, $zweiter->vorschlag()['buchungsart_id']);

        $ausgabe = Umsatz::query()->where('betrag', -59.90)->firstOrFail();
        $this->assertSame(Buchungsart::AUSGABE, $ausgabe->vorschlag()['buchungsart_id']);
    }

    public function test_finanzkonto_mit_umsaetzen_nicht_loeschbar(): void
    {
        $this->umsatz($this->kasse, '2026-11-01', 50);
        $this->expectException(ValidationException::class);
        $this->kasse->delete();
    }

    public function test_seite_zeigt_umsaetze_und_verbucht(): void
    {
        $anmeldung = $this->anmeldungMitGebuehr();
        (new Kontoauszug)->xml($this->auszug($anmeldung));
        $this->umsatz($this->kasse, '2026-11-01', 50, ['verwendungszweck' => 'Anfangsbestand']);
        $umsatz = Umsatz::query()->where('betrag', 290)->firstOrFail();

        Livewire::test(UmsaetzeListe::class)
            ->assertCanSeeTableRecords(Umsatz::query()->get())
            ->set('activeTab', 'offen')->assertCanSeeTableRecords([$umsatz])
            ->callAction(TestAction::make('verbuchen')->table($umsatz))
            ->assertHasNoFormErrors()
            ->assertNotified('Gebucht')
            ->set('activeTab', 'verbucht')->assertCanSeeTableRecords([$umsatz])
            ->assertCanNotSeeTableRecords(Umsatz::query()->whereKeyNot($umsatz->id)->get());

        $this->assertSame(0.0, Teilnehmerkonto::offen($anmeldung));
        $this->assertSame(0.0, $umsatz->restbetrag());

        Livewire::test(BuchungenRelationManager::class, ['ownerRecord' => $umsatz, 'pageClass' => UmsatzAnsehen::class])
            ->assertCanSeeTableRecords($umsatz->buchungen()->get())
            ->assertActionHidden(TestAction::make('create')->table());
    }

    public function test_kassenumsatz_erfassen_und_fehler_melden(): void
    {
        Livewire::test(UmsaetzeListe::class)
            ->callAction('create', ['konto_id' => $this->kasse->id, 'buchungstag' => '2026-12-01', 'betrag' => 20, 'gegenkonto_name' => 'Kassenwart', 'verwendungszweck' => 'Einlage Wechselgeld'])
            ->assertHasNoFormErrors();
        $this->assertSame(20.0, Umsatz::kassenstand($this->kasse));

        Livewire::test(UmsaetzeListe::class)
            ->callAction('create', ['konto_id' => $this->kasse->id, 'buchungstag' => '2026-12-02', 'betrag' => -25,
                'gegenkonto_name' => 'Kassenwart', 'verwendungszweck' => 'Einkauf Material'])
            ->assertNotified('Nicht gespeichert');

        // Munus 1: Auftraggeber und Verwendungszweck mit mindestens 6 Zeichen
        Livewire::test(UmsaetzeListe::class)
            ->callAction('create', ['konto_id' => $this->kasse->id, 'buchungstag' => '2026-12-02', 'betrag' => 5, 'gegenkonto_name' => 'Max', 'verwendungszweck' => ''])
            ->assertHasFormErrors(['gegenkonto_name' => 'min', 'verwendungszweck' => 'required']);
        $this->assertSame(1, Umsatz::query()->count());

        $umsatz = Umsatz::query()->firstOrFail();
        $umsatz->buchungen()->create(['datum' => '2026-12-01', 'betrag' => 20, 'buchungsart_id' => Buchungsart::EINNAHME,
            'buchungskonto_id' => Buchungskonto::query()->where('titel', 'Spenden allgemein')->value('id')]);
        Livewire::test(UmsaetzeListe::class)->assertActionHidden(TestAction::make(DeleteAction::getDefaultName())->table($umsatz));
    }

    public function test_ohne_buchhaltungsrecht_keine_seite(): void
    {
        $benutzer = Benutzer::factory()->create();
        $this->actingAs($benutzer);
        $this->get(UmsatzResource::getUrl())->assertForbidden();
    }
}

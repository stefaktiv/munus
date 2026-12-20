<?php

namespace Tests\Feature;

use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Buchhaltung\Anmeldungsbuchhaltung;
use App\Filament\Buchhaltung\KalkulationRelationManager;
use App\Filament\Resources\Buchungskonten\Seiten\BuchungskontenVerwalten;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungsjahr;
use App\Models\Buchungskonto;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Rolle;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Livewire\Livewire;
use Tests\TestCase;

class TeilnehmerkontoTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $this->freizeit = Freizeit::query()->create(['titel' => 'Testfreizeit', 'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00',
            'preis' => 290, 'mitarbeiterpreis' => 60, 'anzahlung' => 100,
            'fruehbucherrabatt' => true, 'fruehbucherrabatt_bis' => '2027-01-31', 'fruehbucherpreis' => 260]);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'kassierer')->firstOrFail());
        $this->actingAs($benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function anmeldung(string $vorname, array $daten = []): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id,
            'person_id' => Person::query()->where('vorname', $vorname)->value('id'), ...$daten]);
    }

    /** @return array<int, float> Art => Summe */
    private function buchungen(Anmeldung $anmeldung): array
    {
        return Buchung::query()->where('anmeldung_id', $anmeldung->id)->orderBy('buchungsart_id')->get()
            ->mapWithKeys(fn (Buchung $b): array => [$b->buchungsart_id => (float) $b->betrag])->all();
    }

    public function test_beim_anmelden_entstehen_gebuehren_und_fruehbucherrabatt(): void
    {
        $lena = $this->anmeldung('Lena');
        $this->assertSame([Buchungsart::TEILNEHMERGEBUEHREN => 290.0, Buchungsart::FRUEHBUCHERRABATT => -30.0], $this->buchungen($lena));
        $gebuehr = Buchung::query()->where('anmeldung_id', $lena->id)->where('buchungsart_id', 51)->firstOrFail();
        $this->assertSame('Teilnehmergebühren', $gebuehr->text);
        $this->assertSame('2026-12-10', $gebuehr->datum->toDateString());
        $this->assertSame($this->freizeit->id, $gebuehr->freizeit_id);

        $max = $this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);
        $this->assertSame([Buchungsart::MITARBEITERGEBUEHREN => 60.0], $this->buchungen($max));

        // Zu spät für den Frühbucherrabatt
        $paul = $this->anmeldung('Paul', ['angemeldet_am' => '2027-02-01 09:00']);
        $this->assertSame([Buchungsart::TEILNEHMERGEBUEHREN => 290.0], $this->buchungen($paul));
    }

    public function test_ohne_preis_und_ohne_automatik_keine_buchung(): void
    {
        $this->freizeit->update(['mitarbeiterpreis' => 0]);
        $this->assertSame([], $this->buchungen($this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER])));

        $lena = Teilnehmerkonto::ohneAutomatik(fn (): Anmeldung => $this->anmeldung('Lena'));
        $this->assertSame([], $this->buchungen($lena));
    }

    public function test_aufpreise_der_auswahlmoeglichkeiten(): void
    {
        $option = $this->freizeit->optionen()->create(['titel' => 'Zusatzangebote']);
        $kanu = $option->ressourcen()->create(['titel' => 'Kanutour', 'aufpreis' => 25]);
        $lena = $this->anmeldung('Lena');

        $zuordnung = AnmeldungRessource::query()->create(['anmeldung_id' => $lena->id, 'ressource_id' => $kanu->id]);
        $aufpreis = Buchung::query()->where('anmeldung_id', $lena->id)->where('buchungsart_id', Buchungsart::TEILNEHMERGEBUEHREN_EXTRAKOSTEN)->firstOrFail();
        $this->assertSame('25.00', $aufpreis->betrag);
        $this->assertSame('Zusatzangebote - Kanutour', $aufpreis->text);
        $this->assertSame($kanu->id, $aufpreis->ressource_id);
        $this->assertSame(285.0, Teilnehmerkonto::offen($lena));

        $zuordnung->delete();
        $this->assertSoftDeleted($aufpreis);
        $this->assertSame(260.0, Teilnehmerkonto::offen($lena));

        // Negativer Aufpreis ist ein Rabatt; bei Mitarbeitern eigene Arten
        $ermaessigt = $option->ressourcen()->create(['titel' => 'Ohne Verpflegung', 'aufpreis' => -20]);
        $max = $this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);
        AnmeldungRessource::query()->create(['anmeldung_id' => $lena->id, 'ressource_id' => $ermaessigt->id]);
        AnmeldungRessource::query()->create(['anmeldung_id' => $max->id, 'ressource_id' => $kanu->id]);
        $this->assertSame(-20.0, $this->buchungen($lena)[Buchungsart::RABATT_TEILNEHMERGEBUEHREN]);
        $this->assertSame(25.0, $this->buchungen($max)[Buchungsart::MITARBEITERGEBUEHREN_EXTRAKOSTEN]);
    }

    public function test_abwahl_im_abgeschlossenen_jahr_wird_storniert(): void
    {
        $kanu = $this->freizeit->optionen()->create(['titel' => 'Zusatz'])->ressourcen()->create(['titel' => 'Kanutour', 'aufpreis' => 25]);
        $lena = $this->anmeldung('Lena');
        $zuordnung = AnmeldungRessource::query()->create(['anmeldung_id' => $lena->id, 'ressource_id' => $kanu->id]);
        Buchungsjahr::query()->create(['jahr' => 2026, 'gesperrt' => true]);
        Carbon::setTestNow('2027-01-05 10:00:00');

        $zuordnung->delete();

        $storno = Buchung::query()->where('anmeldung_id', $lena->id)->whereNotNull('storno_von_id')->firstOrFail();
        $this->assertSame('-25.00', $storno->betrag);
        $this->assertSame('2027-01-05', $storno->datum->toDateString());
        $this->assertSame(260.0, Teilnehmerkonto::offen($lena));
    }

    public function test_stand_mit_zahlungen_storno_und_anzahlung(): void
    {
        $lena = $this->anmeldung('Lena');
        $this->assertSame(100.0, Teilnehmerkonto::stand($lena)['anzahlung_offen']);

        Buchung::query()->create(['datum' => '2026-12-10', 'betrag' => 150, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $lena->id]);
        $stand = Teilnehmerkonto::stand($lena);
        $this->assertSame(110.0, $stand['offen']);
        $this->assertSame(0.0, $stand['anzahlung_offen']);

        // Rückzahlung erhöht den offenen Betrag, Stornogebühren mit Zahlung gleichen sich aus
        Buchung::query()->create(['datum' => '2026-12-10', 'betrag' => -50, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_RUECKZAHLUNG, 'anmeldung_id' => $lena->id]);
        $lena->forceFill(['stornierung' => true])->saveQuietly();
        Buchung::query()->create(['datum' => '2026-12-10', 'betrag' => 40, 'buchungsart_id' => Buchungsart::STORNOGEBUEHREN, 'anmeldung_id' => $lena->id]);
        Buchung::query()->create(['datum' => '2026-12-10', 'betrag' => 40, 'buchungsart_id' => Buchungsart::STORNOGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $lena->id]);
        $this->assertSame(160.0, Teilnehmerkonto::offen($lena));

        $offenSql = (float) Anmeldung::query()->whereKey($lena->id)->selectRaw(Teilnehmerkonto::offenSql().' as offen')->value('offen');
        $this->assertSame(160.0, $offenSql);
    }

    public function test_anmeldungsliste_zeigt_offenen_betrag_und_teilnehmerkonto(): void
    {
        $lena = $this->anmeldung('Lena');
        $paul = $this->anmeldung('Paul');
        Buchung::query()->create(['datum' => '2026-12-10', 'betrag' => 260, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $lena->id]);

        Livewire::test(AnmeldungenRelationManager::class, ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->assertCanSeeTableRecords([$lena, $paul])
            ->assertTableColumnFormattedStateSet('offen_betrag', '0,00 €', $lena)
            ->assertTableColumnFormattedStateSet('offen_betrag', '260,00 €', $paul)
            ->filterTable('offen', true)
            ->assertCanSeeTableRecords([$paul])->assertCanNotSeeTableRecords([$lena])
            ->mountAction(TestAction::make('teilnehmerkonto')->table($paul))
            ->assertActionMounted(TestAction::make('teilnehmerkonto')->table($paul));

        Livewire::test(Anmeldungsbuchhaltung::class, ['anmeldungId' => $paul->id])
            ->assertSee(['Frühbucherrabatt', '260,00 €', 'Offen']);
    }

    public function test_buchung_an_der_anmeldung_wie_in_munus1(): void
    {
        $paul = $this->anmeldung('Paul');
        $konto = Livewire::test(Anmeldungsbuchhaltung::class, ['anmeldungId' => $paul->id]);

        // Freizeit und Anmeldung stehen fest; das Vorzeichen bestimmt die Arten (Teilnehmer: 11, 52 bzw. 111, 151, 152).
        $konto->mountAction(TestAction::make('create')->table())
            ->assertMountedActionModalDontSee(['Gebucht auf', 'Verknüpfte Anmeldung', 'Verknüpfte Freizeit'])
            ->fillForm(['betrag' => 100])
            ->assertMountedActionModalSee('11 Teilnehmergebühren Geldeingang')
            ->assertMountedActionModalDontSee('55 ')
            ->fillForm(['datum' => '2026-12-12', 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'text' => 'Bar bezahlt'])
            ->callMountedAction()->assertHasNoFormErrors();

        $buchung = Buchung::query()->where('text', 'Bar bezahlt')->firstOrFail();
        $this->assertSame([$paul->id, $this->freizeit->id, $paul->person_id, 100.0],
            [$buchung->anmeldung_id, $buchung->freizeit_id, $buchung->person_id, (float) $buchung->betrag]);
        $this->assertSame(160.0, Teilnehmerkonto::offen($paul->refresh()));
        $konto->assertSee(['Bar bezahlt', '160,00 €']);

        // Eine Ausgabeart passt nicht zu einem positiven Betrag.
        $konto->callAction(TestAction::make('create')->table(), ['datum' => '2026-12-12', 'betrag' => 20, 'buchungsart_id' => 111])
            ->assertHasFormErrors(['buchungsart_id']);

        // Bearbeiten in derselben Maske
        Livewire::test(Anmeldungsbuchhaltung::class, ['anmeldungId' => $paul->id])->callAction(TestAction::make('edit')->table($buchung), ['text' => 'Bar bezahlt (Quittung)'])->assertHasNoFormErrors();
        $this->assertSame('Bar bezahlt (Quittung)', $buchung->refresh()->text);
    }

    public function test_ohne_buchhaltungsrecht_kein_teilnehmerkonto(): void
    {
        $paul = $this->anmeldung('Paul');
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($benutzer);

        Livewire::test(AnmeldungenRelationManager::class, ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->assertTableColumnHidden('offen_betrag')
            ->assertActionHidden(TestAction::make('teilnehmerkonto')->table($paul));
    }

    public function test_kostenrahmen_im_kontenrahmen(): void
    {
        $porto = Buchungskonto::query()->where('titel', 'Portokosten')->firstOrFail();
        $buchen = fn (string $datum, float $betrag, int $art) => Buchung::query()->create(['datum' => $datum, 'betrag' => $betrag,
            'buchungsart_id' => $art, 'buchungskonto_id' => $porto->id]);
        $buchen('2026-01-01', -200, Buchungsart::KOSTENRAHMEN);
        $buchen('2026-03-05', -120, Buchungsart::AUSGABE);
        $buchen('2026-06-05', -110, Buchungsart::AUSGABE);
        $buchen('2025-06-05', -999, Buchungsart::AUSGABE);

        Livewire::test(BuchungskontenVerwalten::class)
            ->assertTableColumnFormattedStateSet('kostenrahmen', '-200,00 €', $porto)
            ->assertTableColumnFormattedStateSet('ist', '-230,00 €', $porto)
            ->assertTableColumnFormattedStateSet('abweichung', '-30,00 €', $porto)
            ->filterTable('jahr', '2025')
            ->assertTableColumnFormattedStateSet('ist', '-999,00 €', $porto)
            ->assertTableColumnStateSet('abweichung', null, $porto);
    }

    public function test_kalkulation_rechnet_planwerte_hoch(): void
    {
        $this->anmeldung('Lena');
        $this->anmeldung('Paul');
        $this->anmeldung('Jonas', ['absage' => true]);
        $this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);
        $plan = fn (int $art, float $betrag) => Buchung::query()->create(['datum' => '2026-10-01', 'betrag' => $betrag, 'buchungsart_id' => $art,
            'freizeit_id' => $this->freizeit->id, 'text' => 'Plan '.$art]);
        $proTeilnehmer = $plan(131, -45);
        $plan(132, -30);
        $plan(134, -350);
        $plan(34, 300);

        $this->assertSame(2, KalkulationRelationManager::anzahl($this->freizeit, 1));
        $this->assertSame(-90.0, KalkulationRelationManager::gesamt($proTeilnehmer->load('buchungsart'), $this->freizeit));
        $summen = KalkulationRelationManager::summen($this->freizeit);
        // −90 − 30 − 350 + 300
        $this->assertSame(-170.0, $summen['plan']);
        // 2 × 290 − 2 × 30 Frühbucherrabatt + 60 Mitarbeitergebühr; die abgesagte Anmeldung zahlt nichts
        $this->assertSame(580.0, $summen['gebuehren']);

        Livewire::test(KalkulationRelationManager::class, ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->assertCanSeeTableRecords([$proTeilnehmer])
            ->assertTableColumnFormattedStateSet('gesamt', '-90,00 €', $proTeilnehmer)
            ->assertCanNotSeeTableRecords(Buchung::query()->whereNotNull('anmeldung_id')->get())
            ->callTableAction('create', data: ['buchungsart_id' => Buchungsart::KOSTENVORANSCHLAG, 'datum' => '2026-10-02', 'betrag' => -80,
                'zuordnung' => 'freizeit', 'freizeit_id' => $this->freizeit->id, 'text' => 'Bastelmaterial'])
            ->assertHasNoTableActionErrors();
        $this->assertSame(-250.0, KalkulationRelationManager::summen($this->freizeit)['plan']);
    }
}

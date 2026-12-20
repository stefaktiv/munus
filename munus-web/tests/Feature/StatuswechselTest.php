<?php

namespace Tests\Feature;

use App\Briefe\Bestaetigung;
use App\Briefe\Schreiben;
use App\Briefe\Versand;
use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Pages\Einstellungen;
use App\Filament\Resources\Anmeldungen\AnmeldungResource;
use App\Filament\Resources\Anmeldungen\Seiten\AnmeldungBearbeiten;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Freizeiten\Statuswechsel;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Einstellung;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Rolle;
use App\Versand\Empfaengerauswahl;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Statuswechsel einer Anmeldung mit den Buchungen wie in Munus 1
 * (Prod_Update_PersFZ_Statusänderung) und die Seite der Anmeldung.
 */
class StatuswechselTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $this->freizeit = Freizeit::query()->create(['titel' => 'Testfreizeit', 'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00',
            'preis' => 290, 'mitarbeiterpreis' => 60, 'anzahlung' => 100, 'teilnehmer_max' => 1,
            'fruehbucherrabatt' => true, 'fruehbucherrabatt_bis' => '2027-01-31', 'fruehbucherpreis' => 260]);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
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

    /** Gültige Buchungen (ohne Löschvermerk), Summe je Art. @return array<int, float> */
    private function buchungen(Anmeldung $anmeldung): array
    {
        return Buchung::query()->where('anmeldung_id', $anmeldung->id)->get()
            ->groupBy('buchungsart_id')->map(fn ($b): float => round((float) $b->sum('betrag'), 2))
            ->filter(fn (float $s): bool => $s != 0)->sortKeys()->all();
    }

    public function test_stornogebuehr_nach_staffel(): void
    {
        $lena = $this->anmeldung('Lena');
        $this->assertSame(29.0, Statuswechsel::stornogebuehr($lena, Carbon::parse('2026-12-10')));   // über 59 Tage: 10 %
        $this->assertSame(58.0, Statuswechsel::stornogebuehr($lena, Carbon::parse('2027-05-15')));   // 47 Tage: 20 %
        $this->assertSame(116.0, Statuswechsel::stornogebuehr($lena, Carbon::parse('2027-06-12')));  // 19 Tage: 40 %
        $this->assertSame(174.0, Statuswechsel::stornogebuehr($lena, Carbon::parse('2027-06-20')));  // 11 Tage: 60 %
        $this->assertSame(232.0, Statuswechsel::stornogebuehr($lena, Carbon::parse('2027-06-28')));  // 3 Tage: 80 %
        $this->assertSame(232.0, Statuswechsel::stornogebuehr($lena, Carbon::parse('2027-07-05')));  // nach Beginn: 80 %

        // Eigene Staffel aus den Einstellungen
        Einstellung::setzen(Statuswechsel::EINSTELLUNG_STAFFEL, [['tage' => 30, 'prozent' => 0], ['tage' => 0, 'prozent' => 50]]);
        $this->assertSame(0.0, Statuswechsel::stornogebuehr($lena, Carbon::parse('2026-12-10')));
        $this->assertSame(145.0, Statuswechsel::stornogebuehr($lena, Carbon::parse('2027-06-20')));
    }

    public function test_stornieren_bucht_stornogebuehr_statt_gebuehren(): void
    {
        $lena = $this->anmeldung('Lena');
        Buchung::query()->create(['datum' => '2026-12-10', 'betrag' => 100, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG,
            'anmeldung_id' => $lena->id, 'text' => 'Anzahlung']);

        Livewire::test(AnmeldungenRelationManager::class, ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->callAction(TestAction::make('stornieren')->table($lena), ['stornierung_am' => '2027-06-12', 'gebuehr' => 116])
            ->assertHasNoFormErrors();

        $lena->refresh();
        $this->assertSame('storniert', $lena->stand());
        $this->assertSame([Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG => 100.0, Buchungsart::STORNOGEBUEHREN => 116.0], $this->buchungen($lena));
        $this->assertSame(16.0, Teilnehmerkonto::offen($lena));

        // Stornodatum ändern: Gebühr neu nach der Staffel
        Statuswechsel::stornodatumAendern($lena, Carbon::parse('2027-06-28'));
        $this->assertSame(232.0, $this->buchungen($lena->refresh())[Buchungsart::STORNOGEBUEHREN]);

        // Wieder aufnehmen: Stornogebühr weg, Gebühren und Frühbucherrabatt wie beim Anmelden
        $this->assertFalse(Statuswechsel::wiederaufnehmen($lena));
        $this->assertSame([Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG => 100.0, Buchungsart::TEILNEHMERGEBUEHREN => 290.0,
            Buchungsart::FRUEHBUCHERRABATT => -30.0], $this->buchungen($lena->refresh()));
    }

    public function test_stornieren_aus_kulanz_ohne_gebuehr(): void
    {
        $lena = $this->anmeldung('Lena');
        Statuswechsel::stornieren($lena, Carbon::parse('2026-12-10'), 0);
        $this->assertSame([], $this->buchungen($lena->refresh()));
        $this->assertTrue($lena->stornierung);
    }

    public function test_absage_entfernt_gebuehren_und_guthaben_bleibt(): void
    {
        $lena = $this->anmeldung('Lena');
        Buchung::query()->create(['datum' => '2026-12-10', 'betrag' => 50, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG,
            'anmeldung_id' => $lena->id, 'text' => 'Anzahlung']);

        Statuswechsel::absagen($lena, Carbon::parse('2026-12-11'), 'Freizeit zu klein');
        $lena->refresh();
        $this->assertSame('abgesagt', $lena->stand());
        $this->assertSame('Freizeit zu klein', $lena->absage_grund);
        $this->assertSame(-50.0, Teilnehmerkonto::offen($lena));
    }

    public function test_warteliste_ohne_gebuehren_und_nachruecken_bucht(): void
    {
        $lena = $this->anmeldung('Lena');
        // Freizeit voll: Paul kommt beim Anlegen auf die Warteliste und zahlt nichts
        $paul = $this->anmeldung('Paul', ['warteliste' => true]);
        $this->assertSame([], $this->buchungen($paul));

        Statuswechsel::aufWarteliste($lena);
        $this->assertSame([], $this->buchungen($lena->refresh()));

        Statuswechsel::nachruecken($paul);
        $this->assertSame([Buchungsart::TEILNEHMERGEBUEHREN => 290.0, Buchungsart::FRUEHBUCHERRABATT => -30.0], $this->buchungen($paul->refresh()));
        // Doppeltes Nachrücken bucht nicht doppelt
        Statuswechsel::nachruecken($paul);
        $this->assertSame([Buchungsart::TEILNEHMERGEBUEHREN => 290.0, Buchungsart::FRUEHBUCHERRABATT => -30.0], $this->buchungen($paul->refresh()));
    }

    public function test_status_teilnehmer_und_mitarbeiter(): void
    {
        $max = $this->anmeldung('Max', ['status' => Anmeldung::STATUS_MITARBEITER, 'aufgaben' => [Anmeldung::AUFGABE_FREIZEITLEITER]]);
        $this->assertSame([Buchungsart::MITARBEITERGEBUEHREN => 60.0], $this->buchungen($max));

        // Zum Teilnehmer: Aufgaben weg, Teilnehmergebühren (Platz ist frei)
        $this->assertFalse(Statuswechsel::statusAendern($max, Anmeldung::STATUS_TEILNEHMER));
        $max->refresh();
        $this->assertNull($max->aufgaben);
        $this->assertSame([Buchungsart::TEILNEHMERGEBUEHREN => 290.0, Buchungsart::FRUEHBUCHERRABATT => -30.0], $this->buchungen($max));

        // Zurück zum Mitarbeiter: Mitarbeitergebühren, nie auf der Warteliste
        Statuswechsel::statusAendern($max, Anmeldung::STATUS_MITARBEITER);
        $this->assertSame([Buchungsart::MITARBEITERGEBUEHREN => 60.0], $this->buchungen($max->refresh()));

        // Freizeit voll: Mitarbeiter wird Teilnehmer und kommt auf die Warteliste
        $this->anmeldung('Lena');
        $this->assertTrue(Statuswechsel::statusAendern($max, Anmeldung::STATUS_TEILNEHMER));
        $this->assertTrue($max->refresh()->warteliste);
        $this->assertSame([], $this->buchungen($max));
    }

    public function test_passende_schreiben(): void
    {
        $lena = $this->anmeldung('Lena');
        $passend = Schreiben::passend($lena);
        $this->assertContains(Schreiben::ANMELDUNG, $passend);
        $this->assertContains(Schreiben::ANZAHLUNG, $passend);
        $this->assertNotContains(Schreiben::ZAHLUNG, $passend);
        $this->assertNotContains(Schreiben::STORNIERUNG, $passend);

        Statuswechsel::stornieren($lena, Carbon::parse('2026-12-10'));
        $passend = Schreiben::passend($lena->refresh());
        $this->assertContains(Schreiben::STORNIERUNG, $passend);
        $this->assertNotContains(Schreiben::ANMELDUNG, $passend);
        $this->assertNotContains(Schreiben::FREIZEITTICKET, $passend);

        // Zwei Wochen vor Beginn: Zahlungsaufforderung statt Erinnerung
        $paul = $this->anmeldung('Paul');
        Carbon::setTestNow('2027-06-20 10:00:00');
        $passend = Schreiben::passend($paul);
        $this->assertContains(Schreiben::ZAHLUNG, $passend);
        $this->assertNotContains(Schreiben::ERINNERUNG, $passend);
        $this->assertNotContains(Schreiben::ANZAHLUNG, $passend);
    }

    public function test_seite_der_anmeldung(): void
    {
        $lena = $this->anmeldung('Lena');

        Livewire::test(AnmeldungBearbeiten::class, ['record' => $lena->id])
            ->assertOk()
            ->assertSee('Lena')
            ->assertSee('Testfreizeit')
            ->assertSee('Teilnehmerkonto')
            ->assertSee('Anmeldebestätigung')
            ->fillForm(['hinweistext' => 'Kommt mit dem Zug'])
            ->call('save')
            ->assertHasNoFormErrors()
            ->callAction('stornieren', ['stornierung_am' => '2026-12-10', 'gebuehr' => 29])
            ->assertSee('storniert')
            ->assertSee('Stornierungsbestätigung');

        $lena->refresh();
        $this->assertSame('Kommt mit dem Zug', $lena->hinweistext);
        $this->assertSame('storniert', $lena->stand());
        $this->assertSame(29.0, $this->buchungen($lena)[Buchungsart::STORNOGEBUEHREN]);

        // Ein Klick in der Teilnehmerliste führt hierher
        $this->get(AnmeldungResource::getUrl('bearbeiten', ['record' => $lena]))->assertOk();
    }

    public function test_schriftliche_anmeldung_uebersicht_und_link_anmahnen(): void
    {
        $lena = $this->anmeldung('Lena', ['angemeldet_am' => '2026-12-01']);
        $anna = $this->anmeldung('Anna', ['angemeldet_am' => '2026-12-01', 'status' => Anmeldung::STATUS_MITARBEITER]);

        $passend = Schreiben::passend($lena);
        $this->assertContains(Schreiben::SCHRIFTLICH, $passend);
        $this->assertContains(Schreiben::UEBERSICHT, $passend);
        $this->assertNotContains(Schreiben::LINK_MAHNEN, $passend);

        // Bestätigung per Mail mit Link, Empfang noch nicht bestätigt
        $lena->forceFill(['teilnahmebestaetigung' => true, 'teilnahmebestaetigung_am' => '2026-12-05', 'bestaetigungscode' => 'abc'])->save();
        $passend = Schreiben::passend($lena->refresh());
        $this->assertNotContains(Schreiben::SCHRIFTLICH, $passend);
        $this->assertContains(Schreiben::LINK_MAHNEN, $passend);
        $this->assertStringContainsString('am 05.12.2026', implode("\n", Bestaetigung::erstellen($lena, Schreiben::LINK_MAHNEN)->absaetze));
        $lena->forceFill(['empfang_bestaetigt_am' => now()])->save();
        $this->assertNotContains(Schreiben::LINK_MAHNEN, Schreiben::passend($lena->refresh()));

        // Übersichtsblatt: alle Angaben ohne QR-Code
        $uebersicht = Bestaetigung::erstellen($lena, Schreiben::UEBERSICHT)->absaetze[1];
        $this->assertNull($uebersicht['qr']);
        $felder = array_column($uebersicht['ticket'], 1, 0);
        $this->assertStringStartsWith('bestätigt am 05.12.2026', $felder['Stand']);
        $this->assertSame('fehlt noch', $felder['Einverständniserklärung']);
        $this->assertArrayHasKey('Noch offen', $felder);

        // Formular: unter 18 Einverständniserklärung, sonst verbindliche Anmeldung
        $html = fn (Anmeldung $a): string => view('versand.bestaetigung', ['briefe' => collect([Bestaetigung::erstellen($a, Schreiben::SCHRIFTLICH)]),
            'verband' => null, 'verbandZeilen' => null, 'benutzer' => auth()->user(), 'unterschrift' => null,
            'anschriften' => [Empfaengerauswahl::person($a->person)]])->render();
        $this->assertStringContainsString('Einverständniserklärung der Erziehungsberechtigten', $html($lena));
        $erwachsen = $html($anna);
        $this->assertStringContainsString('Verbindliche Anmeldung', $erwachsen);
        $this->assertStringContainsString('Hiermit melde ich mich als Mitarbeiter verbindlich', $erwachsen);
        $this->assertStringNotContainsString('Erziehungsberechtigten', $erwachsen);
        $this->assertStringStartsWith('%PDF', Versand::pdf(collect([$anna, $lena]), Schreiben::UEBERSICHT, auth()->user()));
    }

    public function test_stornostaffel_in_den_einstellungen(): void
    {
        $this->assertSame(Statuswechsel::STAFFEL, array_map(fn ($s) => ['tage' => $s['tage'], 'prozent' => (int) $s['prozent']], Statuswechsel::staffel()));

        Livewire::test(Einstellungen::class)
            ->set('data.stornostaffel', [['tage' => 0, 'prozent' => 50], ['tage' => 30, 'prozent' => 0]])
            ->call('speichern')
            ->assertHasNoFormErrors();

        $this->assertSame([['tage' => 30, 'prozent' => 0.0], ['tage' => 0, 'prozent' => 50.0]], Statuswechsel::staffel());
        $this->assertSame(0.0, Statuswechsel::prozent(45));
        $this->assertSame(50.0, Statuswechsel::prozent(10));
    }
}

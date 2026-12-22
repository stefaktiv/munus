<?php

namespace Tests\Feature;

use App\Briefe\Bestaetigung;
use App\Briefe\Schreiben;
use App\Briefe\Versand;
use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Pages\OffeneVorgaenge;
use App\Filament\Widgets\OffeneVorgaenge as Widget;
use App\Freizeiten\OffeneVorgaenge as Vorgaenge;
use App\Listen\Buchhaltung\TeilnehmerlisteBezahldaten;
use App\Mail\SerienmailNachricht;
use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Einstellung;
use App\Models\Freizeit;
use App\Models\Konto;
use App\Models\Person;
use App\Models\Ressource;
use App\Models\Rolle;
use App\Models\Verband;
use App\Versand\Druck;
use App\Versand\Serienmail;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Mail;
use Livewire\Livewire;
use Tests\TestCase;

class OffeneVorgaengeTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    private Benutzer $benutzer;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-12 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $verband = Verband::query()->create(['name' => 'Musterjugendverband e.V.']);
        Einstellung::setzen(Druck::EINSTELLUNG_ABSENDER, $verband->id);
        $verband->konten()->attach(Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'iban' => 'DE89370400440532013000', 'bank' => 'Musterbank']));
        $this->freizeit = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'titel_geschlecht' => 'die', 'art' => 1000, 'ort' => 'Musterstadt',
            'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00', 'preis' => 290, 'anzahlung' => 50]);
        $this->benutzer = Benutzer::factory()->create(['vorname' => 'Admin', 'nachname' => 'Munus']);
        $this->benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($this->benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function anmelden(string $vorname, array $daten = []): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => Person::query()->where('vorname', $vorname)->value('id'),
            'angemeldet_am' => '2026-11-20 12:00', ...$daten]);
    }

    private function zahlen(Anmeldung $anmeldung, float $betrag): void
    {
        Buchung::query()->create(['datum' => '2026-12-01', 'betrag' => $betrag, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $anmeldung->id]);
    }

    /** @return list<string> */
    private function vornamen(string $art): array
    {
        return Vorgaenge::abfrage($art)->with('person')->get()->map(fn (Anmeldung $a): string => $a->person->vorname)->sort()->values()->all();
    }

    private function text(Anmeldung $anmeldung, string $schluessel): string
    {
        $brief = Bestaetigung::erstellen($anmeldung->fresh(), $schluessel);

        return implode("\n", array_map(fn ($a) => is_array($a) ? json_encode($a, JSON_UNESCAPED_UNICODE) : $a, $brief->absaetze));
    }

    public function test_uebersichten(): void
    {
        $paul = $this->anmelden('Paul');
        $lena = $this->anmelden('Lena', ['elternbestaetigung' => true]);
        $max = $this->anmelden('Max', ['teilnahmebestaetigung' => true, 'teilnahmebestaetigung_am' => '2026-11-25']);
        $erika = $this->anmelden('Erika', ['teilnahmebestaetigung' => true, 'teilnahmebestaetigung_am' => '2026-12-05']);
        $anna = $this->anmelden('Anna', ['teilnahmebestaetigung' => true, 'teilnahmebestaetigung_am' => '2026-11-01', 'teilnahmebestaetigung_per_post' => true]);
        $jonas = $this->anmelden('Jonas', ['stornierung' => true, 'stornierung_am' => '2026-12-01']);

        $this->assertSame(['Paul'], $this->vornamen('eltern'));
        $this->assertSame(['Max'], $this->vornamen('postversand'));

        $this->zahlen($lena, 290);
        $this->zahlen($erika, 300);
        Teilnehmerkonto::forderungenEntfernen($jonas, 'Stornierung');
        Buchung::query()->create(['datum' => '2026-12-01', 'betrag' => 40, 'buchungsart_id' => Buchungsart::STORNOGEBUEHREN, 'anmeldung_id' => $jonas->id]);
        $this->assertSame(['Anna', 'Max', 'Paul'], $this->vornamen('zahlungen'));
        $this->assertSame(['Erika'], $this->vornamen('rueckzahlungen'));
        $this->assertSame(['Jonas'], $this->vornamen('stornokosten'));

        // Vergangene Freizeiten zählen bei den Zahlungen in der Voreinstellung nicht mit.
        $this->assertSame(['eltern' => 1, 'postversand' => 1, 'zahlungen' => 3, 'rueckzahlungen' => 1, 'stornokosten' => 1], Vorgaenge::anzahlen($this->benutzer));
        Carbon::setTestNow('2027-08-01 10:00:00');
        $this->assertSame(0, Vorgaenge::anzahlen($this->benutzer)['zahlungen']);
        $this->assertSame(0, Vorgaenge::anzahlen($this->benutzer)['eltern']);

        // Ohne Buchhaltungsrecht nur die ersten beiden
        $mitarbeiter = Benutzer::factory()->create();
        $mitarbeiter->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->assertSame(['eltern', 'postversand'], Vorgaenge::erlaubteArten($mitarbeiter));
    }

    public function test_mahnstufen(): void
    {
        $max = $this->anmelden('Max');
        Versand::vermerken($max, Schreiben::ERINNERUNG, true);
        $this->assertSame([1, '2026-12-12'], [$max->fresh()->mahnstufe, $max->fresh()->angemahnt_am->toDateString()]);

        Carbon::setTestNow('2026-12-28 10:00:00');
        $text = $this->text($max, Schreiben::MAHNUNG);
        $this->assertStringContainsString('haben wir Dich am 12.12.2026 an die Zahlung erinnert', $text);
        $this->assertStringContainsString('offen sind noch 290,00 €', $text);
        $this->assertNotNull(Bestaetigung::erstellen($max->fresh(), Schreiben::MAHNUNG)->girocode);
        Versand::vermerken($max->fresh(), Schreiben::MAHNUNG, true);
        Versand::vermerken($max->fresh(), Schreiben::ERINNERUNG, true);
        $this->assertSame([2, '2026-12-28'], [$max->fresh()->mahnstufe, $max->fresh()->angemahnt_am->toDateString()]);

        $zeile = collect((new TeilnehmerlisteBezahldaten($this->freizeit))->datensaetze())->firstWhere('Vorname', 'Max');
        $this->assertSame(['2', '28.12.2026'], [$zeile['Mahnstufe'], $zeile['Angemahnt am']]);
        $this->assertStringContainsString('Angemahnt am', implode('|', array_map(fn ($s) => $s->titel, (new TeilnehmerlisteBezahldaten($this->freizeit))->spalten())));
    }

    public function test_freizeitticket_und_formular(): void
    {
        $paul = $this->anmelden('Paul');
        $this->zahlen($paul, 100);
        $brief = Bestaetigung::erstellen($paul, Schreiben::FREIZEITTICKET);
        $ticket = collect($brief->absaetze)->first(fn ($a) => is_array($a) && isset($a['ticket']));
        $felder = array_column($ticket['ticket'], 1, 0);
        $this->assertSame('Paul Mustermann, geboren am 01.02.2011', $felder['Name']);
        $this->assertSame('Sommerfreizeit in Musterstadt (Nr. '.$this->freizeit->id.')', $felder['Freizeit']);
        $this->assertSame('100,00 €', $felder['Insgesamt bezahlt']);
        $this->assertSame('190,00 €, fällig bis 11.06.2027', $felder['Noch offen']);
        $this->assertStringContainsString('Einverständniserklärung', $ticket['hinweise'][0]);
        $this->assertStringStartsWith('data:image/', $ticket['qr']);

        // Formular: bei Minderjährigen ohne Elternbestätigung und immer bei der Anforderung
        $this->assertSame('meinen Sohn', $brief->formular['kind']);
        $this->assertStringContainsString('Das Formular liegt diesem Schreiben bei.', $this->text($paul, Schreiben::ANMELDUNG));
        $paul->update(['elternbestaetigung' => true]);
        $this->assertNull(Bestaetigung::erstellen($paul->fresh(), Schreiben::ANMELDUNG)->formular);
        $this->assertNotNull(Bestaetigung::erstellen($paul->fresh(), Schreiben::ELTERN_ANFORDERN)->formular);
        $this->assertNull(Bestaetigung::erstellen($this->anmelden('Max'), Schreiben::ANMELDUNG)->formular);

        $pdf = Versand::pdf(collect([$paul->fresh(), $this->anmelden('Lena')]), Schreiben::FREIZEITTICKET, $this->benutzer);
        $this->assertStringStartsWith('%PDF', $pdf);
    }

    public function test_gruppenanmeldung_mit_kopie_an_den_gruppenleiter(): void
    {
        $gruppe = Ressource::query()->create(['freizeit_id' => $this->freizeit->id, 'kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Jungschar Nord',
            'person_id' => Person::query()->where('vorname', 'Erika')->value('id')]);
        $paul = $this->anmelden('Paul', ['gruppenanmeldung' => true]);
        AnmeldungRessource::query()->create(['anmeldung_id' => $paul->id, 'ressource_id' => $gruppe->id]);

        $text = $this->text($paul, Schreiben::ANMELDUNG);
        $this->assertStringContainsString('wir haben am 20.11.2026 über Deinen Gruppenleiter Erika Mustermann Deine Anmeldung', $text);
        $this->assertStringContainsString('Bitte gib die unterschriebene Erklärung bis zum 26.12.2026 bei Deinem Gruppenleiter Erika Mustermann ab.', $text);
        $this->assertStringContainsString('Gruppenleiter Erika Mustermann abgeben', Bestaetigung::erstellen($paul->fresh(), Schreiben::ANMELDUNG)->formular['rueckgabe']);
        $this->assertStringContainsString('"Gruppe","Jungschar Nord"', $this->text($paul, Schreiben::FREIZEITTICKET));

        // Paul hat keine eigene E-Mail-Adresse; Max bekommt die Mail, Erika eine Kopie.
        $max = $this->anmelden('Max');
        AnmeldungRessource::query()->create(['anmeldung_id' => $max->id, 'ressource_id' => $gruppe->id]);
        $this->assertSame('erika.mustermann@example.org', Versand::gruppenleiterMail($max->fresh()));
        $versand = Versand::mailAnlegen(collect([$max->fresh()]), Schreiben::ANMELDUNG, $this->benutzer, false, true);
        $this->assertSame('erika.mustermann@example.org', $versand->empfaenger()->sole()->kopie_an);

        Mail::fake();
        Serienmail::paket($versand);
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m) => $m->hasTo('max.mustermann@example.org')
            && $m->hasCc('erika.mustermann@example.org'));
    }

    public function test_oberflaeche(): void
    {
        $max = $this->anmelden('Max', ['teilnahmebestaetigung' => true, 'teilnahmebestaetigung_am' => '2026-11-25']);
        $paul = $this->anmelden('Paul');

        Livewire::test(OffeneVorgaenge::class)
            ->assertSet('activeTab', 'eltern')
            ->assertCanSeeTableRecords([$paul])->assertCanNotSeeTableRecords([$max])
            ->selectTableRecords([$paul->id])
            ->callAction(TestAction::make('elternbestaetigungLiegtVor')->table()->bulk())
            ->assertHasNoActionErrors();
        $this->assertTrue($paul->fresh()->elternbestaetigung);

        Livewire::withQueryParams(['activeTab' => 'postversand'])->test(OffeneVorgaenge::class)
            ->assertCanSeeTableRecords([$max])
            ->selectTableRecords([$max->id])
            ->callAction(TestAction::make('perPost')->table()->bulk())
            ->assertHasNoActionErrors();
        $this->assertTrue($max->fresh()->teilnahmebestaetigung_per_post);

        Livewire::withQueryParams(['activeTab' => 'zahlungen'])->test(OffeneVorgaenge::class)
            ->assertCanSeeTableRecords([$max, $paul])
            ->assertSee('290,00 €')
            ->selectTableRecords([$max->id])
            ->callAction(TestAction::make('bestaetigungen')->table()->bulk(), ['schreiben' => Schreiben::ERINNERUNG, 'ausgabe' => 'pdf', 'vermerken' => true])
            ->assertHasNoActionErrors()->assertFileDownloaded();
        $this->assertSame(1, $max->fresh()->mahnstufe);

        Livewire::test(Widget::class)->assertSee('Offene Zahlungen')->assertSee('Bestätigungen für den Postversand');
    }
}

<?php

namespace Tests\Feature;

use App\Briefe\Bestaetigung;
use App\Briefe\Schreiben;
use App\Briefe\Versand;
use App\Briefe\Vorgaben;
use App\Filament\Resources\Brieftexte\BrieftextResource;
use App\Filament\Resources\Brieftexte\Seiten\BrieftexteVerwalten;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Brieftext;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Einstellung;
use App\Models\Freizeit;
use App\Models\Konto;
use App\Models\Mailversand;
use App\Models\Person;
use App\Models\Rolle;
use App\Models\Verband;
use App\Versand\Druck;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\EditAction;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Livewire\Livewire;
use Tests\TestCase;

class BestaetigungenTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $verband = Verband::query()->create(['name' => 'Musterjugendverband e.V.']);
        Einstellung::setzen(Druck::EINSTELLUNG_ABSENDER, $verband->id);
        $verband->konten()->attach(Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'iban' => 'DE89370400440532013000', 'bank' => 'Musterbank']));
        $this->freizeit = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'titel_geschlecht' => 'die', 'art' => 1000, 'ort' => 'Musterstadt',
            'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00', 'preis' => 290, 'anzahlung' => 50, 'mitarbeiterpreis' => 60]);
        $benutzer = Benutzer::factory()->create(['vorname' => 'Admin', 'nachname' => 'Munus']);
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function anmelden(string $vorname, array $daten = []): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => Person::query()->where('vorname', $vorname)->value('id'),
            'angemeldet_am' => '2026-12-01 12:00', ...$daten]);
    }

    private function text(Anmeldung $anmeldung, string $schluessel): string
    {
        $brief = Bestaetigung::erstellen($anmeldung, $schluessel);

        return $brief->betreff."\n".$brief->werte['Anrede']."\n".implode("\n", array_map(fn ($a) => is_array($a) ? 'Tabelle' : $a, $brief->absaetze));
    }

    public function test_anmeldebestaetigung_mit_anzahlung_elternbestaetigung_und_girocode(): void
    {
        $paul = $this->anmelden('Paul');
        $brief = Bestaetigung::erstellen($paul, Schreiben::ANMELDUNG);
        $text = $this->text($paul, Schreiben::ANMELDUNG);

        $this->assertSame("Anmeldebestätigung zur Sommerfreizeit in Musterstadt (Anmeldung {$paul->id})", $brief->betreff);
        $this->assertSame('Lieber Paul', $brief->werte['Anrede']);
        $this->assertStringContainsString('wir haben am 01.12.2026 Deine Anmeldung zur Sommerfreizeit vom 01.07.2027 bis 10.07.2027 in Musterstadt erhalten.', $text);
        $this->assertStringContainsString('Da Du zu Beginn der Freizeit noch nicht volljährig bist', $text);
        $this->assertStringContainsString('Bitte überweise die Anzahlung von 50,00 € bis zum 17.12.2026 und den restlichen Betrag von 240,00 € bis spätestens 11.06.2027.', $text);
        $this->assertStringContainsString("„Anmeldung {$paul->id} Paul Mustermann“", $text);
        $this->assertStringContainsString('GiroCode', $text);
        $this->assertStringNotContainsString('{', $text);
        $this->assertStringStartsWith('data:image/', (string) $brief->girocode);
        $this->assertSame(290.0, $brief->girocodeBetrag);
        $this->assertSame('DE89370400440532013000', $brief->konto?->iban);

        // Mit Elternbestätigung entfällt der Absatz; bei Barzahlung gibt es keinen GiroCode.
        $paul->update(['elternbestaetigung' => true]);
        $this->freizeit->update(['bestaetigungsart' => Bestaetigung::ZAHLWEISE_BAR]);
        $text = $this->text($paul->fresh(), Schreiben::ANMELDUNG);
        $this->assertStringNotContainsString('volljährig', $text);
        $this->assertStringContainsString('Den Betrag von 290,00 € bezahlst Du bitte bar.', $text);
        $this->assertNull(Bestaetigung::erstellen($paul->fresh(), Schreiben::ANMELDUNG)->girocode);
    }

    public function test_fristen_kurz_vor_beginn(): void
    {
        $max = $this->anmelden('Max');
        Carbon::setTestNow('2027-06-06 10:00:00'); // 25 Tage vor Beginn
        $this->assertStringContainsString('Bitte überweise den Betrag von 290,00 € bis spätestens 13.06.2027.', $this->text($max, Schreiben::ANMELDUNG));
        Carbon::setTestNow('2027-06-25 10:00:00');
        $this->assertStringContainsString('Bitte überweise den Betrag von 290,00 € umgehend.', $this->text($max, Schreiben::ANMELDUNG));

        // Bezahlt: kein Zahlungstext, kein GiroCode
        Buchung::query()->create(['datum' => '2027-06-25', 'betrag' => 290, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $max->id]);
        $this->assertStringNotContainsString('überweise', $this->text($max, Schreiben::ANMELDUNG));
        $this->assertNull(Bestaetigung::erstellen($max, Schreiben::ANMELDUNG)->girocode);
    }

    public function test_sie_form(): void
    {
        Brieftext::fuer(Schreiben::ANMELDUNG)->update(['anrede' => 'sie', ...Vorgaben::fuer(Schreiben::ANMELDUNG, 'sie')]);
        $text = $this->text($this->anmelden('Max'), Schreiben::ANMELDUNG);
        $this->assertStringContainsString('Sehr geehrter Herr Mustermann', $text);
        $this->assertStringContainsString('Ihre Anmeldung zur Sommerfreizeit', $text);
        $this->assertStringContainsString('Bitte überweisen Sie die Anzahlung', $text);
        $this->assertStringNotContainsString(' Du ', $text);
        $this->assertStringContainsString('Sehr geehrte Frau Mustermann', $this->text($this->anmelden('Erika'), Schreiben::ANMELDUNG));
    }

    public function test_warteliste_stornierung_und_zahlungsuebersicht(): void
    {
        $this->anmelden('Erika', ['warteliste' => true, 'angemeldet_am' => '2026-11-30 12:00']);
        $max = $this->anmelden('Max', ['warteliste' => true]);
        $this->assertStringContainsString('Vor Dir steht noch eine Person auf der Warteliste.', $this->text($max, Schreiben::WARTELISTE));

        $paul = $this->anmelden('Paul');
        Buchung::query()->create(['datum' => '2026-12-05', 'betrag' => 100, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $paul->id]);
        $uebersicht = Bestaetigung::erstellen($paul, Schreiben::ZAHLUNGEN)->absaetze[1];
        $this->assertIsArray($uebersicht);
        $this->assertSame(['Noch offen', '190,00 €'], $uebersicht['summe']);
        $this->assertContains('-100,00 €', array_column($uebersicht['tabelle'], 2));

        $paul->update(['stornierung' => true]);
        $this->assertStringContainsString('Für die Stornierung fallen keine Kosten an.', $this->text($paul->fresh(), Schreiben::STORNIERUNG));
        $this->assertSame('zum Zeltlager', Bestaetigung::zurFreizeit(new Freizeit(['titel' => 'Zeltlager', 'titel_geschlecht' => 'das'])));
        $this->assertSame('zur Freizeit „Kurs“', Bestaetigung::zurFreizeit(new Freizeit(['titel' => 'Kurs'])));
    }

    public function test_alle_schreiben_ohne_offene_platzhalter(): void
    {
        $paul = $this->anmelden('Paul');
        foreach (array_keys(Schreiben::ALLE) as $schluessel) {
            foreach (['du', 'sie'] as $anrede) {
                Brieftext::fuer($schluessel)->update(['anrede' => $anrede, ...Vorgaben::fuer($schluessel, $anrede)]);
                $this->assertStringNotContainsString('{', $this->text($paul, $schluessel), "$schluessel/$anrede");
            }
        }
    }

    private function parameter(): array
    {
        return ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class];
    }

    public function test_pdf_mit_vermerk(): void
    {
        $paul = $this->anmelden('Paul');
        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())
            ->callAction(TestAction::make('bestaetigung')->table($paul), ['schreiben' => Schreiben::ANMELDUNG, 'ausgabe' => 'pdf', 'vermerken' => true])
            ->assertHasNoFormErrors()
            ->assertFileDownloaded('anmeldebestaetigung-paul-mustermann-'.$paul->id.'.pdf');
        $paul->refresh();
        $this->assertTrue($paul->teilnahmebestaetigung && $paul->teilnahmebestaetigung_per_post);
        $this->assertSame('2026-12-10', $paul->teilnahmebestaetigung_am->toDateString());

        $this->assertStringStartsWith('%PDF', Versand::pdf(collect([$paul, $this->anmelden('Max')]), Schreiben::ZAHLUNGEN, auth()->user()));
    }

    public function test_per_mail_mit_pdf_im_anhang(): void
    {
        $max = $this->anmelden('Max');
        $paul = $this->anmelden('Paul');
        Livewire::test(AnmeldungenRelationManager::class, $this->parameter())
            ->selectTableRecords([$max->id, $paul->id])
            ->callAction(TestAction::make('bestaetigungen')->table()->bulk(), ['schreiben' => Schreiben::ANMELDUNG, 'ausgabe' => 'mail', 'vermerken' => true])
            ->assertHasNoFormErrors();

        $versand = Mailversand::query()->sole();
        $this->assertSame([Mailversand::BESTAETIGUNG, $this->freizeit->id], [$versand->anlass, $versand->freizeit_id]);
        $empfaenger = $versand->empfaenger()->sole();
        $this->assertSame('max.mustermann@example.org', $empfaenger->adresse);
        $this->assertSame('Lieber Max', $empfaenger->platzhalter['Anrede']);
        $this->assertSame(1, $versand->anhaenge()->where('mailversand_empfaenger_id', $empfaenger->id)->where('mime', 'application/pdf')->count());
        $this->assertTrue($max->fresh()->teilnahmebestaetigung);
        $this->assertFalse($max->fresh()->teilnahmebestaetigung_per_post);
        $this->assertFalse($paul->fresh()->teilnahmebestaetigung); // ohne E-Mail-Adresse
    }

    public function test_brieftexte_bearbeiten(): void
    {
        Livewire::test(BrieftexteVerwalten::class)->assertCanSeeTableRecords(Brieftext::query()->get())->assertSee('Anmeldebestätigung');
        $this->assertSame(count(Schreiben::ALLE) + count(Schreiben::PERSONENSCHREIBEN), Brieftext::query()->count());

        $text = Brieftext::fuer(Schreiben::WARTELISTE);
        Livewire::test(BrieftexteVerwalten::class)
            ->callAction(TestAction::make(EditAction::class)->table($text), ['anrede' => 'sie', 'betreff' => 'Warteliste {Freizeit}'])
            ->assertHasNoFormErrors();
        $this->assertSame(['sie', 'Warteliste {Freizeit}'], [$text->fresh()->anrede, $text->fresh()->betreff]);
        $this->assertSame('Warteliste Sommerfreizeit', Bestaetigung::erstellen($this->anmelden('Max', ['warteliste' => true]), Schreiben::WARTELISTE)->betreff);

        // Ohne das Recht keine Brieftexte
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($benutzer);
        $this->get(BrieftextResource::getUrl())->assertForbidden();
    }
}

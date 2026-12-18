<?php

namespace Tests\Feature;

use App\Briefe\Schreiben;
use App\Briefe\Versand;
use App\Filament\Pages\Onlineanmeldungen;
use App\Filament\Widgets\OffeneVorgaenge as OffeneVorgaengeWidget;
use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Mailversand;
use App\Models\OnlineAbgleich;
use App\Models\Onlineanmeldung;
use App\Models\Person;
use App\Models\Ressource;
use App\Models\Rolle;
use App\Online\Abholen;
use App\Online\Bestaetigungslink;
use App\Online\Uebernehmen;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class OnlineanmeldungenTest extends TestCase
{
    use RefreshDatabase;

    private const SCHLUESSEL = '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

    private Freizeit $freizeit;

    /** @var list<string> Antworten von anmeldung_select.php, der Reihe nach */
    private array $stapel = [];

    private string $rueckmeldungen = '';

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-12 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        config(['munus.online' => ['adresse' => 'https://anmeldung.example.org', 'schluessel' => self::SCHLUESSEL,
            'nur_https' => true, 'zugang_benutzer' => null, 'zugang_kennwort' => null, 'zeitlimit' => 10]]);
        $this->freizeit = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'titel_geschlecht' => 'die', 'art' => 1000, 'ort' => 'Musterstadt',
            'alter_min' => 10, 'alter_max' => 15, 'teilnehmer_max' => 20, 'preis' => 290,
            'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00']);
        $benutzer = Benutzer::factory()->create(['vorname' => 'Admin', 'nachname' => 'Munus']);
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);

        Http::fake(function (Request $anfrage) {
            $skript = basename(parse_url($anfrage->url(), PHP_URL_PATH));

            return Http::response(match ($skript) {
                'anmeldung_select.php' => array_shift($this->stapel) ?? self::stapel([]),
                'anmeldebestaetigung_select.php' => "<?xml version=\"1.0\"?>\n<Bestaetigungen><Rueckmeldung>1</Rueckmeldung>{$this->rueckmeldungen}</Bestaetigungen>",
                default => self::ok(),
            });
        });
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private static function ok(): string
    {
        return "<?xml version=\"1.0\"?>\n<Antwort><Rueckmeldung>1</Rueckmeldung><Rueckmeldung_Klartext>OK</Rueckmeldung_Klartext></Antwort>";
    }

    /** Eine Anmeldung, wie anmeldung_select.php sie liefert */
    private function anmeldung(int $id, array $felder = [], array $optionen = []): string
    {
        $felder = ['Anmeldung_ID' => $id, 'Anmeldung_ZC' => 'zc'.$id, 'Anmeldung_Datum' => '2026-12-11', 'Anmeldung_Zeit' => '18:30:00',
            'FZ_ID' => $this->freizeit->id, 'Anmeldung_Status_Person' => 100, 'Pers_Nachname' => 'Muster', 'Pers_Vorname' => 'Mia',
            'Pers_Geburtsdatum' => '2014-05-04', 'Pers_Geschlecht' => 20, 'Pers_Religion' => 1, 'Adr_Strasse' => 'Musterstraße',
            'Adr_Nr_von' => 7, 'Adr_Nr_bis' => 0, 'Adr_Buchstabe' => 'a', 'Adr_PLZ' => '77777', 'Adr_Ort' => 'Musterstadt',
            'Email_Adresse' => 'Mia.Muster@example.org', 'Tel_Landesvorwahl' => '+49', 'Tel_Vorwahl' => '07777', 'Tel_Rufnummer' => '123456',
            'Handy_Landesvorwahl' => '+49', 'Handy_Vorwahl' => '', 'Handy_Rufnummer' => '', 'Anmeldung_Zusatz' => 'Vegetarisch',
            'Anmeldung_Info_von' => 0, 'Anmeldung_Quellinfo' => 'qr', 'XML_Gruppe' => '', 'XML_Gruppe_ID' => 0, 'XML_Gruppenleiter' => 0,
            'XML_Gruppenleiter_Code' => '', 'XML_Gruppenleiter_ID' => 0, 'XML_Geschwisterrabatt' => 0,
            'XML_Optionsfeld_1' => 'Ja', 'XML_Optionsfeld_1_Beschr' => 'Fahrgemeinschaft', 'Gruppe_Res_ID' => '', 'Gruppe_Zugangscode' => '', ...$felder];
        $xml = '<Anmeldung>';
        foreach ($felder as $name => $wert) {
            $xml .= "<$name>".htmlspecialchars((string) $wert, ENT_XML1)."</$name>";
        }
        $xml .= '<Optionen>';
        foreach ($optionen as [$option, $ressource]) {
            $xml .= "<Option><FZO_ID>{$option->id}</FZO_ID><FZO_Titel>{$option->titel}</FZO_Titel><Res_ID>{$ressource->id}</Res_ID><Res_Titel>{$ressource->titel}</Res_Titel></Option>";
        }

        return $xml.'</Optionen></Anmeldung>';
    }

    /** @param  list<string>  $anmeldungen */
    private static function stapel(array $anmeldungen): string
    {
        return "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<Anmeldungen><Rueckmeldung>1</Rueckmeldung><Rueckmeldung_Klartext>OK</Rueckmeldung_Klartext>"
            .implode('', $anmeldungen).'</Anmeldungen>';
    }

    private function abholen(string ...$anmeldungen): Onlineanmeldung
    {
        $this->stapel[] = self::stapel($anmeldungen);
        app(Abholen::class)->alles();

        return Onlineanmeldung::query()->latest('id')->firstOrFail();
    }

    public function test_abholen_speichert_im_eingangskorb_und_loescht_online(): void
    {
        $option = $this->freizeit->optionen()->create(['titel' => 'T-Shirt-Größe']);
        $groesse = $option->ressourcen()->create(['titel' => 'M']);
        $eingang = $this->abholen($this->anmeldung(41, [], [[$option, $groesse]]), $this->anmeldung(42, ['Pers_Vorname' => 'Max']));

        $this->assertSame(2, Onlineanmeldung::query()->count());
        $this->assertSame('Max', $eingang->vorname);
        $mia = Onlineanmeldung::query()->where('online_id', 41)->sole();
        $this->assertSame([$this->freizeit->id, 100, 20, '2014-05-04', '2026-12-11 18:30:00'],
            [$mia->freizeit_id, $mia->status, $mia->geschlecht, $mia->geburtsdatum->toDateString(), $mia->angemeldet_am->toDateTimeString()]);
        $this->assertSame('mia.muster@example.org', $mia->emailadresse);
        $this->assertNull($mia->handy_landesvorwahl, 'Ohne Rufnummer keine Landesvorwahl');
        $this->assertEquals([['option_id' => $option->id, 'option' => 'T-Shirt-Größe', 'ressource_id' => $groesse->id, 'ressource' => 'M']], $mia->optionen);
        $this->assertEquals([['beschreibung' => 'Fahrgemeinschaft', 'wert' => 'Ja']], $mia->optionsfelder);
        $this->assertSame('1', $mia->religion);
        $this->assertNotSame('1', DB::table('onlineanmeldungen')->where('id', $mia->id)->value('religion'), 'Religion verschlüsselt');

        Http::assertSent(fn (Request $a): bool => str_ends_with($a->url(), '/anmeldung_delete.php') && $a['ID'] === '41' && $a['ZC'] === 'zc41');
        Http::assertSent(fn (Request $a): bool => str_ends_with($a->url(), '/anmeldung_delete.php') && $a['ID'] === '42');
        $this->assertTrue(OnlineAbgleich::query()->where('art', 'anmeldungen')->where('anzahl', 2)->where('erfolgreich', true)->exists());

        // Eine zweite Abholung derselben Anmeldung (Löschen war fehlgeschlagen) legt sie nicht doppelt an.
        $this->abholen($this->anmeldung(41));
        $this->assertSame(2, Onlineanmeldung::query()->count());
    }

    public function test_abholen_in_stapeln_bis_nichts_mehr_kommt(): void
    {
        $erster = [];
        for ($id = 1; $id <= Abholen::STAPEL; $id++) {
            $erster[] = $this->anmeldung($id, ['Pers_Vorname' => 'Kind'.$id]);
        }
        $this->stapel = [self::stapel($erster), self::stapel([$this->anmeldung(99)])];
        $this->assertSame(16, app(Abholen::class)->anmeldungen());
        Http::assertSentCount(16 + 2);
    }

    public function test_vorschlag_und_uebernahme_einer_vorhandenen_person(): void
    {
        $mia = Person::query()->create(['nachname' => 'Muster', 'vorname' => 'Mia', 'geburtsdatum' => '2014-05-04', 'geschlecht' => 20]);
        $adresse = Adresse::query()->create(['strasse' => 'Musterstraße', 'hausnummer_von' => 7, 'hausnummer_zusatz' => 'a', 'plz' => '77777', 'ort' => 'Musterstadt']);
        $geschwister = Person::query()->create(['nachname' => 'Muster', 'vorname' => 'Lea']);
        $geschwister->adressen()->attach($adresse);
        $option = $this->freizeit->optionen()->create(['titel' => 'T-Shirt-Größe']);
        $groesse = $option->ressourcen()->create(['titel' => 'M']);

        $adressen = Adresse::query()->count();
        $eingang = $this->abholen($this->anmeldung(5, [], [[$option, $groesse]]));
        $this->assertSame('vorhanden', $eingang->vorschlag());
        $this->assertTrue($eingang->vorgeschlagenePerson()->is($mia));
        $this->assertTrue($eingang->eindeutig());

        $anmeldung = app(Uebernehmen::class)->uebernehmen($eingang, $mia->id);
        $this->assertSame(0, Onlineanmeldung::query()->count());
        $this->assertSame([$mia->id, $this->freizeit->id, false, '2026-12-11 18:30:00'],
            [$anmeldung->person_id, $anmeldung->freizeit_id, $anmeldung->warteliste, $anmeldung->angemeldet_am->toDateTimeString()]);
        $this->assertSame('Vegetarisch; Fahrgemeinschaft: Ja', $anmeldung->hinweistext);
        $this->assertSame('Onlineanmeldung (qr)', $anmeldung->quelle);
        $this->assertSame('1', $mia->fresh()->religion, 'Fehlende Angabe ergänzt');
        $this->assertTrue($mia->adressen()->whereKey($adresse->id)->exists(), 'Vorhandene gleiche Adresse zugeordnet');
        $this->assertSame($adressen, Adresse::query()->count());
        $this->assertSame('mia.muster@example.org', $mia->emailadressen()->sole()->adresse);
        $this->assertSame('123456', $mia->rufnummern()->sole()->rufnummer);
        $this->assertTrue($anmeldung->ressourcen()->whereKey($groesse->id)->exists());
    }

    public function test_hinweise_warteliste_und_neue_person(): void
    {
        $this->freizeit->update(['teilnehmer_max' => 1]);
        Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => Person::query()->where('vorname', 'Max')->value('id')]);
        $eingang = $this->abholen($this->anmeldung(6, ['Pers_Geburtsdatum' => '2000-01-01']));

        $this->assertSame('neu', $eingang->vorschlag());
        $warnungen = collect($eingang->hinweise())->where(1, 'warnung')->pluck(0)->implode(' ');
        $this->assertStringContainsString('Das Alter passt nicht', $warnungen);
        $this->assertStringContainsString('Warteliste', $warnungen);
        $this->assertFalse($eingang->eindeutig());

        $anmeldung = app(Uebernehmen::class)->uebernehmen($eingang, null);
        $this->assertTrue($anmeldung->warteliste);
        $this->assertSame('Muster', $anmeldung->person->nachname);
        $this->assertSame(1, $anmeldung->person->adressen()->count());
    }

    public function test_freizeitsperre_und_doppelte_anmeldung(): void
    {
        $mia = Person::query()->create(['nachname' => 'Muster', 'vorname' => 'Mia', 'geburtsdatum' => '2014-05-04', 'geschlecht' => 20, 'freizeitsperre' => true, 'hinweistext' => 'Grund']);
        $eingang = $this->abholen($this->anmeldung(7));
        $this->assertStringContainsString('Freizeitsperre', collect($eingang->hinweise($mia))->pluck(0)->implode(' '));
        $this->assertFalse($eingang->eindeutig());

        Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $mia->id]);
        $this->expectException(ValidationException::class);
        app(Uebernehmen::class)->uebernehmen($eingang, $mia->id);
    }

    public function test_gruppenleiter_und_gruppenmitglied(): void
    {
        $leiter = $this->abholen($this->anmeldung(10, ['Pers_Vorname' => 'Gerd', 'Pers_Geburtsdatum' => '1990-01-01', 'Pers_Geschlecht' => 10,
            'Anmeldung_Status_Person' => 300, 'XML_Gruppe' => 'Jugendgruppe Nord', 'XML_Gruppe_ID' => 3,
            'XML_Gruppenleiter' => -1, 'XML_Gruppenleiter_Code' => 'abc123', 'Gruppe_Zugangscode' => 'abc123']));
        app(Uebernehmen::class)->uebernehmen($leiter, null);

        $gruppe = Ressource::query()->where('kategorie', Ressource::KATEGORIE_GRUPPE)->sole();
        $this->assertSame(['Jugendgruppe Nord', 'abc123', $this->freizeit->id], [$gruppe->titel, $gruppe->zugangscode, $gruppe->freizeit_id]);
        $this->assertSame('Gerd', Person::query()->find($gruppe->person_id)->vorname);
        Http::assertSent(fn (Request $a): bool => str_ends_with($a->url(), '/ressourcen_update.php') && $a['Res_ID'] === (string) $gruppe->id && $a['Res_ID_intern'] === '3');

        $mitglied = $this->abholen($this->anmeldung(11, ['XML_Gruppe' => 'Jugendgruppe Nord', 'XML_Gruppe_ID' => 3,
            'XML_Gruppenleiter_Code' => 'abc123', 'XML_Gruppenleiter_ID' => 10]));
        $anmeldung = app(Uebernehmen::class)->uebernehmen($mitglied, null);
        $this->assertTrue($anmeldung->gruppenanmeldung);
        $this->assertSame('Gerd Muster', $anmeldung->gruppenanmeldung_durch);
        $this->assertTrue($anmeldung->ressourcen()->whereKey($gruppe->id)->exists());
        $this->assertSame(1, Ressource::query()->where('kategorie', Ressource::KATEGORIE_GRUPPE)->count());
    }

    public function test_seite_mit_uebernehmen_verwerfen_und_eindeutigen(): void
    {
        $this->abholen($this->anmeldung(20), $this->anmeldung(21, ['Pers_Vorname' => 'Lotta', 'Pers_Geburtsdatum' => '2012-03-03', 'Email_Adresse' => '']),
            $this->anmeldung(22, ['Pers_Vorname' => 'Tom', 'Pers_Geburtsdatum' => '1990-01-01']));
        $this->assertTrue(OffeneVorgaengeWidget::onlineanmeldungenOffen());
        $mia = Onlineanmeldung::query()->where('online_id', 20)->sole();
        $tom = Onlineanmeldung::query()->where('online_id', 22)->sole();

        Livewire::test(Onlineanmeldungen::class)
            ->assertCanSeeTableRecords(Onlineanmeldung::query()->get())
            ->assertSee('neue Person')
            ->callAction(TestAction::make('verwerfen')->table($tom))
            ->callAction(TestAction::make('uebernehmen')->table($mia), ['person' => 'neu', 'bestaetigung' => true])
            ->assertHasNoFormErrors()
            ->callAction('eindeutige', ['bestaetigung' => true])
            ->assertHasNoFormErrors();

        $this->assertSame(0, Onlineanmeldung::query()->count());
        $this->assertSame(['Lotta', 'Mia'], Anmeldung::query()->with('person')->get()->pluck('person.vorname')->sort()->values()->all());
        $this->assertFalse(Person::query()->where('vorname', 'Tom')->exists());
        $this->assertFalse(OffeneVorgaengeWidget::onlineanmeldungenOffen());

        // Nur Mia hat eine Mailadresse: Anmeldebestätigung mit Bestätigungslink
        $versand = Mailversand::query()->sole();
        $empfaenger = $versand->empfaenger()->sole();
        $anmeldung = Anmeldung::query()->whereHas('person', fn ($q) => $q->where('vorname', 'Mia'))->sole();
        $this->assertSame(20, strlen($anmeldung->bestaetigungscode));
        $link = 'https://anmeldung.example.org/persfzbest.php?PersFZ_ID='.$anmeldung->id.'&ZC='.$anmeldung->bestaetigungscode;
        $this->assertSame($link, $empfaenger->link);
        $this->assertStringContainsString('Bitte bestätige kurz den Empfang', $empfaenger->platzhalter[Bestaetigungslink::PLATZHALTER_SATZ]);
        $this->assertStringContainsString('{Empfangsbestätigung}', $versand->text);
        $this->assertTrue($anmeldung->teilnahmebestaetigung);
        Http::assertSent(fn (Request $a): bool => str_ends_with($a->url(), '/anmeldebestaetigung_insert.php')
            && $a['PersFZ_ID'] === (string) $anmeldung->id && $a['AB_ZC'] === $anmeldung->bestaetigungscode);
    }

    public function test_ohne_onlinekomponente_entfaellt_der_bestaetigungslink(): void
    {
        config(['munus.online.adresse' => null]);
        $erika = Person::query()->where('vorname', 'Erika')->sole();
        $anmeldung = Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $erika->id, 'status' => Anmeldung::STATUS_MITARBEITER]);
        $versand = Versand::mailAnlegen(collect([$anmeldung->load(['person', 'freizeit'])]), Schreiben::MITARBEITER, auth()->user(), false);

        $this->assertStringNotContainsString('Empfangsbestätigung', $versand->text);
        $this->assertStringContainsString("Anmeldenummer}).\n\nViele Grüße", $versand->text);
        $this->assertNull($anmeldung->fresh()->bestaetigungscode);
        Http::assertNothingSent();
    }

    public function test_rueckmeldungen_zum_bestaetigungslink(): void
    {
        $erika = Person::query()->where('vorname', 'Erika')->sole();
        $anmeldung = Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $erika->id]);
        app(Bestaetigungslink::class)->anlegen($anmeldung);
        $code = $anmeldung->fresh()->bestaetigungscode;
        $this->rueckmeldungen = "<Bestaetigung><PersFZ_ID>{$anmeldung->id}</PersFZ_ID><AB_ZC>falsch</AB_ZC><AB_bestaetigt_Datum>2026-12-12</AB_bestaetigt_Datum><AB_bestaetigt_Zeit>09:15:00</AB_bestaetigt_Zeit></Bestaetigung>";
        $this->assertSame(0, app(Abholen::class)->rueckmeldungen());
        $this->assertNull($anmeldung->fresh()->empfang_bestaetigt_am);

        $this->rueckmeldungen = "<Bestaetigung><PersFZ_ID>{$anmeldung->id}</PersFZ_ID><AB_ZC>$code</AB_ZC><AB_bestaetigt_Datum>2026-12-12</AB_bestaetigt_Datum><AB_bestaetigt_Zeit>09:15:00</AB_bestaetigt_Zeit></Bestaetigung>";
        $this->assertSame(1, app(Abholen::class)->rueckmeldungen());
        $this->assertSame('2026-12-12 09:15:00', $anmeldung->fresh()->empfang_bestaetigt_am->toDateTimeString());
        Http::assertSent(fn (Request $a): bool => str_ends_with($a->url(), '/anmeldebestaetigung_delete.php') && $a['PersFZ_ID'] === (string) $anmeldung->id);
    }

    public function test_recht_fuer_die_seite(): void
    {
        $mitarbeiter = Benutzer::factory()->create();
        $mitarbeiter->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($mitarbeiter);
        $this->assertFalse(Onlineanmeldungen::canAccess());
        $this->get(Onlineanmeldungen::getUrl())->assertForbidden();
    }
}

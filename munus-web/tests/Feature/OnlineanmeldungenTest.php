<?php

namespace Tests\Feature;

use App\Briefe\Schreiben;
use App\Briefe\Versand;
use App\Filament\Pages\Einstellungen;
use App\Filament\Pages\Onlineanmeldungen;
use App\Filament\Pages\OnlineanmeldungPruefen;
use App\Filament\Widgets\OffeneVorgaenge as OffeneVorgaengeWidget;
use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Mailversand;
use App\Models\MailversandEmpfaenger;
use App\Models\OnlineAbgleich;
use App\Models\Onlineanmeldung;
use App\Models\Person;
use App\Models\Ressource;
use App\Models\Rolle;
use App\Online\Abholen;
use App\Online\AutomatischesAbholen;
use App\Online\Bestaetigungslink;
use App\Online\Uebernahmepruefung;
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

    private bool $stoerung = false;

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
            if ($this->stoerung && $skript === 'anmeldung_select.php') {
                return Http::response('Wartung', 503);
            }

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

        $anmeldung = app(Uebernehmen::class)->uebernehmen($eingang, null, ['adresse' => 'neu']);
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
        app(Uebernehmen::class)->uebernehmen($leiter, null, ['adresse' => 'neu']);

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
        $this->abholen($this->anmeldung(20), $this->anmeldung(21, ['Pers_Vorname' => 'Lotta', 'Pers_Geburtsdatum' => '2012-03-03', 'Email_Adresse' => '',
            'Adr_Strasse' => 'Lindenweg', 'Adr_PLZ' => '77770', 'Adr_Ort' => 'Lindenhausen', 'Tel_Rufnummer' => '', 'Handy_Rufnummer' => '']),
            $this->anmeldung(22, ['Pers_Vorname' => 'Tom', 'Pers_Geburtsdatum' => '1990-01-01']));
        $this->assertTrue(OffeneVorgaengeWidget::onlineanmeldungenOffen());
        $mia = Onlineanmeldung::query()->where('online_id', 20)->sole();
        $tom = Onlineanmeldung::query()->where('online_id', 22)->sole();
        $this->assertFalse($mia->eindeutig(), 'Ähnliche Adresse (Musterstraße 1) verlangt eine Entscheidung');

        Livewire::test(Onlineanmeldungen::class)
            ->assertCanSeeTableRecords(Onlineanmeldung::query()->get())
            ->assertSee('neue Person')
            ->callAction(TestAction::make('verwerfen')->table($tom));

        Livewire::withQueryParams(['eingang' => $mia->id])->test(OnlineanmeldungPruefen::class)
            ->assertSee('Kein gleicher, aber ein ähnlicher Eintrag gefunden')
            ->assertSee('Musterstraße 1, 77777 Musterstadt')
            ->callAction('uebernehmen')
            ->assertHasFormErrors(['k_adresse' => 'required'])
            ->fillForm(['k_adresse' => 'neu', 'bestaetigung' => true])
            ->callAction('uebernehmen')
            ->assertHasNoFormErrors()
            ->assertRedirect(Onlineanmeldungen::getUrl());

        Livewire::test(Onlineanmeldungen::class)
            ->callAction('eindeutige', ['bestaetigung' => true])
            ->assertHasNoFormErrors();

        $this->assertSame(0, Onlineanmeldung::query()->count());
        $this->assertSame(['Lotta', 'Mia'], Anmeldung::query()->with('person')->get()->pluck('person.vorname')->sort()->values()->all());
        $this->assertFalse(Person::query()->where('vorname', 'Tom')->exists());
        $this->assertFalse(OffeneVorgaengeWidget::onlineanmeldungenOffen());

        // Nur Mia hat eine E-Mail-Adresse: Anmeldebestätigung mit Bestätigungslink
        $versand = Mailversand::query()->sole();
        $empfaenger = $versand->empfaenger()->sole();
        $this->assertSame(MailversandEmpfaenger::GESENDET, $empfaenger->stand, 'Die Bestätigung geht sofort hinaus');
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

    /** Angaben von Erika Mustermann aus den Musterdaten */
    private function erika(array $felder = []): array
    {
        return ['Pers_Vorname' => 'Erika', 'Pers_Nachname' => 'Mustermann', 'Pers_Geburtsdatum' => '1980-09-23', 'Pers_Geschlecht' => 20,
            'Anmeldung_Status_Person' => 300, 'Adr_Strasse' => 'Musterstr.', 'Adr_Nr_von' => 1, 'Adr_Buchstabe' => '',
            'Email_Adresse' => 'erika.mustermann@example.org', 'Tel_Vorwahl' => '07777', 'Tel_Rufnummer' => '123456',
            'Handy_Vorwahl' => '0171', 'Handy_Rufnummer' => '7654321', ...$felder];
    }

    public function test_pruefschritte_laufen_still_oder_verlangen_eine_entscheidung(): void
    {
        $erika = Person::query()->where('vorname', 'Erika')->sole();
        $familie = $erika->adressen()->sole();

        // Alles schon bei der Person gespeichert (Straße abgekürzt)
        $pruefung = new Uebernahmepruefung($this->abholen($this->anmeldung(30, $this->erika())));
        $this->assertSame([Uebernahmepruefung::ZUORDNEN, (string) $erika->id], [$pruefung->person()['ergebnis'], $pruefung->person()['vorschlag']]);
        foreach (['adresse', 'emailadresse', 'telefon', 'handy'] as $art) {
            $this->assertSame(Uebernahmepruefung::VORHANDEN, $pruefung->kontakt($art, $erika)['ergebnis'], $art);
        }
        $this->assertTrue($pruefung->eindeutig());

        // Neue Person: gleiche Adresse und Rufnummer der Familie werden still zugeordnet
        $pruefung = new Uebernahmepruefung($this->abholen($this->anmeldung(31, $this->erika(['Pers_Vorname' => 'Kim', 'Pers_Geburtsdatum' => '2014-01-01',
            'Anmeldung_Status_Person' => 100, 'Email_Adresse' => 'kim@example.org', 'Handy_Rufnummer' => '']))));
        $this->assertSame(Uebernahmepruefung::NEU, $pruefung->person()['ergebnis']);
        $this->assertSame([Uebernahmepruefung::ZUORDNEN, (string) $familie->id], [$pruefung->kontakt('adresse', null)['ergebnis'], $pruefung->kontakt('adresse', null)['vorschlag']]);
        $this->assertStringContainsString('Mustermann', $pruefung->kontakt('adresse', null)['text']);
        $this->assertSame(Uebernahmepruefung::NEU, $pruefung->kontakt('emailadresse', null)['ergebnis']);
        $this->assertSame(Uebernahmepruefung::ZUORDNEN, $pruefung->kontakt('telefon', null)['ergebnis']);

        // Ähnliche Treffer: andere Hausnummer, E-Mail-Adresse als Teil einer vorhandenen
        $eingang = $this->abholen($this->anmeldung(32, $this->erika(['Pers_Vorname' => 'Tim', 'Pers_Geburtsdatum' => '2014-01-01',
            'Anmeldung_Status_Person' => 100, 'Adr_Nr_von' => 3, 'Email_Adresse' => 'mustermann@example.org', 'Tel_Rufnummer' => '', 'Handy_Rufnummer' => ''])));
        $pruefung = new Uebernahmepruefung($eingang);
        $adresse = $pruefung->kontakt('adresse', null);
        $this->assertSame(Uebernahmepruefung::WAHL, $adresse['ergebnis']);
        $this->assertSame([$familie->id], array_keys($adresse['treffer']));
        $mail = $pruefung->kontakt('emailadresse', null);
        $this->assertSame(Uebernahmepruefung::WAHL, $mail['ergebnis']);
        $this->assertCount(2, $mail['treffer']);
        $this->assertFalse($pruefung->eindeutig());

        try {
            app(Uebernehmen::class)->uebernehmen($eingang, null, ['adresse' => (string) $familie->id]);
            $this->fail('Ohne Entscheidung zur E-Mail-Adresse keine Übernahme');
        } catch (ValidationException $v) {
            $this->assertStringContainsString('E-Mail-Adresse', collect($v->errors())->flatten()->first());
        }
        $uebernahme = app(Uebernehmen::class);
        $anmeldung = $uebernahme->uebernehmen($eingang, null, ['adresse' => (string) $familie->id, 'emailadresse' => 'neu']);
        $tim = $anmeldung->person;
        $this->assertTrue($tim->adressen()->sole()->is($familie));
        $this->assertSame('mustermann@example.org', $tim->emailadressen()->sole()->adresse);
        $this->assertSame(Uebernehmen::QUELLE, $tim->adressen()->sole()->pivot->zuordnung_quelle);
        $this->assertContains('Person neu angelegt.', $uebernahme->meldungen);
        $this->assertContains('E-Mail-Adresse neu angelegt.', $uebernahme->meldungen);
    }

    public function test_vorhandenen_treffer_auf_der_pruefseite_waehlen(): void
    {
        $familie = Adresse::query()->where('strasse', 'Musterstraße')->sole();
        $eingang = $this->abholen($this->anmeldung(36, $this->erika(['Pers_Vorname' => 'Tim', 'Pers_Geburtsdatum' => '2014-01-01',
            'Anmeldung_Status_Person' => 100, 'Adr_Nr_von' => 3, 'Email_Adresse' => 'mustermann@example.org', 'Tel_Rufnummer' => '', 'Handy_Rufnummer' => ''])));
        $mail = Person::query()->where('vorname', 'Erika')->sole()->emailadressen()->sole();

        Livewire::withQueryParams(['eingang' => $eingang->id])->test(OnlineanmeldungPruefen::class)
            ->assertDontSeeHtml('munus-schritt-leer')
            ->assertDontSee('Keine Angabe.')
            ->callAction('uebernehmen')
            ->assertHasFormErrors(['k_adresse' => 'required', 'k_emailadresse' => 'required'])
            ->fillForm(['k_adresse' => (string) $familie->id, 'k_emailadresse' => (string) $mail->id, 'bestaetigung' => false])
            ->callAction('uebernehmen')
            ->assertHasNoFormErrors()
            ->assertRedirect(Onlineanmeldungen::getUrl());

        $tim = Person::query()->where('vorname', 'Tim')->sole();
        $this->assertTrue($tim->adressen()->sole()->is($familie));
        $this->assertTrue($tim->emailadressen()->sole()->is($mail));
        $this->assertSame(0, Onlineanmeldung::query()->count());
    }

    public function test_fehler_beim_senden_der_bestaetigung_wird_gemeldet(): void
    {
        config(['mail.default' => 'smtp', 'mail.mailers.smtp.host' => '127.0.0.1', 'mail.mailers.smtp.port' => 1, 'mail.mailers.smtp.timeout' => 2]);
        $anmeldung = app(Uebernehmen::class)->uebernehmen($this->abholen($this->anmeldung(37, $this->erika())), Person::query()->where('vorname', 'Erika')->value('id'));

        $meldung = Versand::bestaetigungSenden($anmeldung, auth()->user());
        $this->assertStringContainsString('nicht verschickt', $meldung);
        $this->assertStringContainsString('Versandprotokoll', $meldung);
        $this->assertSame(MailversandEmpfaenger::FEHLER, Mailversand::query()->sole()->empfaenger()->sole()->stand);
    }

    public function test_umzug_kennzeichnet_die_bisherige_adresse(): void
    {
        $max = Person::query()->where('vorname', 'Max')->sole();
        $familie = Adresse::query()->where('strasse', 'Musterstraße')->sole();
        $eingang = $this->abholen($this->anmeldung(33, ['Pers_Vorname' => 'Max', 'Pers_Nachname' => 'Mustermann', 'Pers_Geburtsdatum' => '1978-04-12',
            'Pers_Geschlecht' => 10, 'Anmeldung_Status_Person' => 300, 'Adr_Strasse' => 'Lindenweg', 'Adr_Nr_von' => 5, 'Adr_Buchstabe' => '',
            'Adr_PLZ' => '77770', 'Adr_Ort' => 'Lindenhausen', 'Email_Adresse' => 'max.mustermann@example.org', 'Tel_Rufnummer' => '']));
        $pruefung = new Uebernahmepruefung($eingang);
        $this->assertSame(Uebernahmepruefung::NEU, $pruefung->kontakt('adresse', $max)['ergebnis']);
        $this->assertSame([$familie->id], $pruefung->bisherigeAdressen($max, null)->pluck('id')->all(), 'Nur aktuelle Adressen');

        app(Uebernehmen::class)->uebernehmen($eingang, $max->id, ['umzug' => true]);
        $aktuell = $max->adressen()->wherePivot('inaktuell', false)->get();
        $this->assertSame(['Lindenweg'], $aktuell->pluck('strasse')->all());
        $this->assertTrue((bool) $max->adressen()->whereKey($familie->id)->sole()->pivot->inaktuell);
        $this->assertFalse((bool) Person::query()->where('vorname', 'Erika')->sole()->adressen()->whereKey($familie->id)->sole()->pivot->inaktuell, 'Andere Bewohner bleiben');
    }

    public function test_korrektur_auf_der_pruefseite(): void
    {
        $erika = Person::query()->where('vorname', 'Erika')->sole();
        $eingang = $this->abholen($this->anmeldung(34, $this->erika(['Pers_Geburtsdatum' => '1980-09-24'])));
        $this->assertNotSame(Uebernahmepruefung::ZUORDNEN, (new Uebernahmepruefung($eingang))->person()['ergebnis']);

        Livewire::withQueryParams(['eingang' => $eingang->id])->test(OnlineanmeldungPruefen::class)
            ->assertSee('Anmeldung von Erika Mustermann übernehmen')
            ->fillForm(['geburtsdatum' => '1980-09-23', 'bestaetigung' => false])
            ->assertSee('Gleiche Person gefunden')
            ->assertSee('Bei der Person schon gespeichert.')
            ->callAction('uebernehmen')
            ->assertHasNoFormErrors()
            ->assertNotified();

        $this->assertSame(0, Onlineanmeldung::query()->count());
        $anmeldung = Anmeldung::query()->sole();
        $this->assertSame($erika->id, $anmeldung->person_id);
        $this->assertSame('1980-09-23', $erika->fresh()->geburtsdatum->toDateString());
        $this->assertSame(1, $erika->adressen()->count());
        $this->assertSame(0, Mailversand::query()->count());
    }

    public function test_hindernis_bei_schon_angemeldeter_person(): void
    {
        $erika = Person::query()->where('vorname', 'Erika')->sole();
        Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $erika->id, 'status' => 300]);
        $eingang = $this->abholen($this->anmeldung(35, $this->erika()));
        $pruefung = new Uebernahmepruefung($eingang);
        $this->assertStringContainsString('schon angemeldet', implode(' ', $pruefung->hindernisse($erika)));
        $this->assertFalse($pruefung->eindeutig());

        Livewire::withQueryParams(['eingang' => $eingang->id])->test(OnlineanmeldungPruefen::class)
            ->assertSee('schon angemeldet')
            ->callAction('uebernehmen')
            ->assertNotified('Nicht übernommen');
        $this->assertSame(1, Onlineanmeldung::query()->count());
    }

    public function test_automatisches_abholen_im_eingestellten_abstand(): void
    {
        $this->assertSame(30, AutomatischesAbholen::intervall());
        $this->assertTrue(AutomatischesAbholen::faellig());

        // Über den Zeitplan: ohne Benutzer, angeforderte Listen bleiben liegen
        $this->stapel[] = self::stapel([$this->anmeldung(40)]);
        $this->artisan('munus:abholen')->expectsOutputToContain('Abgeholt: 1 Anmeldung(en)')->assertSuccessful();
        $this->assertSame(1, Onlineanmeldung::query()->count());
        Http::assertNotSent(fn (Request $a): bool => str_contains($a->url(), 'teilnehmerlistenanforderung_select.php'));
        $this->assertSame('Automatisch', AutomatischesAbholen::letzterErfolg()->meldung);
        $this->assertFalse(AutomatischesAbholen::faellig());
        $this->artisan('munus:abholen')->expectsOutputToContain('Noch nicht fällig.')->assertSuccessful();

        // Läufe ohne Ergebnis schreiben nur den Zeitpunkt fort
        $this->travel(31)->minutes();
        $this->assertTrue(AutomatischesAbholen::faellig());
        $this->assertNotNull(AutomatischesAbholen::ausfuehren());
        $this->travel(31)->minutes();
        $this->assertNotNull(AutomatischesAbholen::ausfuehren());
        $this->assertSame(2, OnlineAbgleich::query()->where('art', 'anmeldungen')->count());
        $this->assertSame(0, OnlineAbgleich::query()->where('art', 'rueckmeldungen')->count());
        $this->assertTrue(AutomatischesAbholen::letzterVersuch()->angelegt_am->eq(now()->startOfSecond()));

        // Nach einem Seitenaufruf eines Benutzers, mit seinen Listenanforderungen
        $this->travel(31)->minutes();
        $this->get(Onlineanmeldungen::getUrl())->assertOk();
        Http::assertSent(fn (Request $a): bool => str_contains($a->url(), 'teilnehmerlistenanforderung_select.php'));
        $this->assertFalse(AutomatischesAbholen::faellig());

        // Fehler stehen im Protokoll und auf der Seite
        $this->travel(31)->minutes();
        $this->stoerung = true;
        $this->assertNull(AutomatischesAbholen::ausfuehren());
        $this->assertStringStartsWith('Automatisch: ', AutomatischesAbholen::letzterVersuch()->meldung);
        $this->assertStringContainsString('fehlgeschlagen', Onlineanmeldungen::abholstand());
        $this->assertStringContainsString('(automatisch)', Onlineanmeldungen::abholstand());

        // Ausgeschaltet: nur noch von Hand oder mit --immer
        $this->stoerung = false;
        Livewire::test(Einstellungen::class)->set('data.abholintervall', 0)->call('speichern')->assertHasNoErrors();
        $this->travel(2)->hours();
        $this->assertFalse(AutomatischesAbholen::faellig());
        $this->artisan('munus:abholen')->expectsOutputToContain('ausgeschaltet')->assertSuccessful();
        $this->artisan('munus:abholen', ['--immer' => true])->expectsOutputToContain('Abgeholt: 0')->assertSuccessful();
        $this->assertStringContainsString('ausgeschaltet', Onlineanmeldungen::abholstand());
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

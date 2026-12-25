<?php

namespace Tests\Feature;

use App\Filament\Pages\Mitarbeiterrueckmeldungen;
use App\Filament\Resources\Gemeinden\Seiten\GemeindeBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Filament\Verknuepfungen\PersonGemeindeRelationManager;
use App\Mail\SerienmailNachricht;
use App\Models\Adresse;
use App\Models\Benutzer;
use App\Models\Emailadresse;
use App\Models\Gemeinde;
use App\Models\Mitarbeiterrueckmeldung;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\Rolle;
use App\Models\Rufnummer;
use App\Online\Mitarbeiteraktualisierung;
use App\Online\Uebersichtsblatt;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Livewire\Livewire;
use Tests\TestCase;

/** Rückmeldungen der Gemeindemitarbeiter über die Onlinekomponente (Stufe A5c) */
class MitarbeiterrueckmeldungTest extends TestCase
{
    use RefreshDatabase;

    private Benutzer $benutzer;

    private Person $person;

    private PersonGemeinde $zuordnung;

    private Adresse $adresse;

    private string $export = '';

    /** @var list<array{string, array<string, mixed>}> */
    private array $aufrufe = [];

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-13 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        config(['munus.online' => ['adresse' => 'https://anmeldung.example.org', 'schluessel' => str_repeat('MusterSchluessel', 3),
            'nur_https' => true, 'zugang_benutzer' => null, 'zugang_kennwort' => null, 'zeitlimit' => 10],
            'mail.from.address' => 'munus@example.org', 'munus.mail_umleitung' => null]);
        $this->benutzer = Benutzer::factory()->create();
        $this->benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($this->benutzer);
        Mail::fake();

        $this->person = Person::query()->create(['nachname' => 'Mustermann', 'vorname' => 'Max', 'geschlecht' => 10]);
        $this->adresse = Adresse::query()->create(['strasse' => 'Musterstraße', 'hausnummer_von' => 1, 'plz' => '77777', 'ort' => 'Musterstadt']);
        $this->person->adressen()->attach($this->adresse);
        $this->person->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'max@example.org']));
        $this->person->rufnummern()->attach(Rufnummer::query()->create(['vorwahl' => '07777', 'rufnummer' => '12345', 'privat' => true]));
        $this->zuordnung = PersonGemeinde::query()->create(['person_id' => $this->person->id, 'gemeinde_id' => Gemeinde::query()->firstOrFail()->id]);
        $this->zuordnung->aufgaben()->create(['art' => 10, 'funktion' => 10100]);

        Http::fake(function (Request $anfrage) {
            $skript = basename(parse_url($anfrage->url(), PHP_URL_PATH));
            parse_str((string) parse_url($anfrage->url(), PHP_URL_QUERY), $abfrage);
            $this->aufrufe[] = [$skript, $anfrage->method() === 'POST' ? $anfrage->data() : $abfrage];

            return Http::response(match ($skript) {
                'persgmdexport.php' => '<?xml version="1.0"?><Mitarbeiterdaten><Rueckmeldung>1</Rueckmeldung>'.$this->export.'</Mitarbeiterdaten>',
                default => '<?xml version="1.0"?><Antwort><Rueckmeldung>1</Rueckmeldung><Rueckmeldung_Klartext>OK</Rueckmeldung_Klartext></Antwort>',
            });
        });
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    public function test_anfrage_laedt_hoch_und_sendet_links(): void
    {
        $gesperrt = Person::query()->create(['nachname' => 'Gesperrt', 'vorname' => 'Gerd']);
        $gesperrt->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'gerd@example.org', 'sperre_mitarbeiteraktualisierung' => true]));
        $zweite = PersonGemeinde::query()->create(['person_id' => $gesperrt->id, 'gemeinde_id' => $this->zuordnung->gemeinde_id]);

        $e = app(Mitarbeiteraktualisierung::class)->anfragen(collect([$this->zuordnung, $zweite]), $this->benutzer);

        $this->assertSame(1, $e['angefragt']);
        $this->assertCount(1, $e['uebergangen']);
        $this->assertStringContainsString('gesperrt', $e['uebergangen'][0]);
        $person = collect($this->aufrufe)->firstWhere(0, 'persgmdeintragen.php')[1];
        $this->assertSame('Musterstraße', $person['Adr_Strasse']);
        $this->assertSame('max@example.org', $person['Email_Adresse']);
        $this->assertSame('12345', $person['Tel_Rufnummer']);
        $this->assertSame('0', $person['Pers_Religion']);
        $this->assertSame((string) $this->zuordnung->id, $person['PersGmd_ID']);
        $this->assertCount(1, collect($this->aufrufe)->where(0, 'pgmaeintragen.php'));

        $code = $this->zuordnung->refresh()->rueckmeldecode;
        $this->assertSame(40, strlen((string) $code));
        Mail::assertSent(SerienmailNachricht::class, function (SerienmailNachricht $m) use ($code): bool {
            return $m->hasTo('max@example.org') && str_contains($m->klartext, 'persgmdrueckmeldung.php?ha='.$code)
                && str_contains($m->klartext, 'Kinderarbeit') && str_contains($m->inhaltHtml, '<a href="https://anmeldung.example.org/persgmdrueckmeldung.php');
        });
        Mail::assertSentCount(1);
    }

    public function test_abholen_bestaetigt_beendet_und_sammelt_aenderungen(): void
    {
        app(Mitarbeiteraktualisierung::class)->hochladen($this->zuordnung, $this->benutzer);
        $code = (string) $this->zuordnung->refresh()->rueckmeldecode;
        $ende = PersonGemeinde::query()->create(['person_id' => Person::query()->where('id', '!=', $this->person->id)->firstOrFail()->id,
            'gemeinde_id' => $this->zuordnung->gemeinde_id, 'rueckmeldecode' => 'EndeEndeEndeEndeEnde']);
        $ende->aufgaben()->create(['art' => 10, 'funktion' => 10200]);
        $fremd = PersonGemeinde::query()->create(['person_id' => $this->person->id, 'gemeinde_id' => Gemeinde::query()->skip(1)->firstOrFail()->id,
            'rueckmeldecode' => 'RichtigRichtigRichtig']);

        $this->export = self::knoten(1, $this->zuordnung->id, $code, 2, '<Adr_Strasse>Neue Straße</Adr_Strasse>')
            .self::knoten(2, $ende->id, 'EndeEndeEndeEndeEnde', 3)
            .self::knoten(3, $fremd->id, 'FalschFalschFalschFalsch', 1);
        $e = app(Mitarbeiteraktualisierung::class)->abholen();

        $this->assertSame(['anzahl' => 3, 'aktuell' => 0, 'geaendert' => 1, 'inaktuell' => 1, 'ohne' => 0, 'unbekannt' => 1], $e);
        $this->assertCount(3, collect($this->aufrufe)->where(0, 'persgmdimportiert.php'));
        $this->assertTrue($ende->refresh()->inaktuell);
        $this->assertTrue($ende->aufgaben()->first()->inaktuell);
        $this->assertNull($ende->rueckmeldecode);
        $this->assertSame('RichtigRichtigRichtig', $fremd->refresh()->rueckmeldecode);
        $offen = Mitarbeiterrueckmeldung::query()->where('stand', Mitarbeiterrueckmeldung::OFFEN)->sole();
        $this->assertSame('Neue Straße', $offen->daten['adresse']['strasse']);
        $this->assertSame(['adresse'], array_keys(Mitarbeiteraktualisierung::vergleich($offen)));
    }

    public function test_uebernehmen_ersetzt_kontaktdaten_und_aufgaben(): void
    {
        $nachbar = Person::query()->where('id', '!=', $this->person->id)->firstOrFail();
        $nachbar->adressen()->attach($this->adresse);
        $aufgabe = $this->zuordnung->aufgaben()->first();
        $r = Mitarbeiterrueckmeldung::query()->create(['person_gemeinde_id' => $this->zuordnung->id, 'online_id' => 7,
            'status' => Mitarbeiterrueckmeldung::GEAENDERT, 'stand' => Mitarbeiterrueckmeldung::OFFEN, 'rueckgemeldet_am' => '2026-12-10',
            'daten' => ['person' => ['geburtsname' => 'Musterfrau', 'weitere_vornamen' => '', 'geburtsdatum' => '2000-01-02', 'geburtsort' => '', 'religion' => 0],
                'adresse' => ['id' => $this->adresse->id, 'strasse' => 'Neue Straße', 'hausnummer_von' => 5, 'hausnummer_zusatz' => 'a',
                    'plz' => '77777', 'ort' => 'Musterstadt', 'zusatz' => ''],
                'email' => ['id' => 0, 'adresse' => 'max@example.org'],
                'telefon' => ['id' => 1, 'landesvorwahl' => '', 'vorwahl' => '', 'rufnummer' => ''],
                'handy' => ['id' => 0, 'landesvorwahl' => '', 'vorwahl' => '0177', 'rufnummer' => '7777777'],
                'aufgaben' => [['id' => $aufgabe->id, 'art' => 10, 'funktion' => 10100, 'freitext' => null, 'beginn' => null, 'ende' => '2026-12-10', 'beendet' => true],
                    ['id' => 0, 'art' => 10, 'funktion' => 0, 'freitext' => 'Technik', 'beginn' => '2026-12-10', 'ende' => null, 'beendet' => false]]]]);

        $this->assertSame(['person', 'adresse', 'telefon', 'handy', 'aufgaben'], array_keys(Mitarbeiteraktualisierung::vergleich($r)));
        Livewire::test(Mitarbeiterrueckmeldungen::class)->assertSee('Mustermann, Max')
            ->callTableAction('pruefen', $r, ['bereiche' => ['person', 'adresse', 'telefon', 'handy', 'aufgaben']])->assertHasNoTableActionErrors();

        $r->refresh();
        $this->assertSame(Mitarbeiterrueckmeldung::UEBERNOMMEN, $r->stand);
        $this->assertNull($r->daten);
        $this->person->refresh();
        $this->assertSame('Musterfrau', $this->person->geburtsname);
        $this->assertSame('2000-01-02', $this->person->geburtsdatum->toDateString());
        $aktuell = $this->person->adressen()->wherePivot('inaktuell', false)->get();
        $this->assertSame(['Neue Straße'], $aktuell->pluck('strasse')->all());
        $this->assertTrue($nachbar->adressen()->wherePivot('inaktuell', false)->whereKey($this->adresse->id)->exists());
        $this->assertSame(['0177'], $this->person->rufnummern()->wherePivot('inaktuell', false)->pluck('vorwahl')->all());
        $this->assertTrue($aufgabe->refresh()->inaktuell);
        $this->assertSame('Technik', $this->zuordnung->aufgaben()->where('inaktuell', false)->sole()->funktion_freitext);
        $this->assertSame('2026-12-10', $this->zuordnung->refresh()->aktualisierung_bestaetigt_am->toDateString());
    }

    public function test_verwerfen_und_anfrage_an_der_zuordnung(): void
    {
        $r = Mitarbeiterrueckmeldung::query()->create(['person_gemeinde_id' => $this->zuordnung->id, 'online_id' => 8,
            'status' => Mitarbeiterrueckmeldung::GEAENDERT, 'stand' => Mitarbeiterrueckmeldung::OFFEN, 'daten' => ['person' => []]]);
        Livewire::test(Mitarbeiterrueckmeldungen::class)->callTableAction('verwerfen', $r);
        $this->assertSame(Mitarbeiterrueckmeldung::VERWORFEN, $r->refresh()->stand);

        Livewire::test(Mitarbeiterrueckmeldungen::class)->callAction('anfragen', ['monate' => 0, 'gemeinden' => [],
            'betreff' => Mitarbeiteraktualisierung::BETREFF, 'text' => Mitarbeiteraktualisierung::TEXT])->assertHasNoActionErrors();
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m): bool => $m->hasTo('max@example.org'));
        $this->assertNotNull($this->zuordnung->refresh()->aktualisierung_angefragt_am);

        Livewire::test(PersonGemeindeRelationManager::class, ['ownerRecord' => $this->person, 'pageClass' => PersonBearbeiten::class])
            ->assertSee('angefragt am 13.12.2026')
            ->callTableAction('aktualisierung', $this->zuordnung, ['betreff' => 'Bitte prüfen', 'text' => '{Anrede} {Link_aendern}'])
            ->assertHasNoTableActionErrors();
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m): bool => str_contains($m->klartext, 'persgmdrueckmeldung.php'));
        Mail::assertSentCount(2);
    }

    public function test_uebersichtsblatt_mit_qr_code(): void
    {
        $blatt = Uebersichtsblatt::blatt($this->zuordnung->load(['person', 'gemeinde']), null);
        $this->assertSame('Musterstraße 1', $blatt['angaben']['Straße, Nr.']);
        $this->assertSame('77777 Musterstadt', $blatt['angaben']['PLZ, Ort']);
        $this->assertSame('max@example.org', $blatt['angaben']['E-Mail-Adresse']);
        $this->assertStringContainsString('12345', $blatt['angaben']['Telefon']);
        $this->assertNull($blatt['qr']);

        // an der Person: ein Blatt mit QR-Code, die Abfrage ist hochgeladen
        Livewire::test(PersonGemeindeRelationManager::class, ['ownerRecord' => $this->person, 'pageClass' => PersonBearbeiten::class])
            ->callTableAction('uebersichtsblatt', $this->zuordnung)->assertFileDownloaded('uebersichtsblatt-gemeindemitarbeit-mustermann-max.pdf');
        $this->assertContains('persgmdeintragen.php', array_column($this->aufrufe, 0));
        $this->assertNotNull($this->zuordnung->refresh()->rueckmeldecode);
        $this->assertDatabaseHas('protokoll', ['tabelle' => 'personen', 'datensatz_id' => $this->person->id,
            'hinweis' => Uebersichtsblatt::SCHREIBEN.' als PDF mit QR-Code']);

        // an der Gemeinde: Max hat eine E-Mail-Adresse und fehlt deshalb, Erika ohne E-Mail-Adresse bekommt ein Blatt
        $gemeinde = $this->zuordnung->gemeinde;
        $erika = Person::query()->create(['nachname' => 'Musterfrau', 'vorname' => 'Erika', 'geschlecht' => 20]);
        $ohne = PersonGemeinde::query()->create(['person_id' => $erika->id, 'gemeinde_id' => $gemeinde->id]);
        $ohne->aufgaben()->create(['art' => 10, 'funktion' => 10100]);
        $seite = Livewire::test(PersonGemeindeRelationManager::class, ['ownerRecord' => $gemeinde, 'pageClass' => GemeindeBearbeiten::class]);
        $seite->callTableAction('uebersichtsblaetter', data: ['ohne_mail' => true, 'mit_aufgabe' => true])
            ->assertFileDownloaded('uebersichtsblatt-gemeindemitarbeit-musterfrau-erika.pdf');
        $seite->callTableAction('uebersichtsblaetter', data: ['ohne_mail' => false, 'mit_aufgabe' => true])
            ->assertFileDownloaded('uebersichtsblatt-gemeindemitarbeit-2-personen.pdf');

        // ohne Onlinekomponente: Blatt ohne QR-Code
        config(['munus.online.adresse' => null]);
        $ergebnis = app(Uebersichtsblatt::class)->erstellen(collect([$ohne->load(['person', 'gemeinde'])]), $this->benutzer);
        $this->assertSame(1, $ergebnis['anzahl']);
        $this->assertStringStartsWith('%PDF', (string) $ergebnis['pdf']);
        $this->assertDatabaseHas('protokoll', ['datensatz_id' => $erika->id, 'hinweis' => Uebersichtsblatt::SCHREIBEN.' als PDF']);
    }

    private static function knoten(int $id, int $zuordnungId, string $code, int $status, string $zusatz = ''): string
    {
        return "<Gemeindemitarbeiter><GM_ID>$id</GM_ID><PersGmd_ID>$zuordnungId</PersGmd_ID><GM_Link_ZC>$code</GM_Link_ZC>"
            ."<GM_Status>$status</GM_Status><GM_Link_bestaetigt_am>2026-12-10</GM_Link_bestaetigt_am>"
            .'<Adr_PLZ>77777</Adr_PLZ><Adr_Ort>Musterstadt</Adr_Ort><Adr_Nr_von>1</Adr_Nr_von><Email_Adresse>max@example.org</Email_Adresse>'
            ."<Tel_Vorwahl>07777</Tel_Vorwahl><Tel_Rufnummer>12345</Tel_Rufnummer>$zusatz<Aufgaben></Aufgaben></Gemeindemitarbeiter>";
    }
}

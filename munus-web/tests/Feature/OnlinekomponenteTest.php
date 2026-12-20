<?php

namespace Tests\Feature;

use App\Filament\Pages\Einstellungen;
use App\Filament\Pages\Onlinekomponente;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Models\Benutzer;
use App\Models\Einstellung;
use App\Models\Emailadresse;
use App\Models\Freizeit;
use App\Models\Freizeitdokument;
use App\Models\OnlineAbgleich;
use App\Models\Onlineanmeldung;
use App\Models\Ressource;
use App\Models\Rolle;
use App\Models\Verband;
use App\Online\Abholen;
use App\Online\Aufraeumen;
use App\Online\Bestaetigungslink;
use App\Online\Hochladen;
use App\Online\Newsletterabgleich;
use App\Online\OnlineFehler;
use App\Online\Signatur;
use App\Online\Uebernehmen;
use App\Online\Verbindung;
use App\Versand\Abmeldung;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use Tests\TestCase;

class OnlinekomponenteTest extends TestCase
{
    use RefreshDatabase;

    private const SCHLUESSEL = '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(MusterStammdatenSeeder::class);
        config(['munus.online' => ['adresse' => 'https://anmeldung.example.org/', 'schluessel' => self::SCHLUESSEL,
            'nur_https' => true, 'zugang_benutzer' => null, 'zugang_kennwort' => null, 'zeitlimit' => 10]]);
        $this->freizeit = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'titel_geschlecht' => 'die', 'ort' => 'Musterstadt',
            'land' => 1, 'art' => 1000, 'alter_min' => 10, 'alter_max' => 15, 'teilnehmer_max' => 30, 'preis' => 120.5, 'beginn' => '2027-08-01 10:00:00', 'ende' => '2027-08-14 16:00:00']);
        $this->anmelden('verwaltung');
    }

    private function anmelden(string $rolle): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    /** Antwort der Onlinekomponente im XML-Format */
    private static function xml(string $knoten, int $rueckmeldung, string $text = 'OK', array $weitere = []): string
    {
        $inhalt = "<Rueckmeldung>$rueckmeldung</Rueckmeldung><Rueckmeldung_Klartext>$text</Rueckmeldung_Klartext>";
        foreach ($weitere as $name => $wert) {
            $inhalt .= "<$name>$wert</$name>";
        }

        return "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<$knoten>$inhalt</$knoten>";
    }

    public function test_signatur_entspricht_den_testvektoren_aus_munus_1(): void
    {
        $nonce = '0123456789abcdef0123456789abcdef';
        $leer = hash('sha256', '');

        $get = Signatur::text('GET', 'importiert.php', 'ID=42', 1700000000, $nonce, $leer);
        $this->assertSame('93159ec77a184ed7ea40c441328b2f72fd64b1e549db0c92daff82d5158ad1b6', Signatur::berechnen(self::SCHLUESSEL, $get));

        $inhalt = 'FZ_ID=1001&FZ_Titel=Sommerfreizeit%20am%20See';
        $this->assertSame($inhalt, http_build_query(['FZ_ID' => '1001', 'FZ_Titel' => 'Sommerfreizeit am See'], '', '&', PHP_QUERY_RFC3986));
        $post = Signatur::text('POST', 'freizeiten_insert.php', '', 1700000000, $nonce, hash('sha256', $inhalt));
        $this->assertSame('8bbec7b2e4a3c9670b662d088cd219c81da6daf4c36049db1741e867b3da2c1b', Signatur::berechnen(self::SCHLUESSEL, $post));

        $kontrolltext = Signatur::kontrolltext(['DS_ID' => '11', 'DS_Dateiendung' => 'pdf'], ['uploadfile' => '%PDF-1.4 Test']);
        $this->assertSame('004f8fbf59dcd8d54aadbb9379660c6d0a034f7dfc1536f877cf7159ab1252df', hash('sha256', $kontrolltext));
        $upload = Signatur::text('POST', 'dokumentenspeicher_insert.php', '', 1700000000, $nonce, hash('sha256', $kontrolltext));
        $this->assertSame('e7bd71905ec82f2606430a167efaa8dc52fca1e3def892a33b196212e98e1d5b', Signatur::berechnen(self::SCHLUESSEL, $upload));
    }

    public function test_aufruf_ist_signiert_und_fehler_sind_verstaendlich(): void
    {
        Http::fake([
            'anmeldung.example.org/verbindungstest.php' => Http::response(self::xml('Verbindungstest', 1, 'OK', ['Serverzeit' => time(), 'Freizeiten' => 3, 'Katalogwerte' => 9])),
            'anmeldung.example.org/katalogwerte_liste_insert.php' => Http::response(self::xml('Katalogwerte', -1, 'Falscher Zugangscode!'), 403),
        ]);

        $ergebnis = app(Hochladen::class)->verbindungstest();
        $this->assertSame(3, $ergebnis['freizeiten']);
        Http::assertSent(function (Request $anfrage): bool {
            $text = Signatur::text('GET', 'verbindungstest.php', '', (int) $anfrage->header('X-Munus-Zeit')[0],
                $anfrage->header('X-Munus-Nonce')[0], hash('sha256', ''));

            return $anfrage->url() === 'https://anmeldung.example.org/verbindungstest.php'
                && $anfrage->header('X-Munus-Signatur')[0] === Signatur::berechnen(self::SCHLUESSEL, $text);
        });

        try {
            app(Hochladen::class)->kataloge();
            $this->fail('Ablehnung erwartet');
        } catch (OnlineFehler $e) {
            $this->assertStringContainsString('Zugang abgelehnt', $e->getMessage());
            $this->assertStringStartsWith('Katalogwerte hochladen:', $e->getMessage(), 'Die Meldung nennt den Schritt');
        }
        $this->assertDatabaseHas('online_abgleiche', ['art' => 'kataloge', 'erfolgreich' => false]);
        $this->assertDatabaseHas('online_abgleiche', ['art' => 'verbindungstest', 'erfolgreich' => true]);

        config(['munus.online.adresse' => 'http://anmeldung.example.org']);
        $this->expectExceptionMessage('https://');
        (new Verbindung)->holen('verbindungstest.php');
    }

    public function test_freizeit_wird_mit_optionen_gruppen_und_dokumenten_hochgeladen(): void
    {
        Storage::fake('local');
        Http::fake(fn (Request $anfrage) => Http::response(self::xml('Antwort', 1)));
        $verband = Verband::query()->create(['name' => 'Beispielverband']);
        $this->freizeit->weitereVeranstalter()->attach($verband->id);
        $this->freizeit->update(['online_gruppe' => true, 'online_optionsfeld_2' => 'Fotos erlaubt', 'online_mitarbeitercode' => 'team-27']);
        $option = $this->freizeit->optionen()->create(['titel' => 'T-Shirt-Größe']);
        foreach (['S', 'M', 'L'] as $i => $titel) {
            $option->ressourcen()->create(['titel' => $titel, 'sortierung' => $i, 'online_gesperrt' => $titel === 'L']);
        }
        $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Gruppe Nord', 'zugangscode' => 'NORD1']);
        Storage::disk('local')->put('freizeitdokumente/flyer.pdf', '%PDF-1.4 Test');
        $this->freizeit->dokumente()->create(['zweck' => 320, 'datei' => 'freizeitdokumente/flyer.pdf', 'dateiname' => 'Flyer.pdf']);

        $anzahl = app(Hochladen::class)->freizeit($this->freizeit);

        $this->assertSame(7, $anzahl); // Option, 2 Auswahlmöglichkeiten, Gruppe, Veranstalter, Dokument, Freizeit
        $skripte = collect(Http::recorded())->map(fn (array $paar): string => basename(parse_url($paar[0]->url(), PHP_URL_PATH)))->all();
        $this->assertSame(['freizeitoptionen_delete.php', 'ressourcen_delete.php', 'ressourcen_delete.php', 'dokumentenspeicher_delete.php',
            'fzver_delete.php', 'freizeitoptionen_insert.php', 'ressourcen_insert.php', 'ressourcen_insert.php', 'ressourcen_insert.php',
            'fzver_insert.php', 'dokumentenspeicher_insert.php', 'freizeiten_insert.php'], $skripte);

        Http::assertSent(function (Request $anfrage): bool {
            if (! str_ends_with($anfrage->url(), 'freizeiten_insert.php')) {
                return false;
            }
            parse_str($anfrage->body(), $felder);

            return $felder['FZ_Titel'] === 'Sommerfreizeit' && $felder['FZ_Titel_Geschlecht'] === 'die'
                && $felder['FZ_Preis'] === '120.50' && $felder['FZ_Beginn'] === '2027-08-01'
                && $felder['FZ_online_Einzelanmeldung'] === '-1' && $felder['FZ_online_Gruppenanmeldung'] === '0'
                && $felder['FZ_online_Optionsfeld_2'] === '-1' && $felder['FZ_online_Optionsfeld_2_Beschr'] === 'Fotos erlaubt'
                && $felder['FZ_online_MA_Code'] === 'TEAM27' && strlen($felder['FZ_online_MA_ZC']) === 16
                && $felder['FZ_weitere_Veranstalter'] === '-1';
        });
        Http::assertSent(fn (Request $anfrage): bool => str_ends_with($anfrage->url(), 'dokumentenspeicher_insert.php')
            && $anfrage->isMultipart() && $anfrage->hasFile('uploadfile', '%PDF-1.4 Test', 'Flyer.pdf'));

        $this->freizeit->refresh();
        $this->assertTrue($this->freizeit->online);
        $this->assertNotNull($this->freizeit->online_am);
        $this->assertSame('https://anmeldung.example.org/formular.php?fz='.$this->freizeit->id, Hochladen::anmeldeadresse($this->freizeit));
        $this->assertDatabaseHas('online_abgleiche', ['art' => 'freizeit', 'freizeit_id' => $this->freizeit->id, 'erfolgreich' => true, 'anzahl' => 7]);

        app(Hochladen::class)->freizeitEntfernen($this->freizeit);
        $this->assertFalse($this->freizeit->refresh()->online);

        Freizeitdokument::query()->first()->delete();
        Storage::disk('local')->assertMissing('freizeitdokumente/flyer.pdf');
    }

    public function test_pruefung_vor_dem_hochladen(): void
    {
        Http::fake();
        $this->freizeit->update(['online_einzelanmeldung' => false, 'online_gruppenanmeldung' => true, 'online_mitarbeitercode' => 'x!']);
        $this->freizeit->optionen()->create(['titel' => 'Zimmer'])->ressourcen()->create(['titel' => 'Einzelzimmer']);

        $fehler = Hochladen::pruefen($this->freizeit);
        $this->assertCount(3, $fehler);
        $this->assertStringContainsString('Feld „Gruppe“', $fehler[0]);
        $this->assertStringContainsString('Mitarbeitercode', $fehler[1]);
        $this->assertStringContainsString('mindestens zwei Auswahlmöglichkeiten', $fehler[2]);

        $this->expectException(OnlineFehler::class);
        try {
            app(Hochladen::class)->freizeit($this->freizeit);
        } finally {
            Http::assertNothingSent();
            $this->assertSame(1, OnlineAbgleich::query()->where('erfolgreich', false)->count());
        }
    }

    public function test_verbandsliste_und_kataloge(): void
    {
        Http::fake([
            '*/verbandsliste_insert.php' => Http::response(self::xml('Verbandsliste', 1)),
            '*/katalogwerte_liste_insert.php' => function (Request $anfrage) {
                parse_str($anfrage->body(), $felder);

                return Http::response(self::xml('Katalogwerte', count(json_decode($felder['Katalogwerte'], true))));
            },
        ]);
        Verband::query()->create(['name' => 'Musterjugendverband e.V.', 'online_adresse' => 'anmeldung.example.org/', 'in_app_anzeigen' => true]);
        Verband::query()->create(['name' => 'Ohne App', 'online_adresse' => 'https://x.example.org']);

        $this->assertSame(1, app(Hochladen::class)->verbandsliste());
        Http::assertSent(function (Request $anfrage): bool {
            parse_str($anfrage->body(), $felder);

            return ($felder['Anzahl'] ?? null) === '1' && $felder['VER_Online_URL_1'] === 'https://anmeldung.example.org';
        });

        $anzahl = app(Hochladen::class)->kataloge();
        $this->assertGreaterThan(0, $anzahl);
        Http::assertSent(function (Request $anfrage) use ($anzahl): bool {
            if (! str_ends_with($anfrage->url(), '/katalogwerte_liste_insert.php')) {
                return false;
            }
            parse_str($anfrage->body(), $felder);
            $schluessel = array_column(json_decode($felder['Katalogwerte'], true), 'Kat_Schluessel');

            return (int) $felder['Anzahl'] === $anzahl && count($schluessel) === $anzahl
                && array_intersect($schluessel, [47, 48]) === [];
        });
        Http::assertNotSent(fn (Request $anfrage): bool => str_ends_with($anfrage->url(), '/katalogwerte_insert.php'));
    }

    public function test_kataloge_einzeln_bei_aelterer_onlinekomponente(): void
    {
        Http::fake([
            '*/katalogwerte_liste_insert.php' => Http::response('Nicht gefunden', 404),
            '*' => Http::response(self::xml('Katalogwerte', 1)),
        ]);

        $anzahl = app(Hochladen::class)->kataloge();
        $this->assertGreaterThan(0, $anzahl);
        Http::assertSent(fn (Request $anfrage): bool => str_ends_with($anfrage->url(), '/katalogwerte_delete.php'));
        Http::assertNotSent(function (Request $anfrage): bool {
            parse_str($anfrage->body(), $felder);

            return in_array($felder['Kat_Schluessel'] ?? null, ['47', '48'], true);
        });
    }

    public function test_fehlermeldung_nennt_den_schritt(): void
    {
        Http::fake(['*' => Http::response('Gateway Timeout', 504)]);

        $this->expectException(OnlineFehler::class);
        $this->expectExceptionMessage('Katalogwerte hochladen: Die Onlinekomponente meldet einen Fehler (HTTP 504)');
        app(Hochladen::class)->kataloge();
    }

    public function test_oberflaeche(): void
    {
        Http::fake(['*' => Http::response(self::xml('Verbindungstest', 1, 'OK', ['Serverzeit' => time(), 'Freizeiten' => 0, 'Katalogwerte' => 0]))]);

        Livewire::test(Onlinekomponente::class)->assertOk()->assertSee('https://anmeldung.example.org')
            ->callAction('verbindungstest')->assertNotified();
        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->getRouteKey()])
            ->assertActionVisible('online')->assertActionHidden('offline')
            ->fillForm(['online_mitarbeitercode' => 'ab'])->call('save')->assertHasFormErrors(['online_mitarbeitercode']);

        $this->anmelden('mitarbeiter');
        $this->get(Onlinekomponente::getUrl())->assertForbidden();
        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->getRouteKey()])->assertActionHidden('online');
    }

    /**
     * Gegen die echte Onlinekomponente (onlinekomponente/web), wenn sie läuft: In der CI startet der
     * Ablauf sie mit dem PHP-Server und setzt ONLINE_TEST_ADRESSE.
     */
    public function test_gegen_die_echte_onlinekomponente(): void
    {
        $adresse = getenv('ONLINE_TEST_ADRESSE');
        if (! $adresse) {
            $this->markTestSkipped('ONLINE_TEST_ADRESSE ist nicht gesetzt.');
        }
        Storage::fake('local');
        config(['munus.online.adresse' => $adresse, 'munus.online.schluessel' => getenv('ONLINE_TEST_SCHLUESSEL'), 'munus.online.nur_https' => false]);

        $option = $this->freizeit->optionen()->create(['titel' => 'T-Shirt-Größe']);
        $option->ressourcen()->create(['titel' => 'S']);
        $option->ressourcen()->create(['titel' => 'M', 'aufpreis' => 5]);
        Storage::disk('local')->put('freizeitdokumente/titel.png', base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=='));
        $this->freizeit->dokumente()->create(['zweck' => 310, 'datei' => 'freizeitdokumente/titel.png', 'dateiname' => 'Titel.png']);

        $hochladen = app(Hochladen::class);
        $this->assertGreaterThan(0, $hochladen->kataloge());
        $this->assertSame(5, $hochladen->freizeit($this->freizeit));
        $this->assertSame(5, $hochladen->freizeit($this->freizeit), 'Erneutes Hochladen ersetzt die Angaben');
        $this->assertGreaterThanOrEqual(1, $hochladen->verbindungstest()['freizeiten']);

        $formular = Http::get(rtrim($adresse, '/').'/formular.php?fz='.$this->freizeit->id);
        $this->assertStringContainsString('Sommerfreizeit', $formular->body());
        $liste = Http::get(rtrim($adresse, '/').'/freizeitliste.php')->json();
        $this->assertContains($this->freizeit->id, array_column($liste['freizeiten'] ?? [], 'id'));

        // Stufe A3: eine Anmeldung direkt in die Datenbank der Onlinekomponente schreiben, abholen
        // und übernehmen; online ist sie danach gelöscht.
        if ($datenbank = getenv('ONLINE_TEST_DATENBANK')) {
            $online = new \PDO('mysql:host='.env('DB_HOST', '127.0.0.1').';port='.env('DB_PORT', 3306).';dbname='.$datenbank.';charset=utf8mb4',
                (string) env('DB_USERNAME'), (string) env('DB_PASSWORD'));
            $online->prepare('INSERT INTO Anmeldung (Anmeldung_ZC, FZ_ID, Anmeldung_Status_Person, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, '
                .'Pers_Geschlecht, Adr_Strasse, Adr_Nr_von, Adr_PLZ, Adr_Ort, Email_Adresse, Anmeldung_Datum, Anmeldung_Zeit, Anmeldung_IP) '
                .'VALUES (?, ?, 100, ?, ?, ?, 20, ?, 3, ?, ?, ?, CURDATE(), CURTIME(), ?)')
                ->execute(['testzc', $this->freizeit->id, 'Muster', 'Mia', '2014-05-04', 'Musterstraße', '77777', 'Musterstadt', 'mia@example.org', '127.0.0.1']);
            $online->prepare('INSERT INTO Anmeldung_Res (Anmeldung_ID, FZ_ID, FZO_ID, FZO_Titel, Res_ID, Res_Titel) VALUES (?, ?, ?, ?, ?, ?)')
                ->execute([$online->lastInsertId(), $this->freizeit->id, $option->id, $option->titel, $option->ressourcen()->first()->id, 'S']);

            $this->assertSame(1, app(Abholen::class)->anmeldungen());
            $this->assertSame(0, (int) $online->query('SELECT COUNT(*) FROM Anmeldung')->fetchColumn());
            $this->assertSame(0, (int) $online->query('SELECT COUNT(*) FROM Anmeldung_Res')->fetchColumn());
            $eingang = Onlineanmeldung::query()->sole();
            $this->assertSame([$this->freizeit->id, 'Mia', 'S'], [$eingang->freizeit_id, $eingang->vorname, $eingang->optionen[0]['ressource']]);
            $anmeldung = app(Uebernehmen::class)->uebernehmen($eingang, null);

            // Stufe A4: Bestätigungslink anlegen, aufrufen und die Rückmeldung abholen
            $link = app(Bestaetigungslink::class)->anlegen($anmeldung);
            $this->assertStringContainsString('Vielen Dank', Http::get($link)->body());
            $this->assertSame(1, app(Abholen::class)->rueckmeldungen());
            $this->assertNotNull($anmeldung->fresh()->empfang_bestaetigt_am);
            $this->assertSame(0, (int) $online->query('SELECT COUNT(*) FROM Anmeldebestaetigung')->fetchColumn());
            $this->assertStringContainsString('nicht (mehr) gültig', Http::get($link)->body());

            // Abmeldung vom Newsletter mit einem Klick (RFC 8058)
            $mail = Emailadresse::query()->create(['adresse' => 'leser@example.org']);
            $zaehlen = fn (): int => (int) $online->query("SELECT COUNT(*) FROM Newslettersperre WHERE NLS_Email_Adresse = 'leser@example.org'")->fetchColumn();
            $online->exec("DELETE FROM Newslettersperre WHERE NLS_Email_Adresse = 'leser@example.org'");
            $link = Abmeldung::link('leser@example.org');
            $seite = Http::get($link);
            $this->assertStringContainsString("value='Abmelden'", $seite->body());
            $this->assertSame(0, $zaehlen(), 'Der Aufruf des Links allein sperrt nichts.');
            $falsch = Http::asForm()->post(preg_replace('/s=[0-9a-f]{64}/', 's='.str_repeat('0', 64), $link), ['List-Unsubscribe' => 'One-Click']);
            $this->assertSame(400, $falsch->status());
            $this->assertSame(0, $zaehlen());
            $abmelden = Http::asForm()->post($link, ['List-Unsubscribe' => 'One-Click']);
            $this->assertTrue($abmelden->successful());
            $this->assertStringContainsString('Sie sind abgemeldet', $abmelden->body());
            Http::asForm()->post($link, ['List-Unsubscribe' => 'One-Click']);
            $this->assertSame(1, $zaehlen(), 'Ein zweiter Klick legt keine zweite Sperre an.');
            $this->assertGreaterThanOrEqual(1, app(Newsletterabgleich::class)->sperren()['anzahl']);
            $this->assertTrue($mail->fresh()->newslettersperre);
        }

        $hochladen->freizeitEntfernen($this->freizeit);
    }

    public function test_vergangene_freizeiten_werden_automatisch_entfernt(): void
    {
        Http::fake(fn (Request $anfrage) => Http::response(self::xml('Antwort', 1)));
        Carbon::setTestNow('2027-09-01 10:00:00');
        $herbst = Freizeit::query()->create(['titel' => 'Herbstfreizeit', 'beginn' => '2027-08-20 10:00:00', 'ende' => '2027-08-25 16:00:00']);
        $this->freizeit->forceFill(['online' => true])->saveQuietly();   // Ende 14.08.: mehr als 14 Tage her
        $herbst->forceFill(['online' => true])->saveQuietly();           // Ende 25.08.: noch nicht fällig

        $this->assertSame(14, Aufraeumen::tage());
        $this->artisan('munus:online-aufraeumen', ['--nur-pruefen' => true])->expectsOutputToContain('Sommerfreizeit')->assertSuccessful();
        $this->artisan('munus:online-aufraeumen')->expectsOutput('Entfernt: 1 Freizeiten, Fehler: 0.')->assertSuccessful();
        $this->assertFalse($this->freizeit->refresh()->online);
        $this->assertTrue($herbst->refresh()->online);
        Http::assertSent(fn (Request $anfrage): bool => str_ends_with($anfrage->url(), '/freizeiten_delete.php') && $anfrage['FZ_ID'] == $this->freizeit->id);

        // Frist 7 Tage über die Einstellungen; „Nie“ schaltet ab
        Livewire::test(Einstellungen::class)->set('data.entfernen_tage', 7)->call('speichern');
        $this->assertSame(['entfernt' => 1, 'fehler' => 0], Aufraeumen::ausfuehren());
        $herbst->forceFill(['online' => true])->saveQuietly();
        Einstellung::setzen(Aufraeumen::EINSTELLUNG, 0);
        $this->assertSame(['entfernt' => 0, 'fehler' => 0], Aufraeumen::ausfuehren());
        Carbon::setTestNow();
    }
}

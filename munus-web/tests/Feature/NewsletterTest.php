<?php

namespace Tests\Feature;

use App\Datenschutz\Dubletten;
use App\Filament\Resources\Newsletter\Beziehungen\AbosRelationManager;
use App\Filament\Resources\Newsletter\Seiten\NewsletterBearbeiten;
use App\Filament\Resources\Newsletter\Seiten\NewsletterListe;
use App\Mail\SerienmailNachricht;
use App\Models\Benutzer;
use App\Models\Emailadresse;
use App\Models\Newsletter;
use App\Models\Newsletterabo;
use App\Models\Person;
use App\Models\Rolle;
use App\Online\Abholen;
use App\Online\Hochladen;
use App\Versand\Abmeldung;
use App\Versand\Empfaengerauswahl;
use App\Versand\Serienmail;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Livewire\Livewire;
use Tests\TestCase;

/** Newsletter, Abos und Sperren aus der Onlinekomponente, Abmeldelink (Stufe A5b) */
class NewsletterTest extends TestCase
{
    use RefreshDatabase;

    private Benutzer $benutzer;

    private Newsletter $rundbrief;

    private Newsletter $termine;

    private string $abos = '';

    private string $sperren = '';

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
        $this->rundbrief = Newsletter::query()->create(['titel' => 'Rundbrief', 'beschreibung' => 'Viermal im Jahr']);
        $this->termine = Newsletter::query()->create(['titel' => 'Termine']);

        Http::fake(function (Request $anfrage) {
            $skript = basename(parse_url($anfrage->url(), PHP_URL_PATH));
            $this->aufrufe[] = [$skript, $anfrage->method() === 'POST' ? $anfrage->data() : []];

            return Http::response(match ($skript) {
                'newsletterabos_select.php' => '<?xml version="1.0"?><Newsletterabos><Rueckmeldung>1</Rueckmeldung>'.$this->abos.'</Newsletterabos>',
                'newslettersperre_select.php' => '<?xml version="1.0"?><NLS><Rueckmeldung>1</Rueckmeldung>'.$this->sperren.'</NLS>',
                default => '<?xml version="1.0"?><Antwort><Rueckmeldung>1</Rueckmeldung><Rueckmeldung_Klartext>OK</Rueckmeldung_Klartext></Antwort>',
            });
        });
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function abo(int $id, int $newsletter, string $adresse, string $code): void
    {
        $this->abos .= "<Newsletterabo><NLA_ID>{$id}</NLA_ID><NL_ID>{$newsletter}</NL_ID><VER_ID>1</VER_ID><Email_Adresse>{$adresse}</Email_Adresse>"
            ."<NLA_ZC>{$code}</NLA_ZC><NLA_Datum>2026-12-12</NLA_Datum><NLA_Zeit>20:00:00</NLA_Zeit><NLA_IP></NLA_IP><NLA_Browser></NLA_Browser>"
            .'<NLA_bestaetigt>1</NLA_bestaetigt></Newsletterabo>';
    }

    private function sperre(int $id, string $adresse): void
    {
        $this->sperren .= "<Sperrungen><NLS_ID>{$id}</NLS_ID><NLS_Email_Adresse>{$adresse}</NLS_Email_Adresse>"
            .'<NLS_Datum>2026-12-12</NLS_Datum><NLS_Zeit>20:00:00</NLS_Zeit><NLS_IP></NLS_IP></Sperrungen>';
    }

    /** @return list<string> */
    private function markiert(string $skript, string $feld): array
    {
        return array_values(array_map(fn (array $a): string => (string) $a[1][$feld],
            array_filter($this->aufrufe, fn (array $a): bool => $a[0] === $skript)));
    }

    public function test_abos_abholen_ersetzt_die_auswahl(): void
    {
        $max = Emailadresse::query()->where('adresse', 'max.mustermann@example.org')->firstOrFail();
        Newsletterabo::query()->create(['newsletter_id' => $this->termine->id, 'emailadresse_id' => $max->id, 'beginn' => '2026-01-01']);
        // Max wählt nur noch den Rundbrief; eine neue Adresse wählt beides
        $this->abo(1, $this->rundbrief->id, 'Max.Mustermann@example.org', 'ABC');
        $this->abo(2, $this->rundbrief->id, 'neu@example.org', 'DEF');
        $this->abo(3, $this->termine->id, 'neu@example.org', 'DEF');

        $ergebnis = app(Abholen::class)->newsletterabos();

        $this->assertSame(['anzahl' => 2, 'hinweise' => []], $ergebnis);
        $this->assertSame(['1', '2', '3'], $this->markiert('newsletterabos_update.php', 'NLA_ID'));
        $this->assertSame('2026-12-12', $max->newsletterabos()->where('newsletter_id', $this->termine->id)->first()->ende->toDateString());
        $this->assertTrue($max->newsletterabos()->where('newsletter_id', $this->rundbrief->id)->whereNull('ende')->exists());
        $neu = Emailadresse::query()->where('adresse', 'neu@example.org')->sole();
        $this->assertSame(2, $neu->newsletterabos()->whereNull('ende')->count());
        $this->assertSame([], $neu->inhaberliste());
        $this->assertSame(Newsletterabo::ONLINE, $neu->newsletterabos()->value('quelle'));

        // „Alle Abos löschen“ (Newsletter 0) beendet alles; erneutes Wählen belebt wieder
        $this->abos = '';
        $this->abo(4, 0, 'neu@example.org', 'GHI');
        app(Abholen::class)->newsletterabos();
        $this->assertSame(0, $neu->newsletterabos()->whereNull('ende')->count());
        $this->abos = '';
        $this->abo(5, $this->termine->id, 'neu@example.org', 'JKL');
        app(Abholen::class)->newsletterabos();
        $this->assertSame([$this->termine->id], $neu->newsletterabos()->whereNull('ende')->pluck('newsletter_id')->all());
        $this->assertSame(2, $neu->newsletterabos()->count());
    }

    public function test_sperren_abholen_auch_mehrfach_und_unbekannt(): void
    {
        $doppelt = Emailadresse::query()->create(['adresse' => 'MAX.mustermann@example.org']);
        $this->sperre(7, 'max.mustermann@example.org');
        $this->sperre(8, 'unbekannt@example.org');

        $ergebnis = app(Abholen::class)->newslettersperren();

        $this->assertSame(1, $ergebnis['anzahl']);
        $this->assertSame(1, $ergebnis['unbekannt']);
        $this->assertStringContainsString('2-mal gespeichert', $ergebnis['hinweise'][0]);
        $this->assertSame(2, Emailadresse::query()->where('newslettersperre', true)->count());
        $this->assertTrue($doppelt->fresh()->newslettersperre);
        $this->assertSame(['8'], $this->markiert('nlsfehlerhafteemail.php', 'NLS_ID'));
        $this->assertSame(['7', '8'], $this->markiert('newslettersperre_update.php', 'NLS_ID'));
    }

    public function test_hochladen(): void
    {
        $this->termine->update(['aktuell' => false]);
        $this->assertSame(1, app(Hochladen::class)->newsletter());
        $aufrufe = array_values(array_filter($this->aufrufe, fn (array $a): bool => $a[0] === 'newsletter_insert.php'));
        $this->assertCount(2, $aufrufe);
        $this->assertSame('2', $aufrufe[0][1]['Aufrufart']);
        $this->assertSame(['1', (string) $this->rundbrief->id, 'Rundbrief', 'Viermal im Jahr'],
            [$aufrufe[1][1]['Aufrufart'], $aufrufe[1][1]['NL_ID'], $aufrufe[1][1]['NL_Titel'], $aufrufe[1][1]['NL_Beschreibung']]);
    }

    public function test_versand_an_abonnenten_mit_abmeldelink(): void
    {
        $max = Emailadresse::query()->where('adresse', 'max.mustermann@example.org')->firstOrFail();
        $gesperrt = Emailadresse::query()->create(['adresse' => 'gesperrt@example.org', 'newslettersperre' => true]);
        $beendet = Emailadresse::query()->create(['adresse' => 'beendet@example.org']);
        $ohne = Emailadresse::query()->create(['adresse' => 'leser@example.org']);
        foreach ([[$max, null], [$gesperrt, null], [$beendet, '2026-12-01'], [$ohne, null]] as [$mail, $ende]) {
            Newsletterabo::query()->create(['newsletter_id' => $this->rundbrief->id, 'emailadresse_id' => $mail->id, 'beginn' => '2026-01-01', 'ende' => $ende]);
        }

        $auswahl = ['kreis' => 'newsletter', 'newsletter_id' => $this->rundbrief->id];
        $empfaenger = Empfaengerauswahl::empfaenger($auswahl);
        $this->assertSame(['leser@example.org', 'max.mustermann@example.org'], $empfaenger->pluck('email')->sort()->values()->all());
        $this->assertTrue(Empfaengerauswahl::istNewsletter($auswahl));

        $versand = Serienmail::anlegen($auswahl, 'Rundbrief Dezember', "{Anrede},\n\nneue Termine.", [], $this->benutzer);
        $this->assertTrue($versand->newsletter);
        $this->assertSame('Abonnenten eines Newsletters: Rundbrief', $versand->empfaengerkreis);
        Serienmail::paket($versand);

        // Abmeldung mit einem Klick (RFC 8058): Link je Adresse signiert, Groß- und Kleinschreibung gleich
        $signatur = hash_hmac('sha256', 'newsletterabmeldung|max.mustermann@example.org', str_repeat('MusterSchluessel', 3));
        $link = 'https://anmeldung.example.org/newsletterabmeldung.php?ea=max.mustermann%40example.org&s='.$signatur;
        $this->assertSame($link, Abmeldung::link('max.mustermann@example.org'));
        $this->assertSame($signatur, Abmeldung::signatur(' Max.Mustermann@Example.org '));
        $this->assertNotSame($signatur, Abmeldung::signatur('erika.mustermann@example.org'));

        Mail::assertSent(SerienmailNachricht::class, 2);
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m): bool => $m->hasTo('max.mustermann@example.org')
            && str_contains($m->inhaltHtml, 'Lieber Max')
            && str_contains($m->inhaltHtml, e($link))
            && str_contains($m->klartext, 'Keine Newsletter mehr erhalten: '.$link)
            && $m->headers()->text['List-Unsubscribe'] === '<'.$link.'>'
            && $m->headers()->text['List-Unsubscribe-Post'] === 'List-Unsubscribe=One-Click');
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m): bool => $m->hasTo('leser@example.org')
            && str_contains($m->inhaltHtml, 'Hallo leser@example.org'));

        // Gewöhnliche Serienmail ohne Newslettersperre: kein Abmeldelink
        $person = Person::query()->where('vorname', 'Erika')->firstOrFail();
        $versand = Serienmail::anlegen(['kreis' => 'personen', 'personen' => [$person->id]], 'Einladung', 'Hallo', [], $this->benutzer);
        $this->assertFalse($versand->newsletter);
        Serienmail::paket($versand);
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m): bool => $m->hasTo('erika.mustermann@example.org')
            && ! str_contains($m->inhaltHtml, 'newsletterabmeldung.php') && $m->headers()->text === []);

        // Testmail eines Newsletters: Der Abmeldelink gilt dem Benutzer, nicht dem ersten Empfänger
        Serienmail::testmail('Rundbrief', '{Anrede}', [], Empfaengerauswahl::person($person), $this->benutzer, true);
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m): bool => $m->betreffzeile === '[Testmail] Rundbrief'
            && str_contains($m->klartext, Abmeldung::link($this->benutzer->emailadresse))
            && ! str_contains($m->klartext, 'ea=erika.mustermann'));

        // Mit Newslettersperre beachten gilt die Mail als Newsletter; ohne Onlinekomponente bittet der Hinweis um Antwort
        config(['munus.online.adresse' => null]);
        $versand = Serienmail::anlegen(['kreis' => 'personen', 'personen' => [$person->id], 'newslettersperre' => true], 'Info', 'Hallo', [], $this->benutzer);
        $this->assertTrue($versand->newsletter);
        Serienmail::paket($versand);
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m): bool => $m->betreffzeile === 'Info'
            && str_contains($m->klartext, 'antworte bitte kurz auf diese Mail'));
    }

    public function test_dubletten_behalten_abos_und_sperren(): void
    {
        $eins = Emailadresse::query()->create(['adresse' => 'doppelt@example.org']);
        $zwei = Emailadresse::query()->create(['adresse' => 'Doppelt@example.org', 'newslettersperre' => true]);
        Newsletterabo::query()->create(['newsletter_id' => $this->rundbrief->id, 'emailadresse_id' => $eins->id, 'beginn' => '2025-01-01', 'ende' => '2025-06-01']);
        Newsletterabo::query()->create(['newsletter_id' => $this->rundbrief->id, 'emailadresse_id' => $zwei->id, 'beginn' => '2026-01-01']);
        Newsletterabo::query()->create(['newsletter_id' => $this->termine->id, 'emailadresse_id' => $zwei->id, 'beginn' => '2026-02-01']);
        $this->assertNotContains($zwei->id, Dubletten::verwaist('emailadresse'));
        $this->assertContains($eins->id, Dubletten::verwaist('emailadresse'), 'Nur laufende Abos schützen vor dem Löschen.');

        Dubletten::kontakteZusammenfuehren('emailadresse', [$eins->id, $zwei->id]);

        $eins->refresh();
        $this->assertTrue($eins->newslettersperre);
        $this->assertNull($zwei->fresh());
        $this->assertSame(2, $eins->newsletterabos()->whereNull('ende')->count());
    }

    public function test_oberflaeche(): void
    {
        Livewire::test(NewsletterListe::class)->assertOk()->assertSee('Rundbrief')->callAction('hochladen')
            ->assertNotified('2 Newsletter hochgeladen');
        Livewire::test(AbosRelationManager::class, ['ownerRecord' => $this->rundbrief, 'pageClass' => NewsletterBearbeiten::class])
            ->callTableAction('hinzufuegen', data: ['adresse' => 'neu@example.org'])
            ->assertNotified('Abo eingetragen')
            ->assertSee('neu@example.org');
        $abo = Newsletterabo::query()->sole();
        $this->assertSame(Newsletterabo::MANUELL, $abo->quelle);
        Livewire::test(AbosRelationManager::class, ['ownerRecord' => $this->rundbrief, 'pageClass' => NewsletterBearbeiten::class])
            ->callTableAction('beenden', $abo);
        $this->assertSame('2026-12-13', $abo->fresh()->ende->toDateString());

        // Ohne Recht „newsletter.versenden“ keine Newsletter
        $mitarbeiter = Benutzer::factory()->create();
        $mitarbeiter->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->flushSession();
        $this->actingAs($mitarbeiter)->get(NewsletterListe::getUrl())->assertForbidden();
    }
}

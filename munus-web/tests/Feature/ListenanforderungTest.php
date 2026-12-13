<?php

namespace Tests\Feature;

use App\Listen\Teilnehmerlistenanforderung;
use App\Mail\SerienmailNachricht;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Listenanforderung;
use App\Models\OnlineAbgleich;
use App\Models\Person;
use App\Models\Rolle;
use App\Online\Abholen;
use App\Online\Listenanforderungen;
use App\Versand\Freizeitmail;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/** Teilnehmerlistenanforderung (Liste 74, Stufe A5a) */
class ListenanforderungTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    /** @var list<string> */
    private array $anforderungen = [];

    /** @var list<string> */
    private array $markiert = [];

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        config(['munus.online' => ['adresse' => 'https://anmeldung.example.org', 'schluessel' => str_repeat('MusterSchluessel', 3),
            'nur_https' => true, 'zugang_benutzer' => null, 'zugang_kennwort' => null, 'zeitlimit' => 10]]);
        $this->freizeit = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'titel_geschlecht' => 'die', 'art' => 1000, 'ort' => 'Musterstadt',
            'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00']);
        $this->freizeit->forceFill(['online' => true, 'online_zugangscode' => 'AbCdEf1234567890'])->save();
        foreach (['Max' => [Anmeldung::AUFGABE_FREIZEITLEITER], 'Erika' => []] as $vorname => $aufgaben) {
            Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => Person::query()->where('vorname', $vorname)->value('id'),
                'status' => Anmeldung::STATUS_MITARBEITER, 'aufgaben' => $aufgaben]);
        }
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);
        Mail::fake();

        Http::fake(function (Request $anfrage) {
            $skript = basename(parse_url($anfrage->url(), PHP_URL_PATH));
            if ($skript === 'teilnehmerlistenanforderung_update.php') {
                $this->markiert[] = $anfrage['TLA_ID'];
            }

            return Http::response($skript === 'teilnehmerlistenanforderung_select.php'
                ? "<?xml version=\"1.0\"?>\n<TLA><Rueckmeldung>1</Rueckmeldung>".implode('', $this->anforderungen).'</TLA>'
                : '<?xml version="1.0"?><Antwort><Rueckmeldung>1</Rueckmeldung><Rueckmeldung_Klartext>OK</Rueckmeldung_Klartext></Antwort>');
        });
    }

    private function anforderung(int $id, string $art, ?string $code = null, ?int $freizeit = null): void
    {
        $this->anforderungen[] = '<Anforderung><TLA_ID>'.$id.'</TLA_ID><FZ_ID>'.($freizeit ?? $this->freizeit->id).'</FZ_ID>'
            .'<Pers_ID>0</Pers_ID><Email_ID>0</Email_ID><FZ_online_MA_ZC>'.($code ?? 'AbCdEf1234567890').'</FZ_online_MA_ZC>'
            .'<TLA_Listenart>'.$art.'</TLA_Listenart><TLA_Datum>2026-12-12</TLA_Datum><TLA_Zeit>18:30:00</TLA_Zeit><TLA_IP>192.0.2.1</TLA_IP></Anforderung>';
    }

    public function test_liste_geht_an_die_freizeitleiter(): void
    {
        $this->anforderung(5, 'MS');
        $ergebnis = app(Abholen::class)->listenanforderungen(auth()->user());

        $this->assertSame(['anzahl' => 1, 'versendet' => 1, 'probleme' => []], $ergebnis);
        $a = Listenanforderung::query()->sole();
        $this->assertSame(Listenanforderung::VERSENDET, $a->stand);
        $this->assertSame('2026-12-12 18:30', $a->angefordert_am->format('Y-m-d H:i'));
        $this->assertSame(['5'], $this->markiert);
        Mail::assertSent(SerienmailNachricht::class, 1);
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m): bool => $m->hasTo('max.mustermann@example.org')
            && count($m->dateien) === 1 && str_contains($m->klartext, 'am 12.12.2026 wurde über die Onlinekomponente die Liste „Mitarbeiterliste“'));
        $this->assertTrue(OnlineAbgleich::query()->where('art', 'listenanforderungen')->where('anzahl', 1)->exists());

        // Erneut geliefert (z. B. Markierung fehlgeschlagen): nicht noch einmal senden, nur markieren
        $ergebnis = app(Abholen::class)->listenanforderungen(auth()->user());
        $this->assertSame(0, $ergebnis['anzahl']);
        Mail::assertSent(SerienmailNachricht::class, 1);
        $this->assertSame(['5', '5'], $this->markiert);
    }

    public function test_falscher_code_unbekannte_liste_leere_liste_und_ohne_leiter(): void
    {
        $this->anforderung(1, 'TS', 'Falsch123');
        $this->anforderung(2, 'BC');
        $this->anforderung(3, 'WL');
        $andere = Freizeit::query()->create(['titel' => 'Herbstfreizeit', 'art' => 1000, 'beginn' => '2027-10-01 10:00', 'ende' => '2027-10-05 16:00']);
        $andere->forceFill(['online' => true, 'online_zugangscode' => 'Zweiter12345678'])->save();
        $this->anforderung(4, 'TS', 'Zweiter12345678', $andere->id);

        $ergebnis = app(Abholen::class)->listenanforderungen(auth()->user());

        $this->assertSame(4, $ergebnis['anzahl']);
        $this->assertSame(1, $ergebnis['versendet']);
        $this->assertCount(3, $ergebnis['probleme']);
        $stand = Listenanforderung::query()->orderBy('online_id')->pluck('stand')->all();
        $this->assertSame([Listenanforderung::ABGELEHNT, Listenanforderung::UNBEKANNT, Listenanforderung::LEER, Listenanforderung::FEHLER], $stand);
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m): bool => $m->dateien === [] && str_contains($m->klartext, 'derzeit leer'));
        Mail::assertSent(SerienmailNachricht::class, 1);
        $this->assertSame(['1', '2', '3', '4'], $this->markiert);
    }

    public function test_liste_74_mit_links_und_im_infopaket(): void
    {
        $liste = new Teilnehmerlistenanforderung($this->freizeit);
        $zeilen = $liste->datensaetze();
        $this->assertCount(count(Listenanforderungen::LISTEN) + 2, $zeilen);
        $this->assertSame('https://anmeldung.example.org/tnlistenanforderung.php?FID='.$this->freizeit->id.'&LA=TS&ZC=AbCdEf1234567890', $zeilen[0]['Link']);
        $this->assertStringEndsWith('&sp=ma&qi=TLA', $zeilen[array_key_last($zeilen)]['Link']);
        $this->assertContains('teilnehmerlistenanforderung', Freizeitmail::infopaket(auth()->user()));

        $this->freizeit->forceFill(['online' => false])->save();
        $this->assertSame([], (new Teilnehmerlistenanforderung($this->freizeit))->datensaetze());
    }
}

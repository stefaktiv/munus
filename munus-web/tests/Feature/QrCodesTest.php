<?php

namespace Tests\Feature;

use App\Filament\Pages\Einstellungen;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Models\Benutzer;
use App\Models\Einstellung;
use App\Models\Freizeit;
use App\Models\Konto;
use App\Models\Rolle;
use App\Models\Verband;
use App\Online\Hochladen;
use App\Qr\GiroCode;
use App\Qr\QrCode;
use App\Versand\Druck;
use chillerlan\QRCode\QRCode as Leser;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use InvalidArgumentException;
use Livewire\Livewire;
use Tests\TestCase;

class QrCodesTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    private Verband $verband;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(MusterStammdatenSeeder::class);
        config(['munus.online' => ['adresse' => 'https://anmeldung.example.org/', 'schluessel' => str_repeat('a', 64),
            'nur_https' => true, 'zugang_benutzer' => null, 'zugang_kennwort' => null, 'zeitlimit' => 10]]);
        $this->verband = Verband::query()->create(['name' => 'Musterjugendverband e.V.']);
        Einstellung::setzen(Druck::EINSTELLUNG_ABSENDER, $this->verband->id);
        $this->freizeit = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'art' => 1000, 'preis' => 290,
            'beginn' => '2027-08-01 10:00', 'ende' => '2027-08-10 16:00']);
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);
    }

    private function konto(array $daten = [], bool $zumVerband = true): Konto
    {
        $konto = Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'iban' => 'DE02 1203 0000 0000 2020 51', 'bic' => 'BYLADEM1001', ...$daten]);
        if ($zumVerband) {
            $this->verband->konten()->attach($konto->id);
        }

        return $konto;
    }

    public function test_girocode_nach_epc_standard(): void
    {
        $text = GiroCode::text('Musterjugendverband e.V.', 'de02 1203 0000 0000 2020 51', 'BYLADEM1001', 120.5, 'Sommerfreizeit Max Mustermann');
        $this->assertSame("BCD\n002\n1\nSCT\nBYLADEM1001\nMusterjugendverband e.V.\nDE02120300000000202051\nEUR120.50\n\n\nSommerfreizeit Max Mustermann", $text);

        // Ohne BIC und Betrag; Zeilenumbrüche im Verwendungszweck werden zu Leerzeichen
        $this->assertSame("BCD\n002\n1\nSCT\n\nVerband\nDE02120300000000202051\n\n\n\nZeile 1 Zeile 2", GiroCode::text('Verband', 'DE02120300000000202051', null, null, "Zeile 1\nZeile 2"));

        // Höchstens 331 Byte, auch mit Umlauten
        $lang = GiroCode::text(str_repeat('Ä', 80), 'DE02120300000000202051', null, 1, str_repeat('Ü', 200));
        $this->assertLessThanOrEqual(331, strlen($lang));
        $this->assertSame(70, mb_strlen(explode("\n", $lang)[5]));
    }

    public function test_girocode_lehnt_ungueltige_angaben_ab(): void
    {
        foreach ([['', 'DE02120300000000202051', 10.0], ['Verband', 'DE02120300000000202052', 10.0], ['Verband', 'DE02120300000000202051', 0.0]] as [$empfaenger, $iban, $betrag]) {
            try {
                GiroCode::text($empfaenger, $iban, null, $betrag, null);
                $this->fail('Keine Ausnahme für '.$iban);
            } catch (InvalidArgumentException $e) {
                $this->assertStringContainsString('GiroCode', $e->getMessage());
            }
        }
    }

    public function test_konto_der_freizeit_vor_standardkonto(): void
    {
        $this->assertNull($this->freizeit->zahlungskonto());
        $this->assertNull(GiroCode::fuerFreizeit($this->freizeit, 50, 'Anzahlung'));

        // Kein Zahlungskonto: Barkonto, ohne IBAN, privat (keinem Verband zugeordnet, kein Onlinebanking)
        $this->konto(['barkonto' => true]);
        $this->konto(['iban' => null]);
        $this->konto([], false);
        $this->assertNull(Konto::standardkonto());

        // Erstes Zahlungskonto des Absenders
        $standard = $this->konto();
        $this->assertTrue($standard->is($this->freizeit->zahlungskonto()));

        // In den Einstellungen gewählt (Onlinebanking-Konto ohne Verband)
        $gewaehlt = $this->konto(['iban' => 'DE89370400440532013000', 'onlinebanking' => true, 'inhaber' => null], false);
        Einstellung::setzen(Konto::EINSTELLUNG_STANDARDKONTO, $gewaehlt->id);
        $this->assertTrue($gewaehlt->is($this->freizeit->fresh()->zahlungskonto()));
        $this->assertStringContainsString("\nMusterjugendverband e.V.\nDE89370400440532013000\nEUR50.00\n", GiroCode::fuerFreizeit($this->freizeit, 50, 'Anzahlung'));

        // Konto der Freizeit hat Vorrang, solange es aktuell ist
        $eigenes = $this->konto(['iban' => 'GB82WEST12345698765432', 'inhaber' => 'Freizeitkasse']);
        $this->freizeit->update(['konto_id' => $eigenes->id]);
        $this->assertTrue($eigenes->is($this->freizeit->fresh()->zahlungskonto()));
        $eigenes->update(['aktuell' => false]);
        $this->assertTrue($gewaehlt->is($this->freizeit->fresh()->zahlungskonto()));
    }

    public function test_konto_in_freizeit_und_einstellungen_waehlen(): void
    {
        $standard = $this->konto();
        $eigenes = $this->konto(['iban' => 'DE89370400440532013000']);

        Livewire::test(Einstellungen::class)->assertSchemaStateSet(['standardkonto' => null])
            ->fillForm(['standardkonto' => $eigenes->id])->call('speichern')->assertHasNoFormErrors();
        $this->assertSame($eigenes->id, (int) Einstellung::wert(Konto::EINSTELLUNG_STANDARDKONTO));

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->getRouteKey()])
            ->fillForm(['konto_id' => $standard->id])->call('save')->assertHasNoFormErrors();
        $this->assertSame($standard->id, $this->freizeit->fresh()->konto_id);
    }

    public function test_qr_code_des_anmeldeformulars(): void
    {
        $this->assertSame('https://anmeldung.example.org/formular.php?fz='.$this->freizeit->id.'&qi=qr', Hochladen::qrAdresse($this->freizeit));
        $this->assertSame('https://anmeldung.example.org/formular.php?fz='.$this->freizeit->id.'&ga=1&qi=qr', Hochladen::qrAdresse($this->freizeit, true));

        $svg = QrCode::svg(Hochladen::qrAdresse($this->freizeit));
        $this->assertStringStartsWith('<?xml', $svg);
        $this->assertStringContainsString('<svg', $svg);

        if (! QrCode::pngMoeglich()) {
            $this->markTestSkipped('PHP-Erweiterung GD fehlt.');
        }
        $png = QrCode::png(Hochladen::qrAdresse($this->freizeit));
        $this->assertStringStartsWith("\x89PNG", $png);
        $this->assertSame(Hochladen::qrAdresse($this->freizeit), (string) (new Leser)->readFromBlob($png));

        $giro = GiroCode::text('Musterjugendverband e.V.', 'DE02120300000000202051', null, 290, 'Sommerfreizeit Jürgen');
        $this->assertSame($giro, (string) (new Leser)->readFromBlob(QrCode::png($giro)));

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->getRouteKey()])
            ->assertActionVisible('qrcode')
            ->callAction(TestAction::make('qrcode'), ['link' => 'anmeldung', 'format' => 'png'])
            ->assertHasNoFormErrors()
            ->assertFileDownloaded('QR-Code Anmeldung '.$this->freizeit->id.'.png');
    }

    public function test_qr_code_bei_eigener_anmeldeseite(): void
    {
        $this->freizeit->update(['online_adresse_extern' => 'https://www.example.org/anmeldung']);
        $this->assertSame('https://www.example.org/anmeldung', Hochladen::qrAdresse($this->freizeit));
        $this->assertNull(Hochladen::qrAdresse($this->freizeit, true));

        config(['munus.online.adresse' => null]);
        $this->freizeit->update(['online_adresse_extern' => null]);
        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->getRouteKey()])->assertActionHidden('qrcode');
    }
}

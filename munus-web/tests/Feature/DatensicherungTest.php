<?php

namespace Tests\Feature;

use App\Datenschutz\Datensicherung;
use App\Filament\Pages\Datensicherung as DatensicherungSeite;
use App\Filament\Pages\Serienmail;
use App\Listen\Notfallkontakte;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\PersonBeziehung;
use App\Models\Protokolleintrag;
use App\Models\Recht;
use App\Models\Rolle;
use App\Models\Rufnummer;
use App\Versand\Empfaenger;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Livewire\Livewire;
use RuntimeException;
use Tests\TestCase;
use ZipArchive;

class DatensicherungTest extends TestCase
{
    use RefreshDatabase;

    private const KENNWORT = 'sicher-genug-123';

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed(MusterStammdatenSeeder::class);
        config(['mail.default' => 'array', 'mail.from.address' => 'munus@example.org', 'munus.mail_umleitung' => null]);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function benutzer(string $recht, string $mail): Benutzer
    {
        $benutzer = Benutzer::factory()->create(['emailadresse' => $mail]);
        $benutzer->rechte()->attach(Recht::query()->where('kuerzel', $recht)->firstOrFail());

        return $benutzer;
    }

    public function test_sicherung_enthaelt_alle_tabellen_entschluesselt_und_ist_geschuetzt(): void
    {
        $verwalter = $this->benutzer('benutzer.verwalten', 'verwalter@example.org');
        $this->actingAs($sicherer = $this->benutzer('daten.sichern', 'sicherer@example.org'));
        Person::query()->create(['vorname' => 'Lena', 'nachname' => 'Muster', 'krankheiten' => 'Heuschnupfen']);

        $ergebnis = Datensicherung::erstellen(self::KENNWORT);
        $zip = new ZipArchive;
        $this->assertTrue($zip->open($ergebnis['datei']));
        $this->assertFalse($zip->getFromName('tabellen/personen.csv'), 'ohne Kennwort lesbar');
        $zip->setPassword(self::KENNWORT);
        $personen = (string) $zip->getFromName('tabellen/personen.csv');
        $this->assertStringContainsString('Heuschnupfen', $personen);
        $this->assertStringContainsString('Datensicherung von Munus', (string) $zip->getFromName('LIESMICH.txt'));
        $this->assertNotFalse($zip->locateName('tabellen/katalogwerte.csv'));
        $this->assertFalse($zip->locateName('tabellen/sitzungen.csv'));
        $zip->close();
        @unlink($ergebnis['datei']);
        $this->assertContains('personen', Datensicherung::tabellen());
        $this->assertSame(['krankheiten', 'religion'], collect(Datensicherung::verschluesselt()['personen'][1])->sort()->values()->all());

        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'datensicherung')->where('benutzer_id', $sicherer->id)->exists());
        $mails = app('mail.manager')->mailer('array')->getSymfonyTransport()->messages();
        $this->assertCount(1, $mails);
        $this->assertSame($verwalter->emailadresse, $mails->first()->getEnvelope()->getRecipients()[0]->getAddress());

        $this->expectException(RuntimeException::class);
        Datensicherung::erstellen('kurz');
    }

    public function test_seite_nur_mit_recht_und_mit_bestaetigung(): void
    {
        $mitarbeiter = Benutzer::factory()->create();
        $mitarbeiter->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($mitarbeiter)->get(DatensicherungSeite::getUrl())->assertForbidden();

        $this->flushSession();
        $this->actingAs($this->benutzer('daten.sichern', 'sicherer@example.org'))->get(DatensicherungSeite::getUrl())->assertOk();
        Livewire::test(DatensicherungSeite::class)
            ->fillForm(['kennwort' => self::KENNWORT, 'kennwort_confirmation' => self::KENNWORT, 'anmeldekennwort' => 'falsch', 'verstanden' => false])
            ->call('sichern')
            ->assertHasFormErrors(['anmeldekennwort', 'verstanden']);
        $this->assertFalse(Protokolleintrag::query()->where('tabelle', 'datensicherung')->exists());

        Livewire::test(DatensicherungSeite::class)
            ->fillForm(['kennwort' => self::KENNWORT, 'kennwort_confirmation' => self::KENNWORT, 'anmeldekennwort' => 'munus', 'verstanden' => true])
            ->call('sichern')
            ->assertHasNoFormErrors()
            ->assertFileDownloaded();
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'datensicherung')->exists());
    }

    public function test_mailadressen_als_csv_ohne_doppelte(): void
    {
        $empfaenger = collect([
            new Empfaenger('person', 1, 'Max Muster', null, 'Max', 'Muster', 'Musterstadt', null, 'max@example.org', 10),
            new Empfaenger('person', 2, 'Maxi Muster', null, 'Maxi', 'Muster', null, null, 'MAX@example.org', 20),
            new Empfaenger('person', 3, 'Ohne Mail', null, 'Ohne', 'Mail'),
        ]);
        $antwort = Serienmail::csv($empfaenger);
        ob_start();
        $antwort->sendContent();
        $inhalt = (string) ob_get_clean();

        $zeilen = explode("\n", trim(str_replace("\u{FEFF}", '', $inhalt)));
        $this->assertCount(2, $zeilen);
        $this->assertSame('E-Mail-Adresse;Anrede;Vorname;Nachname;Name;Gemeinde', $zeilen[0]);
        $this->assertSame('max@example.org;"Lieber Max";Max;Muster;"Max Muster";Musterstadt', $zeilen[1]);
    }

    public function test_notfallkontakte_mit_eltern_bei_minderjaehrigen(): void
    {
        $this->actingAs($this->benutzer('freizeiten.dokumente', 'leitung@example.org'));
        $freizeit = Freizeit::query()->create(['titel' => 'Zeltlager', 'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00']);
        $lena = Person::query()->create(['vorname' => 'Lena', 'nachname' => 'Muster', 'geburtsdatum' => '2015-03-01']);
        $paul = Person::query()->create(['vorname' => 'Paul', 'nachname' => 'Beispiel', 'geburtsdatum' => '2014-05-01']);
        $erika = Person::query()->create(['vorname' => 'Erika', 'nachname' => 'Muster', 'geburtsdatum' => '1985-01-01']);
        $lena->rufnummern()->attach(Rufnummer::query()->create(['vorwahl' => '07777', 'rufnummer' => '111', 'mobil' => true]));
        $erika->rufnummern()->attach(Rufnummer::query()->create(['vorwahl' => '07777', 'rufnummer' => '222', 'privat' => true]));
        $erika->rufnummern()->attach(Rufnummer::query()->create(['vorwahl' => '07777', 'rufnummer' => '333', 'fax' => true]));
        PersonBeziehung::query()->create(['person_id' => $lena->id, 'bezugsperson_id' => $erika->id, 'beziehung' => 201]);
        foreach ([$lena, $paul] as $person) {
            Anmeldung::query()->create(['freizeit_id' => $freizeit->id, 'person_id' => $person->id, 'status' => Anmeldung::STATUS_TEILNEHMER]);
        }

        $liste = new Notfallkontakte($freizeit);
        $zeilen = collect($liste->datensaetze())->keyBy('Vorname');
        $this->assertSame('(07777) 111 (mobil)', $zeilen['Lena']['Eigene Rufnummern']);
        $this->assertSame('Vater/Mutter: Erika Muster, (07777) 222 (privat)', $zeilen['Lena']['Notfallkontakte']);
        $this->assertNull($liste->farbe($zeilen['Lena']));
        $this->assertNull($zeilen['Paul']['Notfallkontakte']);
        $this->assertNotNull($liste->farbe($zeilen['Paul']), 'Minderjährige ohne Kontakt sind markiert');
        $this->assertTrue($liste->vertraulich());
    }
}

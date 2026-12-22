<?php

namespace Tests\Feature;

use App\Filament\Pages\Serienmail as SerienmailSeite;
use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Filament\Resources\Mailversaende\Seiten\MailversandAnsehen;
use App\Filament\Resources\Personen\Seiten\PersonenListe;
use App\Filament\Widgets\VersandFortschritt;
use App\Mail\SerienmailNachricht;
use App\Models\Benutzer;
use App\Models\Emailadresse;
use App\Models\Mailversand;
use App\Models\MailversandEmpfaenger;
use App\Models\Person;
use App\Models\Rolle;
use App\Support\Tagesaufgaben;
use App\Versand\Serienmail;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Mail\MailManager;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Mail;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class SerienmailTest extends TestCase
{
    use RefreshDatabase;

    private Benutzer $benutzer;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed(MusterStammdatenSeeder::class);
        config(['mail.from.address' => 'munus@example.org', 'munus.mail_umleitung' => null]);
        Mail::fake();
        $this->benutzer = $this->anmelden('verwaltung');
        $this->benutzer->update(['signatur' => "Admin Munus\nMusterjugendverband"]);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function anmelden(string $rolle): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    private function person(string $vorname, ?string $mail, int $geschlecht = 30, array $mailangaben = []): Person
    {
        $person = Person::query()->create(['vorname' => $vorname, 'nachname' => 'Muster', 'geschlecht' => $geschlecht]);
        if ($mail !== null) {
            $person->emailadressen()->attach(Emailadresse::query()->create(['adresse' => $mail, 'privat' => true, ...$mailangaben]));
        }

        return $person;
    }

    /** @return array{0: array<string, mixed>, 1: list<Person>} */
    private function auswahl(): array
    {
        $personen = [
            $this->person('Max', 'max@example.org', 10),
            $this->person('Erika', 'erika@example.org', 20),
            $this->person('Jonas', 'JONAS@example.org'),
            $this->person('Zwilling', 'jonas@example.org'),
            $this->person('Ohne', null),
            $this->person('Gesperrt', 'sperre@example.org', 30, ['newslettersperre' => true]),
        ];

        return [['kreis' => 'personen', 'personen' => array_map(fn (Person $p) => $p->id, $personen)], $personen];
    }

    public function test_versand_mit_platzhaltern_signatur_und_anhang(): void
    {
        [$auswahl] = $this->auswahl();
        $versand = Serienmail::anlegen([...$auswahl, 'newslettersperre' => true], 'Einladung für {Vorname}',
            "{Anrede},\n\nwir laden **Dich** ein. <script>x</script>", [['name' => 'einladung.pdf', 'mime' => 'application/pdf', 'daten' => '%PDF-test']], $this->benutzer);

        // Ohne E-Mail-Adresse und mit Sperre fehlen; doppelte Adresse nur einmal
        $this->assertSame(['erika@example.org', 'JONAS@example.org', 'max@example.org'], $versand->empfaenger()->orderBy('adresse')->pluck('adresse')->all());
        $this->assertSame('Auswahl aus der Personenliste: 6 Personen', $versand->empfaengerkreis);
        $this->assertSame([MailversandEmpfaenger::WARTEND => 3], $versand->staende());

        $this->assertSame(2, Serienmail::paket($versand, 2));
        $this->assertSame(1, Serienmail::paket($versand, 2));
        $this->assertSame(0, Serienmail::paket($versand, 2));
        $this->assertSame([MailversandEmpfaenger::GESENDET => 3], $versand->staende());

        Mail::assertSent(SerienmailNachricht::class, 3);
        Mail::assertSent(SerienmailNachricht::class, function (SerienmailNachricht $m): bool {
            return $m->hasTo('erika@example.org') && $m->betreffzeile === 'Einladung für Erika'
                && str_contains($m->inhaltHtml, 'Liebe Erika,') && str_contains(Serienmail::html("Zeile 1\nZeile 2"), 'Zeile 1<br>') && str_contains($m->inhaltHtml, '<strong>Dich</strong>')
                && ! str_contains($m->inhaltHtml, '<script>') && str_contains($m->inhaltHtml, 'Admin Munus<br')
                && str_contains($m->klartext, "-- \nAdmin Munus") && $m->hasReplyTo($this->benutzer->emailadresse)
                && $m->hasFrom('munus@example.org') && count($m->attachments()) === 1;
        });
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m) => $m->hasTo('max@example.org') && str_contains($m->inhaltHtml, 'Lieber Max'));
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m) => $m->hasTo('JONAS@example.org') && str_contains($m->inhaltHtml, 'Hallo Jonas'));
    }

    public function test_umleitung_fehler_und_erneut_senden(): void
    {
        [$auswahl] = $this->auswahl();
        $versand = Serienmail::anlegen($auswahl, 'Hallo', 'Text', [], $this->benutzer);
        $kaputt = $versand->empfaenger()->where('adresse', 'max@example.org')->firstOrFail();
        $kaputt->update(['adresse' => 'kein gültiger@@empfänger']);

        // Echter Versand (Mailer „array“): die ungültige Adresse scheitert, die anderen gehen raus
        Mail::swap(new MailManager(app()));
        Serienmail::paket($versand);
        $this->assertSame([MailversandEmpfaenger::FEHLER => 1, MailversandEmpfaenger::GESENDET => 3], $versand->staende());
        $this->assertNotEmpty($kaputt->fresh()->fehler);

        // Erneut senden mit Umleitung: geht an die Testadresse, der Betreff nennt den Empfänger
        Mail::fake();
        config(['munus.mail_umleitung' => 'test@example.org']);
        $this->assertSame(1, Serienmail::erneut($versand));
        Serienmail::paket($versand);
        $this->assertSame([MailversandEmpfaenger::GESENDET => 4], $versand->staende());
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m) => $m->hasTo('test@example.org')
            && $m->betreffzeile === '[Test, an kein gültiger@@empfänger] Hallo');
        Mail::assertSent(SerienmailNachricht::class, 1);
    }

    public function test_pruefungen_und_testmail(): void
    {
        [$auswahl] = $this->auswahl();
        try {
            Serienmail::anlegen(['kreis' => 'personen', 'personen' => [$this->person('Ohne', null)->id]], 'Betreff', 'Text', [], $this->benutzer);
            $this->fail('Ohne E-Mail-Adressen darf nichts angelegt werden.');
        } catch (ValidationException $e) {
            $this->assertStringContainsString('E-Mail-Adresse', implode(' ', $e->validator->errors()->all()));
        }
        $this->expectException(ValidationException::class);
        Serienmail::anlegen($auswahl, 'Betreff', 'Text', [['name' => 'gross.bin', 'mime' => 'application/octet-stream', 'daten' => str_repeat('x', Serienmail::ANHAENGE_MAX + 1)]], $this->benutzer);
    }

    public function test_aufraeumen_und_tagesaufgaben(): void
    {
        [$auswahl] = $this->auswahl();
        $alt = Serienmail::anlegen($auswahl, 'Alt', 'Alter Text', [['name' => 'a.txt', 'mime' => 'text/plain', 'daten' => 'abc']], $this->benutzer);
        $alt->forceFill(['angelegt_am' => now()->subMonths(13)])->save();
        $neu = Serienmail::anlegen($auswahl, 'Neu', 'Neuer Text', [], $this->benutzer);

        Cache::forget(Tagesaufgaben::schluessel());
        $this->assertSame(['fuehrungszeugnisse' => 0, 'krankheiten' => 0, 'papierkorb' => ['geloescht' => 0, 'anonymisiert' => 0, 'reduziert' => 0], 'mailversaende' => 1, 'online' => 0], Tagesaufgaben::ausfuehren());
        $this->assertNull(Tagesaufgaben::ausfuehren());

        $alt->refresh();
        $this->assertNull($alt->text);
        $this->assertNotNull($alt->inhalt_geloescht_am);
        $this->assertNull($alt->anhaenge()->first()->inhalt);
        $this->assertSame('a.txt', $alt->anhaenge()->first()->name);
        $this->assertSame(4, $alt->empfaenger()->count());
        $this->assertSame('Neuer Text', $neu->fresh()->text);
        $this->expectException(ValidationException::class);
        Serienmail::erneut($alt);
    }

    public function test_oberflaeche(): void
    {
        [$auswahl, $personen] = $this->auswahl();
        Livewire::test(PersonenListe::class)->set('suchfelder', ['nachname' => '*'])->call('personenSuchen')->callTableBulkAction('serienmail', $personen)
            ->assertRedirect(SerienmailSeite::getUrl(['auswahl' => 1]));
        Livewire::withQueryParams(['auswahl' => 1])->test(SerienmailSeite::class)->assertSet('data.kreis', 'personen');

        Livewire::test(SerienmailSeite::class)
            ->fillForm([...$auswahl, 'betreff' => 'Rundbrief', 'text' => '{Anrede}, viele Grüße'])
            ->assertSee('5 Empfänger mit E-Mail-Adresse (davon 1 mit schon vorkommender E-Mail-Adresse')
            ->call('testmail')
            ->assertNotified('Testmail an '.$this->benutzer->emailadresse.' gesendet.');
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m) => $m->hasTo($this->benutzer->emailadresse)
            && $m->betreffzeile === '[Testmail] Rundbrief' && str_contains($m->inhaltHtml, 'Liebe Erika'));

        Livewire::test(SerienmailSeite::class)
            ->fillForm([...$auswahl, 'betreff' => 'Rundbrief', 'text' => '{Anrede}, viele Grüße', 'anhaenge' => [UploadedFile::fake()->createWithContent('info.txt', 'Hallo')]])
            ->call('senden');
        $versand = Mailversand::query()->latest('id')->firstOrFail();
        $this->assertSame('info.txt', $versand->anhaenge()->value('name'));
        $this->assertSame(4, $versand->offen());
        Mail::assertSent(SerienmailNachricht::class, 1);

        // Die geöffnete Protokollseite sendet paketweise
        $this->get(MailversandResource::getUrl('ansehen', ['record' => $versand, 'senden' => 1]))->assertOk()->assertSee('Rundbrief');
        Livewire::test(VersandFortschritt::class, ['record' => $versand, 'starten' => true])
            ->assertSet('laeuft', true)->call('paket')->assertSet('laeuft', false)
            ->assertNotified('Versand beendet.');
        $this->assertSame([MailversandEmpfaenger::GESENDET => 4], $versand->staende());
        Livewire::test(MailversandAnsehen::class, ['record' => $versand->id])->assertOk();

        $this->anmelden('mitarbeiter');
        $this->assertFalse(SerienmailSeite::canAccess());
        $this->assertFalse(MailversandResource::canViewAny());
        Livewire::test(VersandFortschritt::class, ['record' => $versand, 'starten' => true])->assertSet('laeuft', false);
    }
}

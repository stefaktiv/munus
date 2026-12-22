<?php

namespace Tests\Feature;

use App\Filament\Pages\Auth\Profil;
use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitenListe;
use App\Filament\Resources\Fuehrungszeugnisse\Seiten\FuehrungszeugnisseVerwalten;
use App\Filament\Resources\Fuehrungszeugnisse\Widgets\FehlendeFuehrungszeugnisse;
use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Filament\Resources\Mailversaende\Seiten\MailversandAnsehen;
use App\Filament\Versand\Sofortversand;
use App\Listen\Buchhaltung\Finanzuebersicht;
use App\Listen\MitarbeiterlisteFuehrungszeugnisse;
use App\Listen\TeilnehmerlisteGruppenanmeldung;
use App\Listen\Warteliste;
use App\Mail\SerienmailNachricht;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Einstellung;
use App\Models\Emailadresse;
use App\Models\Freizeit;
use App\Models\Fuehrungszeugnis;
use App\Models\Mailversand;
use App\Models\MailversandEmpfaenger;
use App\Models\Person;
use App\Models\Ressource;
use App\Models\Rolle;
use App\Models\Verband;
use App\Versand\Druck;
use App\Versand\Empfaenger;
use App\Versand\Freizeitmail;
use App\Versand\Fuehrungszeugnisanforderung;
use App\Versand\Serienmail;
use Database\Seeders\MusterStammdatenSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Mail;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class MailsAusDerFreizeitTest extends TestCase
{
    use RefreshDatabase;

    private Benutzer $benutzer;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-11 10:00:00');
        $this->seed(MusterStammdatenSeeder::class);
        config(['mail.from.address' => 'munus@example.org', 'munus.mail_umleitung' => null]);
        Mail::fake();
        $verband = Verband::query()->create(['name' => 'Musterjugendverband e.V.']);
        Einstellung::setzen(Druck::EINSTELLUNG_ABSENDER, $verband->id);
        $this->freizeit = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'ort' => 'Musterstadt', 'preis' => 100,
            'beginn' => '2027-08-01 10:00:00', 'ende' => '2027-08-14 16:00:00', 'fuehrungszeugnis_erforderlich' => true]);
        $this->benutzer = $this->anmelden('verwaltung');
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

    private function person(string $vorname, ?string $mail, int $geschlecht = 30): Person
    {
        $person = Person::query()->create(['vorname' => $vorname, 'nachname' => 'Muster', 'geschlecht' => $geschlecht, 'geburtsdatum' => '2000-05-01']);
        if ($mail !== null) {
            $person->emailadressen()->attach(Emailadresse::query()->create(['adresse' => $mail, 'privat' => true]));
        }

        return $person;
    }

    private function anmeldung(Person $person, bool $mitarbeiter, ?array $aufgaben = null): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $person->id,
            'status' => $mitarbeiter ? Anmeldung::STATUS_MITARBEITER : 100, 'aufgaben' => $aufgaben]);
    }

    /** @return array{0: Anmeldung, 1: Anmeldung, 2: Anmeldung} Leiter, Mitarbeiter, Mitarbeiter ohne E-Mail-Adresse */
    private function besetzung(): array
    {
        $leiter = $this->anmeldung($this->person('Max', 'max@example.org', 10), true, [Anmeldung::AUFGABE_FREIZEITLEITER]);
        $kassierer = $this->anmeldung($this->person('Erika', 'erika@example.org', 20), true, [20]);
        $ohne = $this->anmeldung($this->person('Ohne', null), true);
        $this->anmeldung($this->person('Tim', 'tim@example.org'), false);
        $this->anmeldung($this->person('Tina', 'tina@example.org'), false);
        Fuehrungszeugnis::query()->create(['person_id' => $kassierer->person_id, 'ausgestellt_am' => today()->subYear(), 'eingesehen_am' => today()]);

        return [$leiter, $kassierer, $ohne];
    }

    public function test_listen_an_die_freizeitleitung(): void
    {
        [$leiter, $kassierer, $ohne] = $this->besetzung();

        $this->assertSame([$leiter->id], Freizeitmail::freizeitleiter($this->freizeit));
        $optionen = Freizeitmail::empfaengerOptionen($this->freizeit);
        $this->assertSame('Max Muster (Freizeitleiter) – max@example.org', $optionen[$leiter->id]);
        $this->assertStringEndsWith('– keine E-Mail-Adresse', $optionen[$ohne->id]);

        $text = Freizeitmail::text($this->freizeit);
        $this->assertStringContainsString('Derzeit sind 2 Teilnehmer angemeldet und sind 3 Mitarbeiter eingetragen.', $text);
        $this->assertStringContainsString('**Davon haben 2 noch kein gültiges Führungszeugnis vorgelegt.**', $text);
        $this->assertSame('Aktuelle Listen für Sommerfreizeit in Musterstadt (01.08.–14.08.2027)', Freizeitmail::betreff($this->freizeit));

        [$versand, $leer] = Freizeitmail::anlegen($this->freizeit, [$leiter->id, $kassierer->id, $ohne->id],
            Freizeitmail::infopaket($this->benutzer), 'Listen', $text, $this->benutzer);
        $this->assertSame(Mailversand::FREIZEIT, $versand->anlass);
        $this->assertSame($this->freizeit->id, $versand->freizeit_id);
        $this->assertSame(2, $versand->empfaenger()->count());
        $this->assertSame([], $leer);
        $this->assertSame(4, $versand->anhaenge()->whereNull('mailversand_empfaenger_id')->count());
        $this->assertSame(1, $this->freizeit->mailversaende()->count());

        Serienmail::paket($versand);
        $this->assertSame([MailversandEmpfaenger::GESENDET => 2], $versand->staende());
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m) => $m->hasTo('max@example.org')
            && str_contains($m->inhaltHtml, 'Lieber Max,') && str_contains($m->inhaltHtml, '<strong>Davon haben 2')
            && count($m->attachments()) === 4 && str_starts_with($m->dateien[0]['daten'], '%PDF'));

        // Nach drei Monaten sind die Personenlisten weg, Text und Empfänger bleiben
        $versand->forceFill(['angelegt_am' => now()->subMonths(4)])->save();
        Serienmail::aufraeumen();
        $this->assertSame(0, $versand->anhaenge()->whereNotNull('inhalt')->count());
        $this->assertSame($text, $versand->fresh()->text);
        $this->assertStringContainsString('(Inhalt gelöscht)', MailversandResource::anhangtext($versand));
        $this->expectException(ValidationException::class);
        Serienmail::erneut($versand);
    }

    public function test_pruefungen_und_rechte_bei_listen(): void
    {
        [$leiter] = $this->besetzung();
        $mitarbeiter = $this->anmelden('mitarbeiter');

        // Ohne Recht für die Buchhaltung und für Führungszeugnisse fehlen diese Listen
        $this->assertNotContains(Finanzuebersicht::schluessel(), Freizeitmail::infopaket($mitarbeiter));
        $alle = array_merge(...array_values(Freizeitmail::listenOptionen($mitarbeiter)));
        $this->assertArrayNotHasKey(MitarbeiterlisteFuehrungszeugnisse::schluessel(), $alle);
        $this->assertArrayHasKey(MitarbeiterlisteFuehrungszeugnisse::schluessel(),
            array_merge(...array_values(Freizeitmail::listenOptionen($this->benutzer))));

        $fehler = fn (callable $aufruf): string => (function () use ($aufruf): string {
            try {
                $aufruf();
            } catch (ValidationException $e) {
                return implode(' ', $e->validator->errors()->all());
            }

            return '';
        })();
        $this->assertStringContainsString('darf nicht', $fehler(fn () => Freizeitmail::anlegen($this->freizeit, [$leiter->id],
            [Finanzuebersicht::schluessel()], 'Listen', 'Text', $mitarbeiter)));
        $this->assertStringContainsString('Empfänger', $fehler(fn () => Freizeitmail::anlegen($this->freizeit, [],
            Freizeitmail::infopaket($mitarbeiter), 'Listen', 'Text', $mitarbeiter)));
        $this->assertStringContainsString('leer', $fehler(fn () => Freizeitmail::anlegen($this->freizeit, [$leiter->id],
            [Warteliste::schluessel()], 'Listen', 'Text', $this->benutzer)));

        // Sichtbarkeit im Protokoll: eigene immer, fremde nur mit dem passenden Recht
        [$versand] = Freizeitmail::anlegen($this->freizeit, [$leiter->id], Freizeitmail::infopaket($mitarbeiter), 'Listen', 'Text', $mitarbeiter);
        $this->assertTrue($versand->sichtbarFuer($mitarbeiter));
        $this->assertTrue($versand->sichtbarFuer($this->benutzer));
        $andere = Benutzer::factory()->create();
        $this->assertFalse($versand->sichtbarFuer($andere));
    }

    public function test_fuehrungszeugnis_anfordern(): void
    {
        $anna = $this->person('Anna', 'anna@example.org', 20);
        $bernd = $this->person('Bernd', 'bernd@example.org', 10);
        $ohne = $this->person('Ohne', null);
        Fuehrungszeugnis::query()->create(['person_id' => $bernd->id, 'ausgestellt_am' => '2022-06-01', 'eingesehen_am' => '2022-06-10']);
        $this->benutzer->update(['funktion' => 'Geschäftsführer']);

        $this->assertStringStartsWith('für Deine Mitarbeit im Musterjugendverband e.V. benötigen', Fuehrungszeugnisanforderung::absatz($anna));
        $this->assertStringContainsString('ausgestellt am 01.06.2022). Es gilt noch für alle Veranstaltungen bis 01.06.2027.',
            Fuehrungszeugnisanforderung::absatz($bernd));
        $this->assertStringStartsWith('%PDF', Fuehrungszeugnisanforderung::pdf($anna, $this->benutzer));

        $versand = Fuehrungszeugnisanforderung::anlegen(collect([$anna, $bernd, $ohne]), $this->benutzer);
        $this->assertSame(Mailversand::FUEHRUNGSZEUGNIS, $versand->anlass);
        $this->assertSame('Führungszeugnis: 2 Personen', $versand->empfaengerkreis);
        $this->assertSame(2, $versand->anhaenge()->whereNotNull('mailversand_empfaenger_id')->count());
        $this->assertSame([], Fuehrungszeugnisanforderung::zuletztAngefordert([$anna->id]));

        Serienmail::paket($versand);
        Mail::assertSent(SerienmailNachricht::class, 2);
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m) => $m->hasTo('anna@example.org')
            && str_contains($m->inhaltHtml, 'Liebe Anna,') && str_contains($m->inhaltHtml, 'benötigen wir von Dir')
            && count($m->dateien) === 1 && $m->dateien[0]['name'] === 'fuehrungszeugnis-anna-muster.pdf');
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m) => $m->hasTo('bernd@example.org')
            && str_contains($m->inhaltHtml, 'Lieber Bernd,') && str_contains($m->inhaltHtml, 'bis 01.06.2027')
            && $m->dateien[0]['name'] === 'fuehrungszeugnis-bernd-muster.pdf');

        $this->assertSame([$anna->id, $bernd->id], array_keys(Fuehrungszeugnisanforderung::zuletztAngefordert([$anna->id, $bernd->id, $ohne->id])));
        $this->assertSame('11.12.2026', Fuehrungszeugnisanforderung::zuletztText($anna->id));

        // Unterschrift: nur PNG oder JPEG als data-URL
        $this->benutzer->update(['unterschrift' => 'data:image/png;base64,iVBORw0KGgo=']);
        $this->assertNotNull(Fuehrungszeugnisanforderung::unterschrift($this->benutzer->fresh()));
        $this->benutzer->update(['unterschrift' => 'data:text/html;base64,PHNjcmlwdD4=']);
        $this->assertNull(Fuehrungszeugnisanforderung::unterschrift($this->benutzer->fresh()));

        $this->expectException(ValidationException::class);
        Fuehrungszeugnisanforderung::anlegen(collect([$ohne]), $this->benutzer);
    }

    public function test_oberflaeche(): void
    {
        [$leiter, $kassierer] = $this->besetzung();

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->getRouteKey()])
            ->mountAction('mailFreizeitleitung')
            ->assertSchemaStateSet(['empfaenger' => [$leiter->id], 'betreff' => Freizeitmail::betreff($this->freizeit)], 'mountedActionSchema0')
            ->callMountedAction()
            ->assertHasNoErrors()
            ->assertNoRedirect()
            ->assertNotified('Mail gesendet');
        $versand = Mailversand::query()->where('anlass', Mailversand::FREIZEIT)->sole();
        $this->assertSame(['max@example.org'], $versand->empfaenger()->pluck('adresse')->all());
        $this->assertSame([MailversandEmpfaenger::GESENDET], $versand->empfaenger()->pluck('stand')->all(), 'Wenige Empfänger: sofort gesendet');

        // Im Versandprotokoll führt ein Knopf zurück zur Freizeit
        Livewire::test(MailversandAnsehen::class, ['record' => $versand->getRouteKey()])
            ->assertActionVisible('zurueck')
            ->assertActionHasUrl('zurueck', FreizeitResource::getUrl('edit', ['record' => $this->freizeit]));

        // Mehr als zehn Empfänger: weiter zur Fortschrittsanzeige
        $viele = Serienmail::versandAnlegen(collect(range(1, Sofortversand::GRENZE + 1))->map(fn (int $i) => new Empfaenger('person', $i, 'Person '.$i, null, email: 'p'.$i.'@example.org')),
            'Test', 'Text', [], $this->benutzer, 'Test', Mailversand::FREIZEIT, $this->freizeit->id);
        $this->assertNotNull(Sofortversand::abschliessen($viele));
        $this->assertSame(Sofortversand::GRENZE + 1, $viele->offen());

        // Fehlende Führungszeugnisse: Max und Ohne; Max per Mail anfordern
        Livewire::test(FehlendeFuehrungszeugnisse::class)
            ->callTableAction('fuehrungszeugnisPdf', $leiter)
            ->assertFileDownloaded('fuehrungszeugnis-max-muster.pdf');
        Livewire::test(FehlendeFuehrungszeugnisse::class)
            ->assertCanSeeTableRecords([$leiter])
            ->assertCanNotSeeTableRecords([$kassierer])
            ->callTableAction('fuehrungszeugnisAnfordern', $leiter)
            ->assertRedirect();
        $anforderung = Mailversand::query()->where('anlass', Mailversand::FUEHRUNGSZEUGNIS)->sole();
        $this->assertSame('Führungszeugnis: Max Muster', $anforderung->empfaengerkreis);
        Livewire::test(FuehrungszeugnisseVerwalten::class)->assertOk();

        $this->get(MailversandResource::getUrl('ansehen', ['record' => $anforderung]))->assertOk()->assertSee('Führungszeugnis anfordern');
    }

    public function test_profil_mit_funktion_und_unterschrift(): void
    {
        Livewire::test(Profil::class)
            ->fillForm(['funktion' => 'Geschäftsführer', 'unterschrift_bild' => [UploadedFile::fake()->image('unterschrift.png', 200, 60)]])
            ->call('save')
            ->assertHasNoFormErrors();
        $benutzer = $this->benutzer->fresh();
        $this->assertSame('Geschäftsführer', $benutzer->funktion);
        $this->assertStringStartsWith('data:image/png;base64,', (string) $benutzer->unterschrift);
        $this->assertNotNull(Fuehrungszeugnisanforderung::unterschrift($benutzer));

        Livewire::test(Profil::class)->fillForm(['unterschrift_entfernen' => true])->call('save')->assertHasNoFormErrors();
        $this->assertNull($this->benutzer->fresh()->unterschrift);
    }

    public function test_gruppenlisten_an_die_gruppenleiter(): void
    {
        $max = $this->person('Max', 'max@example.org', 10);
        $erika = $this->person('Erika', null, 20);
        $fuechse = $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Füchse', 'person_id' => $max->id]);
        $baeren = $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Bären', 'person_id' => $max->id]);
        $leer = $this->freizeit->ressourcen()->create(['kategorie' => Ressource::KATEGORIE_GRUPPE, 'titel' => 'Leer', 'person_id' => $erika->id]);
        $this->anmeldung($max, true)->ressourcen()->attach($fuechse->id);
        $this->anmeldung($this->person('Tim', null), false)->ressourcen()->attach($fuechse->id);
        $this->anmeldung($this->person('Tina', null), false)->ressourcen()->attach($baeren->id);

        $liste = new TeilnehmerlisteGruppenanmeldung($this->freizeit, (string) $baeren->id);
        $this->assertSame(['Tina'], array_column($liste->datensaetze(), 'Vorname'));
        $this->assertSame('Teilnehmerliste der Gruppe „Bären“', $liste->ueberschrift());
        $this->assertStringEndsWith('(keine E-Mail-Adresse)', Freizeitmail::gruppenMitLeiter($this->freizeit)[$leer->id]);

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->id])
            ->mountAction('mailGruppenleiter')
            ->assertActionDataSet(['gruppen' => [$baeren->id, $fuechse->id]])
            ->setActionData(['gruppen' => [$fuechse->id, $baeren->id]])
            ->callMountedAction()->assertHasNoActionErrors();

        $versand = Mailversand::query()->latest('id')->firstOrFail();
        $this->assertSame(Mailversand::FREIZEIT, $versand->anlass);
        $this->assertSame(['max@example.org'], $versand->empfaenger()->pluck('adresse')->all());
        $this->assertSame(2, $versand->anhaenge()->whereNotNull('mailversand_empfaenger_id')->count());
        Mail::assertSent(SerienmailNachricht::class, 1);
    }

    public function test_sammelversand_an_die_freizeitleitungen(): void
    {
        $this->anmeldung($this->person('Max', 'max@example.org', 10), true, [Anmeldung::AUFGABE_FREIZEITLEITER]);
        $this->anmeldung($this->person('Tim', null), false);
        $winter = Freizeit::query()->create(['titel' => 'Winterfreizeit', 'beginn' => '2027-01-02 10:00:00', 'ende' => '2027-01-06 16:00:00']);
        $ohne = Freizeit::query()->create(['titel' => 'Ohne Leitung', 'beginn' => '2027-03-02 10:00:00', 'ende' => '2027-03-06 16:00:00']);
        $erika = $this->person('Erika', 'erika@example.org', 20);
        Anmeldung::query()->create(['freizeit_id' => $winter->id, 'person_id' => $erika->id, 'status' => Anmeldung::STATUS_MITARBEITER,
            'aufgaben' => [Anmeldung::AUFGABE_FREIZEITLEITER]]);
        Anmeldung::query()->create(['freizeit_id' => $winter->id, 'person_id' => $this->person('Lena', null)->id, 'status' => 100]);

        Livewire::test(FreizeitenListe::class)
            ->callTableBulkAction('mailFreizeitleitungen', [$this->freizeit, $winter, $ohne], ['listen' => [Freizeitmail::infopaket($this->benutzer)[0]],
                'betreff' => 'Aktuelle Listen für {Freizeit}', 'text' => Freizeitmail::sammeltext()])
            ->assertHasNoTableBulkActionErrors()
            ->assertNotified('Ohne Freizeitleiter oder nur leere Listen: Ohne Leitung');

        $versand = Mailversand::query()->latest('id')->firstOrFail();
        $zeilen = $versand->empfaenger()->orderBy('adresse')->get();
        $this->assertSame(['erika@example.org', 'max@example.org'], $zeilen->pluck('adresse')->all());
        $this->assertStringContainsString('Winterfreizeit', $zeilen[0]->platzhalter['Freizeit']);
        $this->assertSame(1, $versand->anhaenge()->where('mailversand_empfaenger_id', $zeilen[0]->id)->count());
        Mail::assertSent(SerienmailNachricht::class, fn (SerienmailNachricht $m): bool => $m->hasTo('max@example.org')
            && str_contains($m->envelope()->subject, 'Sommerfreizeit in Musterstadt'));
    }
}

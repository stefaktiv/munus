<?php

namespace Tests\Feature;

use App\Briefe\Schreiben;
use App\Datenschutz\Aussonderung;
use App\Datenschutz\Datenauskunft;
use App\Datenschutz\Dubletten as Suche;
use App\Datenschutz\Loeschung;
use App\Datenschutz\Personenbrief;
use App\Datenschutz\Zusammenfuehren;
use App\Filament\Pages\Datenschutz;
use App\Filament\Pages\Dubletten;
use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Resources\Personen\Seiten\PersonAnlegen;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Emailadresse;
use App\Models\Freizeit;
use App\Models\Fuehrungszeugnis;
use App\Models\Gemeinde;
use App\Models\Mailversand;
use App\Models\Person;
use App\Models\PersonBeziehung;
use App\Models\PersonGemeinde;
use App\Models\Protokolleintrag;
use App\Models\Qualifikation;
use App\Models\Rolle;
use App\Models\Rufnummer;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;
use ZipArchive;

class DatenschutzTest extends TestCase
{
    use RefreshDatabase;

    private Benutzer $benutzer;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-12 10:00:00');
        $this->seed(MusterStammdatenSeeder::class);
        $this->benutzer = Benutzer::factory()->create(['vorname' => 'Admin', 'nachname' => 'Munus']);
        $this->benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($this->benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function person(string $vorname, string $nachname = 'Muster', array $mehr = []): Person
    {
        return Person::query()->create(['nachname' => $nachname, 'vorname' => $vorname, 'geburtsdatum' => '2005-04-17', 'geschlecht' => 10, ...$mehr]);
    }

    private function alt(Person $person, string $wann = '2014-03-01'): Person
    {
        DB::table('personen')->where('id', $person->id)->update(['geaendert_am' => $wann, 'angelegt_am' => $wann]);

        return $person->fresh();
    }

    private function freizeit(string $beginn, string $ende): Freizeit
    {
        return Freizeit::query()->create(['titel' => 'Zeltlager', 'titel_geschlecht' => 'das', 'ort' => 'Musterstadt', 'beginn' => $beginn, 'ende' => $ende]);
    }

    private function buchung(Person $person, string $datum): Buchung
    {
        // Nur für die Fristen: ohne Buchungskonto und Freizeit, deshalb direkt in die Tabelle
        $id = DB::table('buchungen')->insertGetId(['datum' => $datum, 'betrag' => 50, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG,
            'person_id' => $person->id, 'angelegt_am' => now(), 'geaendert_am' => now()]);

        return Buchung::query()->findOrFail($id);
    }

    public function test_aussonderung_findet_nur_personen_ohne_aktivitaet(): void
    {
        $still = $this->alt($this->person('Still'));
        $gemeinde = $this->alt($this->person('Gemeinde'));
        PersonGemeinde::query()->create(['person_id' => $gemeinde->id, 'gemeinde_id' => Gemeinde::query()->firstOrFail()->id]);
        $this->alt($gemeinde);
        $inaktiv = $this->alt($this->person('Inaktiv'));
        PersonGemeinde::query()->create(['person_id' => $inaktiv->id, 'gemeinde_id' => Gemeinde::query()->firstOrFail()->id, 'inaktuell' => true]);
        $this->alt($inaktiv);
        $teilnehmer = $this->alt($this->person('Teilnehmer'));
        Anmeldung::query()->create(['person_id' => $teilnehmer->id, 'freizeit_id' => $this->freizeit('2020-07-01', '2020-07-10')->id]);
        $this->alt($teilnehmer);
        $altTeilnehmer = $this->alt($this->person('Frueher'));
        Anmeldung::query()->create(['person_id' => $altTeilnehmer->id, 'freizeit_id' => $this->freizeit('2012-07-01', '2012-07-10')->id]);
        DB::table('anmeldungen')->where('person_id', $altTeilnehmer->id)->update(['angelegt_am' => '2012-01-01']);
        $this->alt($altTeilnehmer);
        $neu = $this->person('Neu');

        $this->assertSame('31.12.2016', Aussonderung::stichtag()->format('d.m.Y'));
        $gefunden = Aussonderung::abfrage()->pluck('vorname')->sort()->values()->all();
        $this->assertSame(['Frueher', 'Inaktiv', 'Still'], $gefunden);

        Livewire::test(Datenschutz::class)->assertCanSeeTableRecords([$still])->assertCanNotSeeTableRecords([$neu, $gemeinde, $teilnehmer]);
    }

    public function test_anonymisieren_loescht_alles_persoenliche(): void
    {
        $lena = $this->person('Lena', 'Muster', ['krankheiten' => 'Heuschnupfen', 'hinweistext' => 'Ruft abends an', 'religion' => '10',
            'geburtsort' => 'Musterstadt']);
        $mutter = $this->person('Erika', 'Muster', ['geburtsdatum' => '1975-01-01']);
        $adresse = Adresse::query()->create(['strasse' => 'Musterstraße', 'hausnummer_von' => 1, 'plz' => '77777', 'ort' => 'Musterstadt']);
        $lena->adressen()->attach($adresse);
        $mutter->adressen()->attach($adresse);
        $lena->emailadressen()->attach($mail = Emailadresse::query()->create(['adresse' => 'lena@example.org']));
        $lena->rufnummern()->attach($telefon = Rufnummer::query()->create(['vorwahl' => '0777', 'rufnummer' => '12345']));
        $mitarbeit = PersonGemeinde::query()->create(['person_id' => $lena->id, 'gemeinde_id' => Gemeinde::query()->firstOrFail()->id,
            'mitglied' => true, 'mitglied_seit' => '2020-01-01', 'hinweistext' => 'Leitet den Hauskreis', 'quelle' => 'Gemeindebrief']);
        PersonBeziehung::query()->create(['person_id' => $lena->id, 'bezugsperson_id' => $mutter->id, 'beziehung' => 201]);
        Fuehrungszeugnis::query()->create(['person_id' => $lena->id, 'ausgestellt_am' => '2026-01-10']);
        $anmeldung = Anmeldung::query()->create(['person_id' => $lena->id, 'freizeit_id' => $this->freizeit('2025-07-01', '2025-07-10')->id,
            'hinweistext' => 'Vegetarisch']);
        $versand = Mailversand::query()->create(['benutzer_id' => $this->benutzer->id, 'anlass' => Mailversand::SERIENMAIL, 'betreff' => 'Test',
            'empfaengerkreis' => 'Test', 'absender_name' => 'Munus', 'absender_adresse' => 'info@example.org']);
        $versand->empfaenger()->create(['empfaenger_typ' => 'person', 'empfaenger_id' => $lena->id, 'name' => 'Lena Muster', 'adresse' => 'lena@example.org']);
        $lena->update(['vorname' => 'Lena Marie']);
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'personen')->where('datensatz_id', $lena->id)->exists());

        Loeschung::anonymisieren($lena);

        $lena = Person::query()->findOrFail($lena->id);
        $this->assertSame(Loeschung::NAME, $lena->nachname);
        $this->assertNull($lena->vorname);
        $this->assertSame('2005-04-01', $lena->geburtsdatum->toDateString());
        $this->assertTrue($lena->anonymisiert);
        $this->assertNotNull($lena->anonymisiert_am);
        $this->assertNull($lena->krankheiten);
        $this->assertNull($lena->hinweistext);
        $this->assertNull($lena->geburtsort);
        $this->assertSame('10', $lena->religion, 'Die Religion bleibt gespeichert.');
        $this->assertSame(0, $lena->adressen()->count());
        $this->assertTrue($mutter->adressen()->whereKey($adresse->id)->exists(), 'Gemeinsame Adresse bleibt bei der Mutter.');
        $this->assertFalse(Emailadresse::query()->whereKey($mail->id)->exists());
        $this->assertFalse(Rufnummer::query()->whereKey($telefon->id)->exists());
        // Gemeindemitarbeit bleibt für die Statistik, ohne Hinweistext und nicht mehr aktuell
        $mitarbeit = $mitarbeit->fresh();
        $this->assertNotNull($mitarbeit);
        $this->assertTrue($mitarbeit->mitglied);
        $this->assertSame('2020-01-01', $mitarbeit->mitglied_seit->toDateString());
        $this->assertNull($mitarbeit->hinweistext);
        $this->assertNull($mitarbeit->quelle);
        $this->assertTrue($mitarbeit->inaktuell);
        $this->assertSame(0, PersonBeziehung::query()->where('bezugsperson_id', $lena->id)->orWhere('person_id', $lena->id)->count());
        $this->assertSame(0, Fuehrungszeugnis::query()->where('person_id', $lena->id)->count());
        $this->assertNull($anmeldung->fresh()->hinweistext);
        $this->assertDatabaseHas('mailversand_empfaenger', ['empfaenger_id' => $lena->id, 'name' => Loeschung::NAME, 'adresse' => '']);

        $eintraege = Protokolleintrag::query()->where('tabelle', 'personen')->where('datensatz_id', $lena->id)->get();
        $this->assertCount(1, $eintraege);
        $this->assertSame('Person anonymisiert', $eintraege->first()->hinweis);
        $this->assertFalse(Protokolleintrag::query()->where('tabelle', 'emailadressen')->where('datensatz_id', $mail->id)->exists());
        foreach (['Lena', 'Vegetarisch', 'lena@example.org'] as $text) {
            $this->assertSame([], $this->protokollMit($text), "„{$text}“ steht noch im Protokoll.");
        }
    }

    /**
     * Protokolleinträge, die den Text enthalten, als „Tabelle Nummer Aktion: Hinweis“, damit ein
     * Fehlschlag zeigt, welcher Eintrag stehen geblieben ist.
     *
     * @return list<string>
     */
    private function protokollMit(string $text): array
    {
        return Protokolleintrag::query()->orderBy('id')->get()
            ->filter(fn (Protokolleintrag $e): bool => str_contains(json_encode($e->aenderungen).' '.$e->hinweis, $text))
            ->map(fn (Protokolleintrag $e): string => "{$e->tabelle} {$e->datensatz_id} {$e->aktion}: {$e->hinweis}")
            ->values()->all();
    }

    public function test_anonymisieren_entfernt_mailadresse_aus_allen_protokolleintraegen(): void
    {
        $lena = $this->person('Lena', 'Muster');
        $mutter = $this->person('Erika', 'Muster');
        $lena->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'lena_m@example.org']));
        $familie = Emailadresse::query()->create(['adresse' => 'familie@example.org']);
        $lena->emailadressen()->attach($familie);
        $mutter->emailadressen()->attach($familie);
        // Einträge, die nicht an der E-Mail-Adresse oder ihrer Zuordnung hängen
        foreach (['Versand an lena_m@example.org', 'Versand an familie@example.org'] as $hinweis) {
            Protokolleintrag::query()->create(['zeitpunkt' => now(), 'aktion' => Protokolleintrag::GEAENDERT,
                'tabelle' => 'mailversand', 'datensatz_id' => 999, 'aenderungen' => null, 'hinweis' => $hinweis]);
        }
        Protokolleintrag::query()->create(['zeitpunkt' => now(), 'aktion' => Protokolleintrag::GEAENDERT,
            'tabelle' => 'sonstiges', 'datensatz_id' => 998, 'aenderungen' => ['adresse' => ['neu' => 'lena_m@example.org']], 'hinweis' => null]);
        // ähnliche Adresse: der Unterstrich ist im Suchmuster kein Platzhalter
        Protokolleintrag::query()->create(['zeitpunkt' => now(), 'aktion' => Protokolleintrag::GEAENDERT,
            'tabelle' => 'sonstiges', 'datensatz_id' => 997, 'aenderungen' => null, 'hinweis' => 'Versand an lenaxm@example.org']);

        Loeschung::anonymisieren($lena);

        $this->assertSame([], $this->protokollMit('lena_m@example.org'));
        $this->assertNotSame([], $this->protokollMit('familie@example.org'), 'Die gemeinsame Adresse gehört weiter der Mutter.');
        $this->assertTrue($mutter->emailadressen()->whereKey($familie->id)->exists());
        $this->assertNotSame([], $this->protokollMit('lenaxm@example.org'));
    }

    public function test_aufbewahrungsfrist_erlaubt_nur_reduzieren(): void
    {
        $paul = $this->person('Paul');
        $paul->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'paul@example.org']));
        $paul->adressen()->attach(Adresse::query()->create(['strasse' => 'Musterweg', 'hausnummer_von' => 3, 'plz' => '77777', 'ort' => 'Musterstadt']));
        Qualifikation::query()->create(['person_id' => $paul->id, 'art' => 10]);
        $this->buchung($paul, '2024-05-01');

        $this->assertSame('31.12.2034', Loeschung::aufbewahrungBis($paul)->format('d.m.Y'));
        $this->assertTrue(Loeschung::inAufbewahrung($paul));
        try {
            Loeschung::anonymisieren($paul);
            $this->fail('Anonymisieren in der Aufbewahrungsfrist darf nicht gehen.');
        } catch (ValidationException $v) {
            $this->assertStringContainsString('31.12.2034', collect($v->errors())->flatten()->first());
        }

        Loeschung::reduzieren($paul);
        $paul = $paul->fresh();
        $this->assertSame('Paul', $paul->vorname);
        $this->assertNotNull($paul->daten_reduziert_am);
        $this->assertSame(1, $paul->adressen()->count());
        $this->assertSame(0, $paul->emailadressen()->count());
        $this->assertSame(0, $paul->qualifikationen()->count());
        $this->assertSame(1, $paul->buchungen()->count());

        Carbon::setTestNow('2035-01-02 10:00:00');
        $this->assertFalse(Loeschung::inAufbewahrung($paul));
        Loeschung::anonymisieren($paul);
        $this->assertTrue($paul->fresh()->anonymisiert);
        $this->assertSame(1, Buchung::query()->where('person_id', $paul->id)->count());
    }

    public function test_papierkorb_nach_dreissig_tagen(): void
    {
        $ohne = $this->person('Ohne');
        $alt = $this->person('Alt');
        $this->buchung($alt, '2010-03-01');
        $frist = $this->person('Frist');
        $this->buchung($frist, '2025-03-01');
        $frist->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'frist@example.org']));
        $frisch = $this->person('Frisch');
        $leer = $this->person('Leer');
        Anmeldung::query()->create(['person_id' => $ohne->id, 'freizeit_id' => $this->freizeit('2026-07-01', '2026-07-10')->id]);

        // Mit Buchungen in der EÜR lässt sich eine Person in der Oberfläche nicht löschen; hier direkt
        foreach ([$ohne, $alt, $frist, $leer] as $p) {
            DB::table('personen')->where('id', $p->id)->update(['geloescht_am' => '2026-11-01 08:00:00']);
        }
        $frisch->delete();

        $this->assertSame(['geloescht' => 1, 'anonymisiert' => 2, 'reduziert' => 1], Loeschung::papierkorbAufraeumen());
        $this->assertFalse(Person::query()->withTrashed()->whereKey($leer->id)->exists());
        // mit Anmeldung, aber ohne Buchungen: anonymisiert, die Anmeldung bleibt für die Statistik
        $this->assertTrue(Person::query()->withTrashed()->findOrFail($ohne->id)->anonymisiert);
        $this->assertSame(1, Anmeldung::query()->where('person_id', $ohne->id)->count());
        $this->assertTrue(Person::query()->withTrashed()->findOrFail($alt->id)->anonymisiert);
        $frist = Person::query()->withTrashed()->findOrFail($frist->id);
        $this->assertSame('Frist', $frist->vorname);
        $this->assertNotNull($frist->daten_reduziert_am);
        $this->assertSame(0, $frist->emailadressen()->count());
        $this->assertSame('Frisch', Person::query()->withTrashed()->findOrFail($frisch->id)->vorname);
        $this->assertSame(['geloescht' => 0, 'anonymisiert' => 0, 'reduziert' => 0], Loeschung::papierkorbAufraeumen());

        Livewire::test(Datenschutz::class)->call('reiterWechseln', 'papierkorb')->assertCanSeeTableRecords([$frist, $frisch->fresh()])
            ->assertSee('Anonymisieren nach dem 31.12.2035')->assertSee('Endgültig löschen am');
    }

    public function test_krankheiten_90_tage_nach_der_letzten_freizeit(): void
    {
        $vorbei = $this->person('Vorbei', 'Muster', ['krankheiten' => 'Asthma']);
        Anmeldung::query()->create(['person_id' => $vorbei->id, 'freizeit_id' => $this->freizeit('2026-08-01', '2026-08-10')->id, 'hinweistext' => 'Allergie']);
        $kuerzlich = $this->person('Kuerzlich', 'Muster', ['krankheiten' => 'Asthma']);
        Anmeldung::query()->create(['person_id' => $kuerzlich->id, 'freizeit_id' => $this->freizeit('2026-10-20', '2026-10-25')->id]);
        $kommend = $this->person('Kommend', 'Muster', ['krankheiten' => 'Asthma']);
        Anmeldung::query()->create(['person_id' => $kommend->id, 'freizeit_id' => $this->freizeit('2026-08-01', '2026-08-10')->id]);
        Anmeldung::query()->create(['person_id' => $kommend->id, 'freizeit_id' => $this->freizeit('2027-07-01', '2027-07-10')->id]);
        $ohne = $this->person('Ohne', 'Muster', ['krankheiten' => 'Asthma']);

        $this->assertSame([$vorbei->id], Loeschung::krankheitenFaellig());
        $this->assertSame(1, Loeschung::krankheitenLoeschen());
        $this->assertNull($vorbei->fresh()->krankheiten);
        foreach ([$kuerzlich, $kommend, $ohne] as $p) {
            $this->assertSame('Asthma', $p->fresh()->krankheiten);
        }
        $this->assertSame('Allergie', Anmeldung::query()->where('person_id', $vorbei->id)->value('hinweistext'), 'Hinweistexte nur von Hand löschen.');

        $anmeldung = Anmeldung::query()->where('person_id', $vorbei->id)->firstOrFail();
        Livewire::test(Datenschutz::class)->call('reiterWechseln', 'hinweise')->assertCanSeeTableRecords([$anmeldung])
            ->callAction(TestAction::make('hinweisLoeschen')->table($anmeldung));
        $this->assertNull($anmeldung->fresh()->hinweistext);
    }

    public function test_datenauskunft_als_pdf_und_zip(): void
    {
        $lena = $this->person('Lena', 'Muster', ['krankheiten' => 'Heuschnupfen']);
        $lena->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'lena@example.org']));
        Fuehrungszeugnis::query()->create(['person_id' => $lena->id, 'ausgestellt_am' => '2026-01-10', 'verurteilung' => false]);
        Anmeldung::query()->create(['person_id' => $lena->id, 'freizeit_id' => $this->freizeit('2026-07-01', '2026-07-10')->id]);

        $abschnitte = Datenauskunft::abschnitte($lena);
        $this->assertContains(['Krankheiten', 'Heuschnupfen'], $abschnitte['Angaben zur Person']);
        $this->assertSame(['10.01.2026', '', 'nein'], $abschnitte['Erweiterte Führungszeugnisse'][1]);
        $this->assertSame('Zeltlager', $abschnitte['Anmeldungen zu Freizeiten'][1][0]);

        $pdf = Personenbrief::pdf(collect([$lena]), Schreiben::AUSKUNFT, $this->benutzer);
        $this->assertStringStartsWith('%PDF', $pdf);

        $datei = tempnam(sys_get_temp_dir(), 'test');
        file_put_contents($datei, Datenauskunft::zip($lena));
        $zip = new ZipArchive;
        $this->assertTrue($zip->open($datei));
        $personen = (string) $zip->getFromName('personen.csv');
        $this->assertStringContainsString('Heuschnupfen', $personen, 'Verschlüsselte Felder entschlüsselt');
        $this->assertStringContainsString('angelegt_am', $personen);
        $this->assertStringContainsString('lena@example.org', (string) $zip->getFromName('emailadressen.csv'));
        $this->assertNotFalse($zip->getFromName('protokoll.csv'));
        $this->assertNotFalse($zip->getFromName('LIESMICH.txt'));
        $zip->close();
        @unlink($datei);

        $hinweise = Protokolleintrag::query()->where('aktion', Protokolleintrag::AUSGEGEBEN)->where('datensatz_id', $lena->id)->pluck('hinweis')->all();
        $this->assertSame(['Datenauskunft als PDF', 'Datenauskunft als CSV-Dateien'], $hinweise);
    }

    public function test_datenauskunft_und_zusammenfuehren_kennen_alle_tabellen_mit_personenbezug(): void
    {
        $mitBezug = [];
        foreach (Schema::getTableListing(schemaQualified: false) as $tabelle) {
            foreach (Schema::getForeignKeys($tabelle) as $fk) {
                if ($fk['foreign_table'] === 'personen') {
                    $mitBezug[] = $tabelle;
                }
            }
            if (in_array('inhaber_typ', Schema::getColumnListing($tabelle), true) || in_array('empfaenger_typ', Schema::getColumnListing($tabelle), true)) {
                $mitBezug[] = $tabelle;
            }
        }
        $mitBezug = array_values(array_unique($mitBezug));
        $this->assertNotEmpty($mitBezug);
        $zusammenfuehren = [...array_keys(Zusammenfuehren::VERWEISE), ...Zusammenfuehren::SONDERFAELLE];
        foreach ($mitBezug as $tabelle) {
            $this->assertContains($tabelle, $zusammenfuehren, "Zusammenführen kennt $tabelle nicht.");
            $this->assertContains($tabelle, Datenauskunft::tabellen(), "Datenauskunft kennt $tabelle nicht.");
        }
    }

    public function test_personen_zusammenfuehren(): void
    {
        $max = $this->person('Max', 'Mustermann', ['geburtsort' => null]);
        $doppel = $this->person('Max', 'Mustermann', ['geburtsort' => 'Musterstadt', 'krankheiten' => 'Asthma']);
        $mutter = $this->person('Erika', 'Mustermann', ['geburtsdatum' => '1975-01-01']);
        $mail = Emailadresse::query()->create(['adresse' => 'max@example.org']);
        $max->emailadressen()->attach($mail);
        $doppel->emailadressen()->attach($mail);
        $doppel->rufnummern()->attach(Rufnummer::query()->create(['vorwahl' => '0777', 'rufnummer' => '999']));
        PersonBeziehung::query()->create(['person_id' => $doppel->id, 'bezugsperson_id' => $mutter->id, 'beziehung' => 201]);
        $zeltlager = $this->freizeit('2027-07-01', '2027-07-10');
        $anmeldung = Anmeldung::query()->create(['person_id' => $doppel->id, 'freizeit_id' => $zeltlager->id]);
        $buchung = $this->buchung($doppel, '2026-11-01');
        Fuehrungszeugnis::query()->create(['person_id' => $doppel->id, 'ausgestellt_am' => '2026-01-10']);

        $this->assertSame([['a' => $max->id, 'b' => $doppel->id]], Suche::personenpaare());
        $this->assertSame(['Kontaktdaten' => 2, 'Beziehungen' => 1, 'Anmeldungen' => 1, 'Buchungen' => 1, 'Führungszeugnisse' => 1],
            Zusammenfuehren::vorschau($doppel));

        Livewire::test(Dubletten::class)
            ->callAction(TestAction::make('zusammenfuehren')->table($max->id.'-'.$doppel->id), ['bleibt' => (string) $max->id])
            ->assertNotified('Zusammengeführt: Mustermann, Max');

        $max = $max->fresh();
        $this->assertFalse(Person::query()->withTrashed()->whereKey($doppel->id)->exists());
        $this->assertSame('Musterstadt', $max->geburtsort);
        $this->assertSame('Asthma', $max->krankheiten);
        $this->assertSame(1, $max->emailadressen()->count());
        $this->assertSame(1, $max->rufnummern()->count());
        $this->assertSame($max->id, $anmeldung->fresh()->person_id);
        $this->assertSame($max->id, $buchung->fresh()->person_id);
        $this->assertSame(1, $max->fuehrungszeugnisse()->count());
        $this->assertTrue(PersonBeziehung::query()->where('person_id', $max->id)->where('bezugsperson_id', $mutter->id)->exists());
        $this->assertTrue(PersonBeziehung::query()->where('person_id', $mutter->id)->where('bezugsperson_id', $max->id)->exists());
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'personen')->where('datensatz_id', $doppel->id)
            ->where('hinweis', 'Zusammengeführt mit Nr. '.$max->id)->exists());
        $this->assertSame([], Suche::personenpaare());
    }

    public function test_zusammenfuehren_bei_gleicher_freizeit_abgelehnt(): void
    {
        $max = $this->person('Max');
        $doppel = $this->person('Max');
        $freizeit = $this->freizeit('2027-07-01', '2027-07-10');
        Anmeldung::query()->create(['person_id' => $max->id, 'freizeit_id' => $freizeit->id]);
        Anmeldung::query()->create(['person_id' => $doppel->id, 'freizeit_id' => $freizeit->id]);

        $this->assertCount(1, Zusammenfuehren::hindernisse($max, $doppel));
        $this->expectException(ValidationException::class);
        Zusammenfuehren::ausfuehren($max, $doppel);
    }

    public function test_kein_doppel_und_zwillinge(): void
    {
        $anna = $this->person('Anna');
        $berta = $this->person('Berta');
        $this->person('Carla', 'Anders', ['geburtsdatum' => '2005-04-17']);
        $this->assertCount(1, Suche::personenpaare());

        Livewire::test(Dubletten::class)->callAction(TestAction::make('keinDoppel')->table($anna->id.'-'.$berta->id));
        $this->assertSame([], Suche::personenpaare());

        DB::table('dubletten_geprueft')->delete();
        $anna->update(['zwilling' => true]);
        $berta->update(['zwilling' => true]);
        $this->assertSame([], Suche::personenpaare());
    }

    public function test_kontaktdaten_zusammenfuehren_und_verwaiste_loeschen(): void
    {
        $anna = $this->person('Anna');
        $berta = $this->person('Berta', 'Anders');
        $erste = Emailadresse::query()->create(['adresse' => 'familie@example.org']);
        $zweite = Emailadresse::query()->create(['adresse' => 'Familie@example.org ']);
        $anna->emailadressen()->attach($erste);
        $anna->emailadressen()->attach($zweite);
        $berta->emailadressen()->attach($zweite);
        $verwaist = Rufnummer::query()->create(['vorwahl' => '0777', 'rufnummer' => '1']);

        $this->assertSame([[$erste->id, $zweite->id]], Suche::kontaktgruppen('emailadresse'));
        $this->assertSame([$verwaist->id], Suche::verwaist('rufnummer'));

        $seite = Livewire::test(Dubletten::class)->call('reiterWechseln', 'kontaktdaten');
        $seite->callAction(TestAction::make('kontakteZusammenfuehren')->table('emailadresse:'.$erste->id.','.$zweite->id));
        $seite->callAction(TestAction::make('verwaisteLoeschen')->table('verwaist:rufnummer'));

        $this->assertFalse(Emailadresse::query()->whereKey($zweite->id)->exists());
        $this->assertSame([$erste->id], $anna->emailadressen()->pluck('emailadressen.id')->all());
        $this->assertSame([$erste->id], $berta->emailadressen()->pluck('emailadressen.id')->all());
        $this->assertFalse(Rufnummer::query()->whereKey($verwaist->id)->exists());
    }

    public function test_hinweis_beim_anlegen_einer_vorhandenen_person(): void
    {
        $this->person('Max', 'Mustermann');
        $formular = ['nachname' => 'Mustermann', 'vorname' => 'Max', 'geburtsdatum' => '2005-04-17', 'geschlecht' => 10];

        $seite = Livewire::test(PersonAnlegen::class)->fillForm($formular)->call('create')->assertHasNoFormErrors()
            ->assertNotified('Diese Person gibt es vielleicht schon');
        $this->assertSame(1, Person::query()->count());

        $seite->call('create')->assertHasNoFormErrors();
        $this->assertSame(2, Person::query()->count());
    }

    public function test_ohne_daten_fuer_die_statistik_endgueltig_loeschen_statt_anonymisieren(): void
    {
        $leer = $this->alt($this->person('Leer'));
        $teilnehmer = $this->person('Teilnehmer');
        $anmeldung = Anmeldung::query()->create(['person_id' => $teilnehmer->id, 'freizeit_id' => $this->freizeit('2012-07-01', '2012-07-10')->id]);
        DB::table('anmeldungen')->where('id', $anmeldung->id)->update(['angelegt_am' => '2012-03-01']);
        $this->alt($teilnehmer);
        $mitarbeiter = $this->alt($this->person('Mitarbeiter'));
        PersonGemeinde::query()->create(['person_id' => $mitarbeiter->id, 'gemeinde_id' => Gemeinde::query()->firstOrFail()->id, 'inaktuell' => true]);
        $this->alt($mitarbeiter);

        $this->assertFalse(Loeschung::fuerStatistik($leer));
        $this->assertTrue(Loeschung::fuerStatistik($teilnehmer));
        $this->assertTrue(Loeschung::fuerStatistik($mitarbeiter));

        $seite = Livewire::test(Datenschutz::class)->assertCanSeeTableRecords([$leer, $teilnehmer, $mitarbeiter])
            ->assertActionHasLabel(TestAction::make('anonymisieren')->table($leer), 'Endgültig löschen')
            ->assertActionHasLabel(TestAction::make('anonymisieren')->table($teilnehmer), 'Anonymisieren');
        $seite->callAction(TestAction::make('anonymisieren')->table($leer))->assertNotified('Endgültig gelöscht');
        $this->assertFalse(Person::query()->withTrashed()->whereKey($leer->id)->exists());

        $andere = $this->alt($this->person('Andere'));
        $seite->callTableBulkAction('anonymisierenSammel', [$teilnehmer, $mitarbeiter, $andere])
            ->assertNotified('2 Personen anonymisiert, eine Person endgültig gelöscht');
        $this->assertTrue($teilnehmer->fresh()->anonymisiert);
        $this->assertSame(1, Anmeldung::query()->where('person_id', $teilnehmer->id)->count());
        $this->assertTrue($mitarbeiter->fresh()->anonymisiert);
        $this->assertSame(1, $mitarbeiter->personGemeinde()->count());
        $this->assertFalse(Person::query()->withTrashed()->whereKey($andere->id)->exists());

        // bei der Person: danach zurück zur Personenliste
        $einzeln = $this->person('Einzeln');
        Livewire::test(PersonBearbeiten::class, ['record' => $einzeln->getRouteKey()])
            ->callAction('anonymisieren')->assertRedirect(PersonResource::getUrl('index'));
        $this->assertFalse(Person::query()->withTrashed()->whereKey($einzeln->id)->exists());
    }

    public function test_infoschreiben_als_pdf_und_mail(): void
    {
        $still = $this->alt($this->person('Still'));
        $still->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'still@example.org']));
        $this->alt($still);

        Livewire::test(Datenschutz::class)->callAction(TestAction::make('infoPdf')->table($still))->assertFileDownloaded();
        $versand = Personenbrief::mailAnlegen(collect([$still]), Schreiben::AUSSONDERUNG, $this->benutzer);
        $this->assertSame(Mailversand::DATENSCHUTZ, $versand->anlass);
        $brief = Personenbrief::erstellen($still, Schreiben::AUSSONDERUNG, $this->benutzer);
        $this->assertStringContainsString('12.02.2027', implode(' ', $brief['absaetze']));
        $this->assertStringNotContainsString('{', implode(' ', $brief['absaetze']).$brief['betreff']);
        $this->assertSame(['als PDF', 'per Mail'], Protokolleintrag::query()->where('aktion', Protokolleintrag::AUSGEGEBEN)
            ->where('datensatz_id', $still->id)->pluck('hinweis')->map(fn (string $h): string => trim(str_replace('Infoschreiben vor der Aussonderung', '', $h)))->all());
        $this->assertSame([$still->id => '12.12.2026'], Personenbrief::zuletzt([$still->id], Schreiben::AUSSONDERUNG));
    }

    public function test_seiten_nur_mit_recht(): void
    {
        $mitarbeiter = Benutzer::factory()->create();
        $mitarbeiter->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($mitarbeiter);
        $this->assertFalse(Datenschutz::canAccess());
        $this->assertFalse(Dubletten::canAccess());
        $this->actingAs($this->benutzer);
        $this->assertTrue(Datenschutz::canAccess());
        $this->assertTrue(Dubletten::canAccess());
    }
}

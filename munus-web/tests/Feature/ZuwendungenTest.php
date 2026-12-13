<?php

namespace Tests\Feature;

use App\Buchhaltung\Zuwendungen;
use App\Filament\Resources\Zuwendungsbestaetigungen\Seiten\ZuwendungsbestaetigungenListe;
use App\Filament\Resources\Zuwendungsbestaetigungen\ZuwendungsbestaetigungResource;
use App\Listen\Ausgabe;
use App\Listen\Buchhaltung\OffeneZuwendungen;
use App\Listen\Buchhaltung\SpendenOhneSpender;
use App\Listen\Buchhaltung\SpenderOhneAnschrift;
use App\Listen\Buchhaltung\Zuwendungsregister;
use App\Models\Adresse;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungsjahr;
use App\Models\Buchungskonto;
use App\Models\Gemeinde;
use App\Models\Person;
use App\Models\Recht;
use App\Models\Rolle;
use App\Models\Verband;
use App\Models\Zuwendungsbestaetigung;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class ZuwendungenTest extends TestCase
{
    use RefreshDatabase;

    private Person $erika;

    private int $konto;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $this->anmelden('kassierer');

        $verband = Verband::query()->where('kuerzel', 'MJV')->firstOrFail();
        $verband->adressen()->attach(Adresse::query()->create(['strasse' => 'Musterstraße', 'hausnummer_von' => 1, 'plz' => '77777', 'ort' => 'Musterstadt']));
        Zuwendungen::einstellungenSpeichern(['verband_id' => $verband->id, 'vorlage' => 'koerperschaft', 'zwecke' => 'der Jugendhilfe',
            'finanzamt' => 'Musterstadt', 'steuernummer' => '77/777/77777', 'bescheid' => 'freistellung', 'bescheid_datum' => '2025-03-01',
            'veranlagungszeitraum' => '2022 bis 2024', 'ort' => 'Musterstadt', 'unterzeichner' => 'Admin Munus', 'funktion' => 'Kassierer']);

        $this->erika = Person::query()->where('vorname', 'Erika')->firstOrFail();
        $this->konto = Buchungskonto::query()->where('titel', 'Spenden allgemein')->value('id');
        $this->spende('2025-03-14', 50);
        $this->spende('2025-11-30', 120, Buchungsart::SPENDE_VERZICHT_AUFWENDUNGSERSATZ);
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

    private function spende(string $datum, float $betrag, int $art = Buchungsart::SPENDE, array $daten = []): Buchung
    {
        return Buchung::query()->create(['datum' => $datum, 'betrag' => $betrag, 'buchungsart_id' => $art,
            'buchungskonto_id' => $this->konto, 'person_id' => $this->erika->id, 'text' => 'Spende', ...$daten]);
    }

    private function fehler(callable $schritt): string
    {
        try {
            $schritt();
        } catch (ValidationException $e) {
            return implode(' ', $e->validator->errors()->all());
        }
        $this->fail('Es wurde kein Fehler gemeldet.');
    }

    public function test_sammelbestaetigung_mit_nummer_sperre_und_doppel(): void
    {
        $z = Zuwendungen::ausstellen('person', $this->erika->id, 2025);

        $this->assertSame(['2025-0001', 'Erika Mustermann', '170.00', false], [$z->nummer, $z->empfaenger_name, $z->betrag, $z->einzelbestaetigung]);
        $this->assertSame(['2025-03-14', '2025-11-30'], [$z->beginn->toDateString(), $z->ende->toDateString()]);
        $this->assertStringContainsString('77777 Musterstadt', $z->empfaenger_anschrift);
        $this->assertSame([true, true], $z->buchungen->pluck('gesperrt')->all());
        $pdf = $z->doppel->pdf();
        $this->assertStringStartsWith('%PDF', $pdf);
        $this->assertSame(hash('sha256', $pdf), $z->doppel->pruefsumme);

        // Nichts mehr offen; eine weitere Spende ergibt die nächste Nummer, als Einzelbestätigung
        $this->assertStringContainsString('keine offenen Zuwendungen', $this->fehler(fn () => Zuwendungen::ausstellen('person', $this->erika->id, 2025)));
        $this->spende('2025-12-20', 30);
        $zwei = Zuwendungen::ausstellen('person', $this->erika->id, 2025);
        $this->assertSame(['2025-0002', true], [$zwei->nummer, $zwei->einzelbestaetigung]);
        $this->assertSame('2026-0001', (function () {
            $this->spende('2026-01-05', 10);

            return Zuwendungen::ausstellen('person', $this->erika->id, 2026)->nummer;
        })());
    }

    public function test_spender_ist_organisation_dann_gemeinde_dann_person(): void
    {
        $gemeinde = Gemeinde::query()->firstOrFail();
        $gemeinde->adressen()->attach(Adresse::query()->create(['strasse' => 'Kirchweg', 'hausnummer_von' => 2, 'plz' => '77777', 'ort' => 'Musterstadt']));
        Buchung::query()->create(['datum' => '2025-05-01', 'betrag' => 200, 'buchungsart_id' => Buchungsart::SPENDE,
            'buchungskonto_id' => $this->konto, 'gemeinde_id' => $gemeinde->id, 'person_id' => $this->erika->id, 'text' => 'Kollekte']);

        $offen = Zuwendungen::offene(2025);
        $this->assertSame([170.0, 200.0], [$offen['person:'.$this->erika->id]['summe'], $offen['gemeinde:'.$gemeinde->id]['summe']]);

        [$erstellt, $uebergangen] = Zuwendungen::alleAusstellen(2025);
        $this->assertCount(2, $erstellt);
        $this->assertSame([], $uebergangen);
        $this->assertSame($gemeinde->bezeichnung(), Zuwendungsbestaetigung::query()->where('empfaenger_typ', 'gemeinde')->value('empfaenger_name'));
    }

    public function test_ersetzen_mit_neuer_nummer_und_aktueller_anschrift(): void
    {
        $alt = Zuwendungen::ausstellen('person', $this->erika->id, 2025);
        $this->erika->adressen()->updateExistingPivot($this->erika->adressen()->first()->id, ['inaktuell' => true]);
        $this->erika->adressen()->attach(Adresse::query()->create(['strasse' => 'Neuer Weg', 'hausnummer_von' => 5, 'plz' => '77778', 'ort' => 'Beispielheim']));

        $neu = Zuwendungen::ersetzen($alt);

        $this->assertSame(['2025-0002', $alt->id, '170.00'], [$neu->nummer, $neu->ersetzt_id, $neu->betrag]);
        $this->assertStringContainsString('Neuer Weg 5', $neu->empfaenger_anschrift);
        $this->assertSame(Zuwendungsbestaetigung::ERSETZT, $alt->refresh()->stand);
        $this->assertSame($neu->id, $alt->ersetztDurch->id);
        $this->assertSame([true, true], $neu->buchungen->pluck('gesperrt')->all());
        $this->assertStringContainsString('Nur eine gültige', $this->fehler(fn () => Zuwendungen::ersetzen($alt)));
    }

    public function test_zurueckziehen_entsperrt_nur_in_offenen_jahren(): void
    {
        $z = Zuwendungen::ausstellen('person', $this->erika->id, 2025);
        $this->assertStringContainsString('Grund', $this->fehler(fn () => Zuwendungen::zurueckziehen($z, ' ')));

        Zuwendungen::zurueckziehen($z, 'Falscher Spender');
        $z->refresh();
        $this->assertSame([Zuwendungsbestaetigung::ZURUECKGEZOGEN, 'Falscher Spender'], [$z->stand, $z->zurueckgezogen_grund]);
        $this->assertSame([false, false], $z->buchungen()->get()->pluck('gesperrt')->all());
        $this->assertSame(170.0, Zuwendungen::offene(2025)->first()['summe'], 'Die Spenden sind wieder offen');

        // In einem abgeschlossenen Jahr bleibt die Sperre
        $zwei = Zuwendungen::ausstellen('person', $this->erika->id, 2025);
        Buchungsjahr::query()->create(['jahr' => 2025, 'gesperrt' => true]);
        Zuwendungen::zurueckziehen($zwei, 'Doppelt ausgestellt');
        $this->assertSame([true, true], $zwei->buchungen()->get()->pluck('gesperrt')->all());
    }

    public function test_bestaetigte_buchung_laesst_sich_nicht_stornieren_und_nichts_wird_geaendert(): void
    {
        $z = Zuwendungen::ausstellen('person', $this->erika->id, 2025);
        $buchung = $z->buchungen->first();

        $this->assertStringContainsString('2025-0001', $this->fehler(fn () => $buchung->stornieren()));
        $this->assertStringContainsString('nicht mehr ändern', $this->fehler(fn () => $buchung->update(['betrag' => 60])));
        $this->assertStringContainsString('nicht ändern', $this->fehler(fn () => $z->update(['betrag' => 1])));
        $this->assertStringContainsString('nie gelöscht', $this->fehler(fn () => $z->delete()));
        $this->assertStringContainsString('nicht ändern', $this->fehler(fn () => $z->doppel->update(['pruefsumme' => 'x'])));

        Zuwendungen::zurueckziehen($z, 'Spende zurückgezahlt');
        $this->assertSame(-50.0, (float) $buchung->refresh()->stornieren()->betrag);
        $this->assertSame(120.0, Zuwendungen::offene(2025)->first()['summe'], 'Stornierte Spenden zählen nicht');
    }

    public function test_maengel_der_einstellungen(): void
    {
        $this->assertSame([], Zuwendungen::maengel());

        Zuwendungen::einstellungenSpeichern([...Zuwendungen::einstellungen(), 'bescheid_datum' => '2020-01-01']);
        $this->assertStringContainsString('älter als 5 Jahre', implode(' ', Zuwendungen::maengel()));
        $this->assertStringContainsString('unvollständig', $this->fehler(fn () => Zuwendungen::ausstellen('person', $this->erika->id, 2025)));

        Zuwendungen::einstellungenSpeichern([...Zuwendungen::einstellungen(), 'bescheid' => 'feststellung', 'bescheid_datum' => '2023-06-01']);
        $this->assertStringContainsString('älter als 3 Jahre', implode(' ', Zuwendungen::maengel()));

        Zuwendungen::einstellungenSpeichern([...Zuwendungen::einstellungen(), 'vorlage' => 'oeffentlich', 'zwecke' => 'kirchlicher Zwecke']);
        $this->assertSame([], Zuwendungen::maengel());
        $this->assertSame('oeffentlich', Zuwendungen::ausstellen('person', $this->erika->id, 2025)->vorlage);

        Zuwendungen::einstellungenSpeichern(['vorlage' => 'oeffentlich']);
        $this->assertCount(4, Zuwendungen::maengel());
    }

    public function test_spender_ohne_anschrift(): void
    {
        $this->erika->adressen()->detach();

        $this->assertNull(Zuwendungen::offene(2025)->first()['anschrift']);
        $this->assertStringContainsString('keine gültige Anschrift', $this->fehler(fn () => Zuwendungen::ausstellen('person', $this->erika->id, 2025)));
        [$erstellt, $uebergangen] = Zuwendungen::alleAusstellen(2025);
        $this->assertSame([[], ['Erika Mustermann']], [$erstellt, $uebergangen]);
        $this->assertSame('fehlt', (new SpenderOhneAnschrift(2025))->datensaetze()[0]['Anschrift']);
    }

    public function test_betrag_in_worten(): void
    {
        $this->assertSame('einhundertsiebzig Euro', Zuwendungen::inWorten(170));
        $this->assertSame('ein Euro und fünfzig Cent', Zuwendungen::inWorten(1.5));
        $this->assertSame('eintausendeins Euro und ein Cent', Zuwendungen::inWorten(1001.01));
    }

    public function test_listen(): void
    {
        $z = Zuwendungen::ausstellen('person', $this->erika->id, 2025);
        Zuwendungen::ersetzen($z);
        // Spenden ohne Person gibt es nur aus Altdaten; hier ohne Prüfung angelegt
        Buchung::withoutEvents(fn () => Buchung::query()->create(['datum' => '2025-08-01', 'betrag' => 25, 'buchungsart_id' => Buchungsart::SPENDE,
            'buchungskonto_id' => $this->konto, 'text' => 'Anonyme Spende']));

        $register = (new Zuwendungsregister(2025))->datensaetze();
        $this->assertSame(['ersetzt durch 2025-0002', 'gültig (Ersatz für 2025-0001)'], [$register[0]['Stand'], $register[1]['Stand']]);
        $this->assertSame('170,00 €', end($register)['Betrag']);
        $this->assertSame(['Anonyme Spende'], array_values(array_filter(array_column((new SpendenOhneSpender(2025))->datensaetze(), 'Text'))));
        $this->assertSame([], (new OffeneZuwendungen(2025))->datensaetze());
        foreach (array_keys(Ausgabe::FORMATE) as $format) {
            $this->assertNotEmpty(Ausgabe::erzeugen(new Zuwendungsregister(2025), $format)[0]);
        }
    }

    public function test_oberflaeche_ausstellen_herunterladen_zurueckziehen(): void
    {
        Livewire::test(ZuwendungsbestaetigungenListe::class)
            ->callAction('ausstellen', ['jahr' => 2025, 'spender' => ['person:'.$this->erika->id]])
            ->assertHasNoActionErrors()
            ->assertNotified('Bestätigung ausgestellt');
        $z = Zuwendungsbestaetigung::query()->sole();

        Livewire::test(ZuwendungsbestaetigungenListe::class)
            ->assertCanSeeTableRecords([$z])
            ->callAction(TestAction::make('doppel')->table($z))
            ->assertFileDownloaded('zuwendungsbestaetigung-2025-0001.pdf')
            ->callAction(TestAction::make('zurueckziehen')->table($z), ['grund' => 'Test'])
            ->assertNotified('Zurückgezogen');
        $this->assertSame(Zuwendungsbestaetigung::ZURUECKGEZOGEN, $z->refresh()->stand);

        Livewire::test(ZuwendungsbestaetigungenListe::class)
            ->callAction('einstellungen', [...Zuwendungen::einstellungen(), 'ort' => 'Beispielheim'])
            ->assertHasNoActionErrors();
        $this->assertSame('Beispielheim', Zuwendungen::einstellungen()['ort']);
    }

    public function test_rechte(): void
    {
        // Nur Buchhaltung sehen: Register ja, ausstellen nein
        $benutzer = Benutzer::factory()->create();
        $benutzer->rechte()->attach(Recht::query()->where('kuerzel', 'buchhaltung.sehen')->value('id'));
        $this->actingAs($benutzer);
        $this->get(ZuwendungsbestaetigungResource::getUrl())->assertOk();
        Livewire::test(ZuwendungsbestaetigungenListe::class)->assertActionHidden('ausstellen')->assertActionHidden('einstellungen');

        $this->anmelden('mitarbeiter');
        $this->assertFalse(ZuwendungsbestaetigungResource::canAccess());
    }
}

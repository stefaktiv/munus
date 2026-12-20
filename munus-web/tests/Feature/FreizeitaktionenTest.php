<?php

namespace Tests\Feature;

use App\Buchhaltung\Teilnehmerkonto;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Freizeiten\Freizeitaktionen;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Freizeit;
use App\Models\Mailversand;
use App\Models\Person;
use App\Models\Rolle;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class FreizeitaktionenTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-12 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $this->freizeit = $this->freizeit('Testfreizeit');
        $benutzer = Benutzer::factory()->create(['vorname' => 'Admin', 'nachname' => 'Munus']);
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    private function freizeit(string $titel, array $daten = []): Freizeit
    {
        return Freizeit::query()->create(['titel' => $titel, 'status' => Freizeitaktionen::STATUS_NORMAL,
            'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00', 'preis' => 290, 'mitarbeiterpreis' => 60, 'anzahlung' => 100,
            'fruehbucherrabatt' => true, 'fruehbucherrabatt_bis' => '2027-01-31', 'fruehbucherpreis' => 260, ...$daten]);
    }

    private function anmelden(string $vorname, array $daten = [], ?Freizeit $freizeit = null): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => ($freizeit ?? $this->freizeit)->id,
            'person_id' => Person::query()->where('vorname', $vorname)->value('id'), ...$daten]);
    }

    private function zahlung(Anmeldung $anmeldung, float $betrag): void
    {
        Buchung::query()->create(['datum' => '2026-12-12', 'betrag' => $betrag,
            'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $anmeldung->id]);
    }

    public function test_absagen_und_zuruecknehmen(): void
    {
        $lena = $this->anmelden('Lena');
        $this->zahlung($lena, 100);
        $max = $this->anmelden('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);
        $paul = $this->anmelden('Paul', ['stornierung' => true]);
        $erika = $this->anmelden('Erika', ['absage' => true, 'absage_grund' => 'Zu spät angemeldet']);
        // Eine gesperrte Gebühr wird storniert statt gelöscht
        Buchung::query()->where('anmeldung_id', $max->id)->sole()->sperren();

        $abgesagt = Freizeitaktionen::absagen($this->freizeit, true, 'zu wenige Anmeldungen');
        $this->assertEqualsCanonicalizing([$lena->id, $max->id], $abgesagt->pluck('id')->all());
        $this->assertSame(Freizeit::STATUS_ABGESAGT, $this->freizeit->fresh()->status);
        $lena->refresh();
        $this->assertTrue($lena->absage);
        $this->assertSame('Freizeit abgesagt: zu wenige Anmeldungen', $lena->absage_grund);
        $this->assertSame('2026-12-12', $lena->absage_am->toDateString());
        $stand = Teilnehmerkonto::stand($lena);
        $this->assertSame([0.0, 0.0, -100.0], [$stand['gebuehren'], $stand['rabatte'], $stand['offen']]);
        $this->assertSame(0.0, Teilnehmerkonto::offen($max->fresh()));
        $this->assertSame(1, Buchung::query()->where('anmeldung_id', $max->id)->whereNotNull('storno_von_id')->count());
        $this->assertFalse($paul->fresh()->absage);

        $wieder = Freizeitaktionen::absageZuruecknehmen($this->freizeit, Freizeitaktionen::STATUS_NORMAL, true);
        $this->assertEqualsCanonicalizing([$lena->id, $max->id], $wieder->pluck('id')->all());
        $this->assertSame(Freizeitaktionen::STATUS_NORMAL, $this->freizeit->fresh()->status);
        $lena->refresh();
        $this->assertFalse($lena->absage);
        $this->assertNull($lena->absage_grund);
        $this->assertSame(160.0, Teilnehmerkonto::offen($lena)); // 290 − 30 Frühbucher − 100 bezahlt
        $this->assertSame(60.0, Teilnehmerkonto::offen($max->fresh()));
        $this->assertTrue($erika->fresh()->absage);
        $this->assertTrue($paul->fresh()->stornierung);

        $this->expectException(ValidationException::class);
        Freizeitaktionen::absageZuruecknehmen($this->freizeit, Freizeit::STATUS_ABGESAGT, true);
    }

    public function test_preis_aendern(): void
    {
        $lena = $this->anmelden('Lena');
        $paul = $this->anmelden('Paul', ['warteliste' => true]);
        $erika = $this->anmelden('Erika', ['stornierung' => true]);
        $max = $this->anmelden('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);

        $geaendert = Freizeitaktionen::preisAendern($this->freizeit, 'teilnehmer', 320, true);
        // Nur angemeldete Teilnehmer; wer auf der Warteliste steht, zahlt beim Nachrücken den neuen Preis.
        $this->assertSame([$lena->id], $geaendert->pluck('id')->all());
        $this->assertSame('320.00', $this->freizeit->fresh()->preis);
        $nachtrag = Buchung::query()->where('anmeldung_id', $lena->id)->where('buchungsart_id', Buchungsart::TEILNEHMERGEBUEHREN)->latest('id')->first();
        $this->assertSame(30.0, (float) $nachtrag->betrag);
        $this->assertSame('Änderung der Teilnehmergebühren von 290,00 € auf 320,00 €', $nachtrag->text);
        $this->assertSame(290.0, Teilnehmerkonto::offen($lena->fresh())); // 320 − 30 Frühbucher
        $this->assertSame(0.0, Teilnehmerkonto::offen($paul->fresh()));
        $this->assertSame(0.0, Teilnehmerkonto::offen($erika->fresh()));

        // Nochmals derselbe Preis: nichts nachzubuchen
        $this->assertCount(0, Freizeitaktionen::preisAendern($this->freizeit->fresh(), 'teilnehmer', 320, true));

        // Mitarbeiterpreis nur für neue Anmeldungen
        $this->assertCount(0, Freizeitaktionen::preisAendern($this->freizeit->fresh(), 'mitarbeiter', 80, false));
        $this->assertSame(60.0, Teilnehmerkonto::offen($max->fresh()));
        $this->assertSame(80.0, Teilnehmerkonto::offen($this->anmelden('Anna', ['status' => Anmeldung::STATUS_MITARBEITER])));

        $this->expectException(ValidationException::class);
        Freizeitaktionen::preisAendern($this->freizeit->fresh(), 'teilnehmer', 50, true);
    }

    public function test_offene_betraege_ausbuchen(): void
    {
        $lena = $this->anmelden('Lena');
        $this->zahlung($lena, 200);
        $paul = $this->anmelden('Paul');
        $this->zahlung($paul, 300); // Guthaben 40
        $max = $this->anmelden('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);

        $this->assertSame(['anzahl' => 2, 'summe' => 120.0], Freizeitaktionen::offeneBetraege($this->freizeit));
        $this->assertSame(['anzahl' => 1, 'summe' => 60.0], Freizeitaktionen::ausbuchen($this->freizeit, 'erlass', null, [$max->id]));
        $this->assertSame(Buchungsart::RABATT_MITARBEITERGEBUEHREN, Buchung::query()->where('anmeldung_id', $max->id)->latest('id')->value('buchungsart_id'));
        $this->assertSame(['anzahl' => 1, 'summe' => 60.0], Freizeitaktionen::ausbuchen($this->freizeit, 'geldeingang'));
        $this->assertSame(0.0, Teilnehmerkonto::offen($lena->fresh()));
        $this->assertSame(-40.0, Teilnehmerkonto::offen($paul->fresh()));
        $this->assertSame(['anzahl' => 0, 'summe' => 0.0], Freizeitaktionen::offeneBetraege($this->freizeit));
    }

    public function test_uebernahme_aus_anderer_freizeit(): void
    {
        $quelle = $this->freizeit('Vorjahr', ['beginn' => '2026-07-01 10:00', 'ende' => '2026-07-10 16:00']);
        $this->anmelden('Lena', [], $quelle);
        $this->anmelden('Paul', [], $quelle);
        $this->anmelden('Anna', ['stornierung' => true], $quelle);
        $this->anmelden('Max', ['status' => Anmeldung::STATUS_MITARBEITER, 'aufgaben' => [Anmeldung::AUFGABE_FREIZEITLEITER]], $quelle);
        $this->anmelden('Paul'); // schon in der Zielfreizeit
        $this->freizeit->update(['teilnehmer_max' => 1]);

        $kandidaten = Freizeitaktionen::uebernahmeKandidaten($quelle, $this->freizeit, 'teilnehmer');
        $this->assertSame(['Lena'], $kandidaten->pluck('person.vorname')->all());

        $this->assertSame(['uebernommen' => 1, 'warteliste' => 1], Freizeitaktionen::uebernehmen($quelle, $this->freizeit, 'teilnehmer', 'teilnehmer'));
        $lena = $this->freizeit->anmeldungen()->whereHas('person', fn ($q) => $q->where('vorname', 'Lena'))->sole();
        $this->assertTrue($lena->warteliste);
        $this->assertSame('Übernahme aus Freizeit '.$quelle->id, $lena->quelle);
        // Auf der Warteliste fallen noch keine Gebühren an.
        $this->assertSame(0.0, Teilnehmerkonto::offen($lena));

        $this->assertSame(['uebernommen' => 1, 'warteliste' => 0], Freizeitaktionen::uebernehmen($quelle, $this->freizeit, 'mitarbeiter', 'mitarbeiter'));
        $max = $this->freizeit->anmeldungen()->mitarbeiter()->sole();
        $this->assertSame([Anmeldung::AUFGABE_FREIZEITLEITER], $max->aufgaben);
        $this->assertSame(60.0, Teilnehmerkonto::offen($max));

        $this->expectException(ValidationException::class);
        Freizeitaktionen::uebernehmen($this->freizeit, $this->freizeit, 'teilnehmer', 'teilnehmer');
    }

    public function test_oberflaeche(): void
    {
        $max = $this->anmelden('Max', ['status' => Anmeldung::STATUS_MITARBEITER]);
        $lena = $this->anmelden('Lena');
        $parameter = ['record' => $this->freizeit->getRouteKey()];

        Livewire::test(FreizeitBearbeiten::class, $parameter)
            ->assertFormFieldDisabled('preis')
            ->assertFormFieldDisabled('mitarbeiterpreis')
            ->callAction('preisAendern', ['art' => 'teilnehmer', 'neu' => 300, 'nachtragen' => 'ja', 'mail' => false])
            ->assertHasNoActionErrors()
            ->assertRedirect();
        $this->assertSame('300.00', $this->freizeit->fresh()->preis);

        Livewire::test(FreizeitBearbeiten::class, $parameter)
            ->callAction('freizeitAbsagen', ['anmeldungen' => true, 'grund' => null, 'mail' => true, 'betreff' => 'Absage', 'text' => '{Anrede}, leider abgesagt.'])
            ->assertHasNoActionErrors()
            ->assertRedirect();
        $versand = Mailversand::query()->where('anlass', Mailversand::HINWEIS)->sole();
        $this->assertSame($this->freizeit->id, $versand->freizeit_id);
        $this->assertSame(['max.mustermann@example.org'], $versand->empfaenger()->pluck('adresse')->all());
        $this->assertSame('Testfreizeit', $versand->empfaenger()->sole()->platzhalter['Freizeit']);

        Livewire::test(FreizeitBearbeiten::class, $parameter)
            ->assertActionHidden('freizeitAbsagen')
            ->callAction('absageZuruecknehmen', ['status' => Freizeitaktionen::STATUS_NORMAL, 'anmeldungen' => true, 'mail' => false])
            ->assertHasNoActionErrors();
        $this->assertFalse($lena->fresh()->absage);

        $quelle = $this->freizeit('Vorjahr');
        $this->anmelden('Paul', [], $quelle);
        Livewire::test(FreizeitBearbeiten::class, $parameter)
            ->callAction('uebernehmen', ['quelle' => $quelle->id, 'von' => 'teilnehmer', 'als' => 'teilnehmer'])
            ->assertHasNoActionErrors();
        $this->assertSame(3, $this->freizeit->anmeldungen()->count());
        $paul = $this->freizeit->anmeldungen()->where('person_id', Person::query()->where('vorname', 'Paul')->value('id'))->sole();

        Livewire::test(FreizeitBearbeiten::class, $parameter)
            ->callAction('ausbuchen', ['wie' => 'erlass'])
            ->assertHasNoActionErrors();
        $this->assertSame(['anzahl' => 0, 'summe' => 0.0], Freizeitaktionen::offeneBetraege($this->freizeit));

        Livewire::test(AnmeldungenRelationManager::class, ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->selectTableRecords([$paul->id, $lena->id])
            ->callAction(TestAction::make('freizeitbrief')->table()->bulk(), ['freizeitbrief_am' => '2026-12-11'])
            ->assertHasNoFormErrors();
        $this->assertTrue($lena->fresh()->freizeitbrief);
        $this->assertSame('2026-12-11', $paul->fresh()->freizeitbrief_am->toDateString());
        $this->assertFalse($max->fresh()->freizeitbrief);
    }
}

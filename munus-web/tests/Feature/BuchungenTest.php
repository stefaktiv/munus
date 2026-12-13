<?php

namespace Tests\Feature;

use App\Filament\Buchhaltung\BuchungenRelationManager;
use App\Filament\Resources\Buchungen\BuchungResource;
use App\Filament\Resources\Buchungen\Seiten\BuchungenVerwalten;
use App\Filament\Resources\Buchungskonten\Seiten\BuchungskontenVerwalten;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungsjahr;
use App\Models\Buchungskonto;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Protokolleintrag;
use App\Models\Rolle;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class BuchungenTest extends TestCase
{
    use RefreshDatabase;

    private Freizeit $freizeit;

    private Buchungskonto $porto;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-10 10:00:00');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $this->freizeit = Freizeit::query()->create(['titel' => 'Testfreizeit', 'beginn' => '2026-07-01 10:00', 'ende' => '2026-07-10 16:00', 'preis' => 290]);
        $this->porto = Buchungskonto::query()->where('titel', 'Portokosten')->firstOrFail();
        $this->anmelden('kassierer');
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

    private function person(string $vorname): Person
    {
        return Person::query()->where('vorname', $vorname)->firstOrFail();
    }

    private function anmeldung(string $vorname): Anmeldung
    {
        return Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person($vorname)->id, 'status' => Anmeldung::STATUS_TEILNEHMER]);
    }

    private function ausgabe(array $daten = []): Buchung
    {
        return Buchung::query()->create(['datum' => '2026-03-05', 'betrag' => -12.50, 'buchungsart_id' => Buchungsart::AUSGABE,
            'buchungskonto_id' => $this->porto->id, 'text' => 'Briefmarken', ...$daten]);
    }

    public function test_buchung_erfassen_auf_konto(): void
    {
        $this->get(BuchungResource::getUrl())->assertOk();

        Livewire::test(BuchungenVerwalten::class)
            ->callAction('create', ['buchungsart_id' => Buchungsart::AUSGABE, 'datum' => '2026-03-05', 'betrag' => -12.5,
                'zuordnung' => 'konto', 'buchungskonto_id' => $this->porto->id, 'text' => 'Briefmarken', 'belegnummer' => 'B-17'])
            ->assertHasNoFormErrors();

        $buchung = Buchung::query()->firstOrFail();
        $this->assertSame('-12.50', $buchung->betrag);
        $this->assertSame($this->porto->id, $buchung->buchungskonto_id);
        $this->assertNull($buchung->freizeit_id);

        $this->get(BuchungResource::getUrl())->assertSee('4121 Portokosten')->assertSee('-12,50 €');
    }

    public function test_buchung_braucht_konto_oder_freizeit_und_betrag(): void
    {
        Livewire::test(BuchungenVerwalten::class)
            ->callAction('create', ['buchungsart_id' => Buchungsart::AUSGABE, 'datum' => '2026-03-05', 'betrag' => 0, 'zuordnung' => 'konto'])
            ->assertHasFormErrors(['betrag', 'buchungskonto_id' => 'required']);
        $this->assertSame(0, Buchung::query()->count());

        $this->expectException(ValidationException::class);
        Buchung::query()->create(['datum' => '2026-03-05', 'betrag' => 5, 'buchungsart_id' => Buchungsart::EINNAHME,
            'buchungskonto_id' => $this->porto->id, 'freizeit_id' => $this->freizeit->id]);
    }

    public function test_teilnehmergebuehr_uebernimmt_freizeit_person_und_titel_aus_der_anmeldung(): void
    {
        $anmeldung = $this->anmeldung('Lena');

        Livewire::test(BuchungenVerwalten::class)
            ->callAction('create', ['buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'datum' => '2026-04-01', 'betrag' => 290,
                'zuordnung' => 'freizeit', 'freizeit_id' => $this->freizeit->id, 'anmeldung_id' => $anmeldung->id])
            ->assertHasNoFormErrors();

        $buchung = Buchung::query()->where('buchungsart_id', Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG)->firstOrFail();
        $this->assertSame($this->freizeit->id, $buchung->freizeit_id);
        $this->assertSame($this->person('Lena')->id, $buchung->person_id);
        $this->assertSame('Teilnehmergebühren Geldeingang', $buchung->text);
    }

    public function test_art_mit_anmeldung_oder_person_pflicht_wird_ohne_abgewiesen(): void
    {
        try {
            Buchung::query()->create(['datum' => '2026-04-01', 'betrag' => 290, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN,
                'freizeit_id' => $this->freizeit->id]);
            $this->fail('Ohne Anmeldung gespeichert');
        } catch (ValidationException $fehler) {
            $this->assertArrayHasKey('anmeldung_id', $fehler->errors());
        }

        $spenden = Buchungskonto::query()->where('titel', 'Spenden allgemein')->firstOrFail();
        $this->expectExceptionMessage('muss eine Person angegeben sein');
        Buchung::query()->create(['datum' => '2026-04-01', 'betrag' => 50, 'buchungsart_id' => 21, 'buchungskonto_id' => $spenden->id]);
    }

    public function test_buchungsarten_je_zweck_wie_in_munus1(): void
    {
        $this->assertSame([1, 21, 22, 34, 100, 101, 134, 135], Buchungsart::erlaubt('konto'));
        $this->assertSame([21, 22], Buchungsart::erlaubt('person'));
        $this->assertSame([31, 32, 33, 34, 131, 132, 133, 134, 135], Buchungsart::erlaubt('planung'));
        $freizeit = Buchungsart::erlaubt('freizeit');
        $this->assertContains(53, $freizeit);
        $this->assertContains(134, $freizeit);
        $this->assertSame([], array_values(array_intersect([21, 22, 100], $freizeit)));
        $this->assertSame([1, 21, 22, 101], Buchungsart::erlaubt('konto', umsatz: true));
        $this->assertSame([1, 11, 13, 101, 111, 113], Buchungsart::erlaubt('freizeit', umsatz: true));
        $this->assertContains(31, Buchungsart::erlaubt('person', aktuell: 31));

        $gruppen = Buchungsart::auswahl('freizeit');
        $this->assertSame(['Freizeit', 'Anmeldung', 'Anmeldung, seltener'], array_keys($gruppen));
        $this->assertArrayHasKey(52, $gruppen['Anmeldung']);
        $this->assertArrayHasKey(53, $gruppen['Anmeldung, seltener']);
    }

    public function test_formular_bietet_nur_passende_buchungsarten(): void
    {
        Livewire::test(BuchungenRelationManager::class, ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->callAction(TestAction::make('create')->table(), ['buchungsart_id' => 21, 'datum' => '2026-06-20', 'betrag' => 50])
            ->assertHasFormErrors(['buchungsart_id']);

        Livewire::test(BuchungenVerwalten::class)
            ->callAction('create', ['buchungsart_id' => 131, 'datum' => '2026-03-05', 'betrag' => -10,
                'zuordnung' => 'konto', 'buchungskonto_id' => $this->porto->id])
            ->assertHasFormErrors(['buchungsart_id']);
        $this->assertSame(0, Buchung::query()->whereIn('buchungsart_id', [21, 131])->count());

        // Wechsel auf ein Buchungskonto: eine Art nur für Freizeiten wird geleert
        Livewire::test(BuchungenVerwalten::class)->mountAction('create')
            ->fillForm(['zuordnung' => 'freizeit', 'buchungsart_id' => 131])
            ->fillForm(['zuordnung' => 'konto'])
            ->assertSchemaStateSet(['buchungsart_id' => null]);
    }

    public function test_anmeldung_muss_zur_buchungsart_passen(): void
    {
        $lena = $this->anmeldung('Lena');
        $max = Anmeldung::query()->create(['freizeit_id' => $this->freizeit->id, 'person_id' => $this->person('Paul')->id, 'status' => Anmeldung::STATUS_MITARBEITER]);
        $art = fn (int $id): Buchungsart => Buchungsart::query()->findOrFail($id);

        $this->assertTrue($art(52)->passtZuAnmeldung($lena));
        $this->assertFalse($art(55)->passtZuAnmeldung($lena));
        $this->assertFalse($art(13)->passtZuAnmeldung($lena));
        $this->assertFalse($art(53)->passtZuAnmeldung($lena));
        $this->assertTrue($art(155)->passtZuAnmeldung($max));
        $this->assertFalse($art(151)->passtZuAnmeldung($max));

        $lena->forceFill(['stornierung' => true])->saveQuietly();
        foreach ([11, 13, 53, 111, 113] as $id) {
            $this->assertTrue($art($id)->passtZuAnmeldung($lena), "Art {$id}");
        }
        $this->assertFalse($art(52)->passtZuAnmeldung($lena));

        $this->expectExceptionMessage('passt nicht zu dieser Anmeldung');
        Buchung::query()->create(['datum' => '2026-04-01', 'betrag' => 30, 'buchungsart_id' => 52, 'anmeldung_id' => $lena->id]);
    }

    public function test_vorzeichen_passt_zur_buchungsart(): void
    {
        foreach ([[Buchungsart::AUSGABE, 5, 'negativ'], [Buchungsart::EINNAHME, -5, 'positiv']] as [$artId, $betrag, $text]) {
            try {
                $this->ausgabe(['buchungsart_id' => $artId, 'betrag' => $betrag]);
                $this->fail("Art {$artId} mit {$betrag} gespeichert");
            } catch (ValidationException $fehler) {
                $this->assertStringContainsString("ist der Betrag {$text}", $fehler->errors()['betrag'][0]);
            }
        }

        // Kostenrahmen in beide Richtungen, Storno mit umgekehrtem Vorzeichen
        $this->ausgabe(['buchungsart_id' => Buchungsart::KOSTENRAHMEN, 'betrag' => 500]);
        $this->ausgabe(['buchungsart_id' => Buchungsart::KOSTENRAHMEN, 'betrag' => -500]);
        $this->ausgabe()->stornieren();
        $this->assertSame(4, Buchung::query()->count());
    }

    public function test_aenderungen_und_loeschen_stehen_im_protokoll_und_loeschen_setzt_nur_vermerk(): void
    {
        $buchung = $this->ausgabe();

        Livewire::test(BuchungenVerwalten::class)
            ->callAction(TestAction::make(EditAction::class)->table($buchung), ['betrag' => -14.0, 'buchungskonto_id' => $this->porto->id, 'zuordnung' => 'konto'])
            ->assertHasNoFormErrors();
        $eintrag = Protokolleintrag::query()->where('tabelle', 'buchungen')->where('aktion', Protokolleintrag::GEAENDERT)->firstOrFail();
        $this->assertEquals(['alt' => '-12.50', 'neu' => '-14.00'], $eintrag->aenderungen['betrag']);

        Livewire::test(BuchungenVerwalten::class)->callAction(TestAction::make(DeleteAction::class)->table($buchung));

        $this->assertSoftDeleted($buchung);
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'buchungen')->where('aktion', Protokolleintrag::GELOESCHT)->exists());
        $this->assertSame(0, Buchung::query()->count());
        $this->assertSame(1, Buchung::withTrashed()->count());
    }

    public function test_abgeschlossenes_jahr_nur_zusatztext_aenderbar(): void
    {
        $buchung = $this->ausgabe(['datum' => '2025-11-03']);
        Buchungsjahr::sperren(2025);

        $this->assertTrue($buchung->fresh()->istGesperrt());
        $buchung->update(['zusatztext' => 'Beleg liegt im Ordner 2025']);
        $this->assertSame('Beleg liegt im Ordner 2025', $buchung->fresh()->zusatztext);

        foreach ([['betrag' => -20], ['belegnummer' => 'X'], ['beleg_fehlt' => true], ['datum' => '2026-01-02']] as $aenderung) {
            try {
                $buchung->fresh()->update($aenderung);
                $this->fail('Geändert: '.json_encode($aenderung));
            } catch (ValidationException $fehler) {
                $this->assertStringContainsString('abgeschlossen', implode(' ', $fehler->validator->errors()->all()));
            }
        }

        Livewire::test(BuchungenVerwalten::class)
            ->assertActionHidden(TestAction::make(DeleteAction::class)->table($buchung))
            ->assertActionVisible(TestAction::make('stornieren')->table($buchung));

        $this->expectException(ValidationException::class);
        $buchung->fresh()->delete();
    }

    public function test_in_abgeschlossenes_jahr_wird_nicht_gebucht_oder_verschoben(): void
    {
        Buchungsjahr::sperren(2025);
        $buchung = $this->ausgabe();

        Livewire::test(BuchungenVerwalten::class)
            ->callAction('create', ['buchungsart_id' => Buchungsart::AUSGABE, 'datum' => '2025-12-30', 'betrag' => -3,
                'zuordnung' => 'konto', 'buchungskonto_id' => $this->porto->id]);
        $this->assertSame(1, Buchung::query()->count());

        $this->expectExceptionMessage('Das Buchungsjahr 2025 ist abgeschlossen.');
        $buchung->update(['datum' => '2025-12-30']);
    }

    public function test_stornieren_legt_gegenbuchung_an(): void
    {
        $buchung = $this->ausgabe(['datum' => '2025-11-03', 'belegnummer' => 'B-3']);
        Buchungsjahr::sperren(2025);

        Livewire::test(BuchungenVerwalten::class)
            ->callAction(TestAction::make('stornieren')->table($buchung), ['datum' => '2026-12-10', 'hinweis' => 'Falsches Konto'])
            ->assertHasNoErrors();

        $storno = Buchung::query()->where('storno_von_id', $buchung->id)->firstOrFail();
        $this->assertSame('12.50', $storno->betrag);
        $this->assertSame('2026-12-10', $storno->datum->toDateString());
        $this->assertSame($this->porto->id, $storno->buchungskonto_id);
        $this->assertSame('Storno: Briefmarken', $storno->text);
        $this->assertSame('Falsches Konto', $storno->zusatztext);
        $this->assertTrue($buchung->fresh()->istStorniert());
        $this->assertSame(0.0, (float) Buchung::query()->sum('betrag'));

        Livewire::test(BuchungenVerwalten::class)
            ->assertActionHidden(TestAction::make('stornieren')->table($buchung->fresh()))
            ->assertActionHidden(TestAction::make('stornieren')->table($storno));

        $this->expectExceptionMessage('bereits storniert');
        $buchung->fresh()->stornieren();
    }

    public function test_gesperrte_buchung_wie_abgeschlossenes_jahr(): void
    {
        $buchung = $this->ausgabe();
        $buchung->sperren();

        $this->assertSame('sie ist gesperrt', $buchung->fresh()->sperrgrund());
        $this->expectException(ValidationException::class);
        $buchung->fresh()->update(['betrag' => -1]);
    }

    public function test_gesperrt_laesst_sich_nicht_ueber_das_formular_setzen(): void
    {
        $buchung = $this->ausgabe();
        $buchung->update(['gesperrt' => true]);

        $this->assertFalse($buchung->fresh()->gesperrt);
    }

    public function test_freizeit_und_person_mit_euer_buchungen_nicht_loeschbar(): void
    {
        $this->anmelden('verwaltung');
        $anmeldung = $this->anmeldung('Lena');
        Buchung::query()->create(['datum' => '2026-04-01', 'betrag' => 290, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG,
            'anmeldung_id' => $anmeldung->id]);

        Livewire::test(FreizeitBearbeiten::class, ['record' => $this->freizeit->id])
            ->callAction(DeleteAction::class)
            ->assertNotified('Löschen nicht möglich');
        $this->assertNotSoftDeleted($this->freizeit);

        Livewire::test(PersonBearbeiten::class, ['record' => $this->person('Lena')->id])
            ->callAction(DeleteAction::class)
            ->assertNotified('Löschen nicht möglich');
        $this->assertNotSoftDeleted($this->person('Lena'));

        Livewire::test(AnmeldungenRelationManager::class, ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->callAction(TestAction::make(DeleteAction::class)->table($anmeldung))
            ->assertNotified('Löschen nicht möglich');
        $this->assertModelExists($anmeldung);

        $this->assertSame('Die Freizeit hat 1 Buchung, die in die Einnahmen-Überschuss-Rechnung eingeht, und lässt sich deshalb nicht löschen.',
            Buchung::loeschsperre($this->freizeit));
    }

    public function test_anmeldung_ohne_euer_buchungen_loeschen_setzt_vermerk_an_forderungen(): void
    {
        $anmeldung = $this->anmeldung('Paul');
        $forderung = Buchung::query()->create(['datum' => '2026-04-01', 'betrag' => 290, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN,
            'anmeldung_id' => $anmeldung->id]);

        $anmeldung->delete();

        $this->assertModelMissing($anmeldung);
        $this->assertSoftDeleted($forderung);
    }

    public function test_reiter_buchungen_bei_freizeit_und_person(): void
    {
        $anmeldung = $this->anmeldung('Lena');
        Buchung::query()->create(['datum' => '2026-04-01', 'betrag' => 290, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG,
            'anmeldung_id' => $anmeldung->id, 'text' => 'Überweisung Lena']);

        Livewire::test(BuchungenRelationManager::class, ['ownerRecord' => $this->freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->assertSee('Überweisung Lena')
            ->callAction(TestAction::make('create')->table(), ['buchungsart_id' => Buchungsart::AUSGABE, 'datum' => '2026-06-20', 'betrag' => -2400,
                'text' => 'Miete Zeltplatz'])
            ->assertHasNoFormErrors();
        $this->assertSame(-2400.0, (float) Buchung::query()->where('text', 'Miete Zeltplatz')->value('betrag'));
        $this->assertSame($this->freizeit->id, Buchung::query()->where('text', 'Miete Zeltplatz')->value('freizeit_id'));

        Livewire::test(BuchungenRelationManager::class, ['ownerRecord' => $this->person('Lena'), 'pageClass' => PersonBearbeiten::class])
            ->assertSee('Überweisung Lena')->assertDontSee('Miete Zeltplatz');
    }

    public function test_ohne_buchhaltungsrecht_keine_buchungen(): void
    {
        $this->anmelden('mitarbeiter');

        $this->get(BuchungResource::getUrl())->assertForbidden();
        $this->assertFalse(BuchungenRelationManager::canViewForRecord($this->freizeit, FreizeitBearbeiten::class));
    }

    public function test_benutztes_konto_laesst_sich_nicht_loeschen(): void
    {
        $this->ausgabe()->delete();

        Livewire::test(BuchungskontenVerwalten::class)
            ->assertActionHidden(TestAction::make(DeleteAction::class)->table($this->porto));
    }
}

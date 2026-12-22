<?php

namespace Tests\Feature;

use App\Filament\Kontaktdaten\AdressenRelationManager;
use App\Filament\Kontaktdaten\EmailadressenRelationManager;
use App\Filament\Resources\Gemeinden\Seiten\GemeindeBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonAnlegen;
use App\Filament\Resources\Personen\Seiten\PersonAnsehen;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonenListe;
use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Emailadresse;
use App\Models\Freizeit;
use App\Models\Gemeinde;
use App\Models\Katalogwert;
use App\Models\Konto;
use App\Models\Person;
use App\Models\Postleitzahl;
use App\Models\Protokolleintrag;
use App\Models\Recht;
use App\Models\Rolle;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\AttachAction;
use Filament\Actions\CreateAction;
use Filament\Actions\DetachAction;
use Filament\Actions\EditAction;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;
use Tests\TestCase;

class PersonenTest extends TestCase
{
    use RefreshDatabase;

    private function anmelden(string $rolle = 'verwaltung'): Benutzer
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', $rolle)->firstOrFail());
        $this->actingAs($benutzer);

        return $benutzer;
    }

    private function musterdaten(): void
    {
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
    }

    public function test_religion_und_krankheiten_sind_verschluesselt(): void
    {
        $person = Person::query()->create(['nachname' => 'Probe', 'religion' => '5', 'krankheiten' => 'Heuschnupfen']);

        $roh = DB::table('personen')->where('id', $person->id)->first();
        $this->assertStringNotContainsString('Heuschnupfen', $roh->krankheiten);
        $this->assertNotSame('5', $roh->religion);
        $this->assertSame('Heuschnupfen', $person->fresh()->krankheiten);

        $eintrag = Protokolleintrag::query()->where('tabelle', 'personen')->where('datensatz_id', $person->id)->first();
        $this->assertSame('***', $eintrag->aenderungen['krankheiten']['neu']);
        $this->assertSame('***', $eintrag->aenderungen['religion']['neu']);

        // Ein verwendeter Religionswert lässt sich nicht löschen, obwohl er verschlüsselt ist.
        $this->assertTrue(Katalogwert::query()->where('katalog', 11)->where('wert', 5)->first()->wirdVerwendet());
        $this->assertFalse(Katalogwert::query()->where('katalog', 11)->where('wert', 6)->first()->wirdVerwendet());
    }

    public function test_person_anlegen_und_religion_bearbeiten(): void
    {
        $this->anmelden('mitarbeiter');

        Livewire::test(PersonAnlegen::class)
            ->fillForm(['vorname' => 'Neu', 'nachname' => 'Person', 'geburtsdatum' => '2010-05-01', 'religion' => 5, 'geschlecht' => 10])
            ->call('create')
            ->assertHasNoFormErrors();

        $person = Person::query()->where('nachname', 'Person')->firstOrFail();
        $this->assertSame('5', $person->religion);

        Livewire::test(PersonBearbeiten::class, ['record' => $person->id])
            ->assertSchemaStateSet(['religion' => '5'])
            ->fillForm(['religion' => 13])
            ->call('save')
            ->assertHasNoFormErrors();
        $this->assertSame('13', $person->fresh()->religion);
    }

    public function test_liste_zeigt_wohnort_und_blendet_anonymisierte_aus(): void
    {
        $this->musterdaten();
        $anonym = Person::query()->create(['nachname' => 'Anonym']);
        $anonym->forceFill(['anonymisiert' => true])->save();
        $this->anmelden('nur_lesen');

        Livewire::test(PersonenListe::class)
            ->assertCanNotSeeTableRecords(Person::query()->get())
            ->assertSee('Bitte Suchkriterien eingeben')
            ->set('suchfelder', ['nachname' => '*'])->call('personenSuchen')
            ->assertCanSeeTableRecords(Person::query()->where('anonymisiert', false)->get())
            ->assertCanNotSeeTableRecords([$anonym])
            ->assertSee('77777 Musterstadt')
            ->assertDontSee('Beispielheim'); // alte Adresse von Max ist nicht mehr aktuell
    }

    public function test_nur_lesen_sieht_person_mit_kontaktdaten_ohne_bearbeiten(): void
    {
        $this->musterdaten();
        $max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $this->anmelden('nur_lesen');

        $this->get("/personen/{$max->id}")->assertOk()->assertSee('Mustermann');
        $this->get("/personen/{$max->id}/bearbeiten")->assertForbidden();

        Livewire::test(AdressenRelationManager::class, ['ownerRecord' => $max, 'pageClass' => PersonAnsehen::class])
            ->assertCanSeeTableRecords($max->adressen)
            ->assertActionHidden(TestAction::make(CreateAction::class)->table());
    }

    public function test_gemeinsame_adresse_zeigt_weitere_inhaber_und_aenderung_gilt_fuer_alle(): void
    {
        $this->musterdaten();
        $this->anmelden();
        $max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $erika = Person::query()->where('vorname', 'Erika')->firstOrFail();
        $adresse = $max->adressen()->wherePivot('inaktuell', false)->firstOrFail();

        $this->assertContains('Person: Mustermann, Erika', $adresse->inhaberliste($max));

        Livewire::test(AdressenRelationManager::class, ['ownerRecord' => $max, 'pageClass' => PersonBearbeiten::class])
            ->callAction(TestAction::make(EditAction::class)->table($adresse), ['strasse' => 'Neue Straße', 'zuordnung_hinweis' => 'nur bei Max'])
            ->assertHasNoFormErrors();

        $this->assertSame('Neue Straße', $erika->adressen()->first()->strasse);
        $this->assertSame('nur bei Max', $max->adressen()->whereKey($adresse->id)->first()->pivot->zuordnung_hinweis);
        $this->assertNull($erika->adressen()->first()->pivot->zuordnung_hinweis);
    }

    public function test_kontaktdatum_anlegen_zuordnen_und_entfernen(): void
    {
        $this->musterdaten();
        $benutzer = $this->anmelden('mitarbeiter');
        $gemeinde = Gemeinde::query()->where('name', 'Gemeinde Nord')->firstOrFail();

        $parameter = ['ownerRecord' => $gemeinde, 'pageClass' => GemeindeBearbeiten::class];
        Livewire::test(EmailadressenRelationManager::class, $parameter)
            ->callAction(TestAction::make(CreateAction::class)->table(), ['adresse' => 'kein-mail'])
            ->assertHasFormErrors(['adresse']);

        $komponente = Livewire::test(EmailadressenRelationManager::class, $parameter)
            ->callAction(TestAction::make(CreateAction::class)->table(), ['adresse' => 'nord@example.org', 'dienstlich' => true])
            ->assertHasNoFormErrors();

        $mail = Emailadresse::query()->where('adresse', 'nord@example.org')->firstOrFail();
        $this->assertSame($benutzer->id, $mail->angelegt_von);
        $this->assertTrue($gemeinde->emailadressen()->whereKey($mail->id)->exists());
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'emailadresse_inhaber')->where('aktion', Protokolleintrag::ZUGEORDNET)
            ->where('hinweis', 'Gemeinde Nord Musterstadt: nord@example.org')->exists());

        // Vorhandene E-Mail-Adresse zusätzlich zuordnen
        $vorhanden = Emailadresse::query()->where('adresse', 'anna.beispiel@example.org')->firstOrFail();
        $komponente->callAction(TestAction::make(AttachAction::class)->table(), ['recordId' => $vorhanden->id])->assertHasNoFormErrors();
        $this->assertTrue($gemeinde->emailadressen()->whereKey($vorhanden->id)->exists());

        // Entfernen: geteilte Adresse bleibt, eigene wird gelöscht
        $komponente->callAction(TestAction::make(DetachAction::class)->table($vorhanden));
        $this->assertNotNull($vorhanden->fresh());
        $komponente->callAction(TestAction::make(DetachAction::class)->table($mail));
        $this->assertNull($mail->fresh());
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'emailadresse_inhaber')->where('aktion', Protokolleintrag::ENTFERNT)->whereNotNull('datensatz_id')->exists());
    }

    public function test_inaktuell_setzt_datum(): void
    {
        $person = Person::query()->create(['nachname' => 'Probe']);
        $adresse = Adresse::query()->create(['ort' => 'Musterstadt']);
        $person->adressen()->attach($adresse);

        $person->adressen()->updateExistingPivot($adresse->id, ['inaktuell' => true]);
        $zuordnung = $person->adressen()->first()->pivot;
        $this->assertTrue($zuordnung->inaktuell);
        $this->assertNotNull($zuordnung->inaktuell_seit);
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'adresse_inhaber')->where('aktion', Protokolleintrag::GEAENDERT)->exists());
    }

    public function test_bezeichnungen(): void
    {
        $adresse = new Adresse(['strasse' => 'Musterstraße', 'hausnummer_von' => 3, 'hausnummer_bis' => 5, 'hausnummer_zusatz' => 'a', 'plz' => '77777', 'ort' => 'Musterstadt', 'land' => 151]);
        $this->assertSame('Musterstraße 3–5a, 77777 Musterstadt, Österreich', $adresse->bezeichnung());
        $this->assertSame('DE02 1203 0000 0000 2020 51', Konto::ibanFormatiert('de02120300000000202051'));
    }

    public function test_religion_und_krankheiten_nur_mit_recht(): void
    {
        $person = Person::query()->create(['nachname' => 'Probe', 'geschlecht' => 30, 'religion' => '5', 'krankheiten' => 'Heuschnupfen']);
        $rolle = Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail();
        $this->assertFalse($rolle->rechte()->where('kuerzel', 'personen.sensibel')->exists());
        $rolle->rechte()->detach(Recht::query()->whereIn('kuerzel', ['personen.sensibel', 'personen.religion'])->pluck('id'));
        $this->anmelden('mitarbeiter');

        Livewire::test(PersonBearbeiten::class, ['record' => $person->id])
            ->assertFormFieldHidden('krankheiten')
            ->assertFormFieldHidden('religion')
            ->fillForm(['vorname' => 'Paul'])
            ->call('save')
            ->assertHasNoFormErrors();

        $person->refresh();
        $this->assertSame('Paul', $person->vorname);
        $this->assertSame('Heuschnupfen', $person->krankheiten);
        $this->assertSame('5', $person->religion);
    }

    public function test_regionale_felder_kommen_aus_der_plz(): void
    {
        Postleitzahl::query()->create(['plz' => '77777', 'bundesland_schluessel' => '08', 'bundesland' => 'Baden-Württemberg', 'kreis' => 'Musterkreis']);

        $adresse = Adresse::query()->create(['plz' => '77777', 'ort' => 'Musterstadt', 'bundesland' => 'von Hand']);
        $this->assertSame('Baden-Württemberg', $adresse->bundesland);
        $this->assertSame('Musterkreis', $adresse->kreis);

        $adresse->update(['strasse' => 'Musterweg']);
        $this->assertSame('08', $adresse->fresh()->bundesland_schluessel);

        $adresse->update(['plz' => '77700']);
        $this->assertNull($adresse->fresh()->bundesland);

        $ausland = Adresse::query()->create(['plz' => '77777', 'ort' => 'Irgendwo', 'land' => 151]);
        $this->assertNull($ausland->bundesland);
    }

    public function test_nicht_mehr_bestehende_adresse_ist_ueberall_inaktuell(): void
    {
        $adresse = Adresse::query()->create(['ort' => 'Musterstadt']);
        $erster = Person::query()->create(['nachname' => 'Eins']);
        $zweiter = Person::query()->create(['nachname' => 'Zwei']);
        $erster->adressen()->attach($adresse);
        $zweiter->adressen()->attach($adresse);

        $adresse->update(['aktuell' => false]);

        $this->assertTrue($erster->adressen()->first()->pivot->inaktuell);
        $this->assertTrue($zweiter->adressen()->first()->pivot->inaktuell);
    }

    public function test_zielgruppe_nach_alter_region_und_teilnahme(): void
    {
        $this->anmelden();
        Carbon::setTestNow('2026-12-11 10:00:00');
        $neun = Person::query()->create(['vorname' => 'Neun', 'nachname' => 'Ziel', 'geburtsdatum' => '2017-12-11']);   // am Stichtag 9
        $zwoelf = Person::query()->create(['vorname' => 'Zwoelf', 'nachname' => 'Ziel', 'geburtsdatum' => '2013-12-12']); // morgen 13
        $dreizehn = Person::query()->create(['vorname' => 'Dreizehn', 'nachname' => 'Ziel', 'geburtsdatum' => '2013-12-11']);
        $acht = Person::query()->create(['vorname' => 'Acht', 'nachname' => 'Ziel', 'geburtsdatum' => '2017-12-12']);
        $nord = Adresse::query()->create(['strasse' => 'Musterstraße', 'plz' => '77777', 'ort' => 'Musterstadt']);
        $nord->forceFill(['bundesland' => 'Musterland', 'regierungsbezirk' => 'Nord', 'kreis' => 'Musterkreis'])->save();
        $neun->adressen()->attach($nord);
        $zwoelf->adressen()->attach($nord, ['inaktuell' => true]);
        $alt = Freizeit::query()->create(['titel' => 'Alt', 'beginn' => '2025-08-01', 'ende' => '2025-08-10']);
        $neu = Freizeit::query()->create(['titel' => 'Neu', 'beginn' => '2026-08-01', 'ende' => '2026-08-10']);
        Anmeldung::query()->create(['freizeit_id' => $alt->id, 'person_id' => $neun->id, 'status' => 100]);
        Anmeldung::query()->create(['freizeit_id' => $neu->id, 'person_id' => $zwoelf->id, 'status' => 300]);

        $liste = Livewire::test(PersonenListe::class)
            ->filterTable('zielgruppe', ['alter_von' => 9, 'alter_bis' => 12])
            ->assertCanSeeTableRecords([$neun, $zwoelf])->assertCanNotSeeTableRecords([$dreizehn, $acht]);
        $liste->filterTable('zielgruppe', ['alter_von' => 9, 'alter_bis' => 12, 'stichtag' => '2026-12-12'])
            ->assertCanSeeTableRecords([$neun, $acht])->assertCanNotSeeTableRecords([$zwoelf, $dreizehn]);
        $liste->filterTable('zielgruppe', ['regierungsbezirk' => 'Nord'])
            ->assertCanSeeTableRecords([$neun])->assertCanNotSeeTableRecords([$zwoelf, $acht]);
        $liste->filterTable('zielgruppe', ['teilnahme' => 'ja', 'teilnahme_als' => 'alle'])
            ->assertCanSeeTableRecords([$neun, $zwoelf])->assertCanNotSeeTableRecords([$acht]);
        $liste->filterTable('zielgruppe', ['teilnahme' => 'ja', 'teilnahme_als' => 'mitarbeiter'])
            ->assertCanSeeTableRecords([$zwoelf])->assertCanNotSeeTableRecords([$neun]);
        $liste->filterTable('zielgruppe', ['teilnahme' => 'ja', 'teilnahme_als' => 'alle', 'teilnahme_von' => '2026-01-01'])
            ->assertCanSeeTableRecords([$zwoelf])->assertCanNotSeeTableRecords([$neun]);
        $liste->filterTable('zielgruppe', ['teilnahme' => 'nein', 'teilnahme_als' => 'alle', 'teilnahme_freizeit' => $alt->id, 'alter_bis' => 13])
            ->assertCanSeeTableRecords([$zwoelf, $dreizehn, $acht])->assertCanNotSeeTableRecords([$neun]);
        Carbon::setTestNow();
    }
}

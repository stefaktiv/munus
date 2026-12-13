<?php

namespace Tests\Feature;

use App\Datenschutz\Datenauskunft;
use App\Datenschutz\Loeschung;
use App\Datenschutz\Zusammenfuehren;
use App\Filament\Pages\Monatsansicht;
use App\Filament\Pages\Terminliste;
use App\Filament\Resources\Kalender\Beziehungen\AusnahmenRelationManager;
use App\Filament\Resources\Kalender\Seiten\KalendereintragAnlegen;
use App\Filament\Resources\Kalender\Seiten\KalendereintragBearbeiten;
use App\Filament\Resources\Personen\Beziehungen\TermineRelationManager;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Kalender\Serie;
use App\Kalender\Termine;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\KalenderAusnahme;
use App\Models\Kalendereintrag;
use App\Models\Person;
use App\Models\Protokolleintrag;
use App\Models\Rolle;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

class KalenderTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($benutzer);
    }

    /** @param  array<string, mixed>  $werte */
    private function eintrag(array $werte): Kalendereintrag
    {
        return Kalendereintrag::query()->create(['titel' => 'Gruppenstunde', ...$werte]);
    }

    /** @return list<string> */
    private function tage(Kalendereintrag $e, string $von, string $bis): array
    {
        return array_map(fn (array $t): string => $t['beginn']->format('d.m.Y'),
            $e->refresh()->termine(CarbonImmutable::parse($von), CarbonImmutable::parse($bis)));
    }

    public function test_woechentliche_serie_mit_anzahl_berechnet_das_ende(): void
    {
        // Beginn an einem Dienstag: der Montag dieser Woche zählt nicht mit.
        $e = $this->eintrag(['beginn_datum' => '2027-01-05', 'serie' => true, 'serienmuster' => Serie::WOECHENTLICH,
            'serie_intervall' => 2, 'wochentage' => [2, 16], 'serie_anzahl' => 5]);

        $this->assertSame(18, $e->serie_wochentage);
        $this->assertSame('2027-02-04', $e->serie_ende->toDateString());
        $this->assertSame('alle 2 Wochen am Mo, Do, ab 05.01.2027, 5 Termine', $e->serieText());
        $this->assertSame(['07.01.2027', '18.01.2027', '21.01.2027', '01.02.2027', '04.02.2027'], $this->tage($e, '2027-01-01', '2027-12-31'));
        $this->assertSame([2, 16], $e->wochentage);
    }

    public function test_monatliche_und_jaehrliche_serien(): void
    {
        $tag31 = $this->eintrag(['beginn_datum' => '2027-01-31', 'serie' => true, 'serienmuster' => Serie::MONATLICH_TAG]);
        $this->assertSame(31, $tag31->serie_tag);
        $this->assertSame(['31.01.2027', '28.02.2027', '31.03.2027', '30.04.2027'], $this->tage($tag31, '2027-01-01', '2027-04-30'));
        $this->assertSame('monatlich am 31., ab 31.01.2027', $tag31->serieText());

        $letzterFreitag = $this->eintrag(['beginn_datum' => '2027-01-01', 'serie' => true, 'serienmuster' => Serie::MONATLICH_WOCHENTAG,
            'serie_wochentage' => 32, 'serie_instanz' => 5, 'serie_intervall' => 3, 'serie_ende' => '2027-12-31']);
        $this->assertSame(['29.01.2027', '30.04.2027', '30.07.2027', '29.10.2027'], $this->tage($letzterFreitag, '2027-01-01', '2028-12-31'));
        $this->assertSame('alle 3 Monate am letzten Freitag, ab 01.01.2027, bis 31.12.2027', $letzterFreitag->serieText());

        // Zweiter Sonntag im Mai
        $mai = $this->eintrag(['beginn_datum' => '2027-01-01', 'serie' => true, 'serienmuster' => Serie::JAEHRLICH_WOCHENTAG,
            'serie_wochentage' => 1, 'serie_instanz' => 2, 'serie_monat' => 5]);
        $this->assertSame(['09.05.2027', '14.05.2028'], $this->tage($mai, '2027-01-01', '2028-12-31'));
        $this->assertSame('jährlich am 2. Sonntag im Mai, ab 01.01.2027', $mai->serieText());

        $jahrestag = $this->eintrag(['beginn_datum' => '2028-02-29', 'serie' => true, 'serienmuster' => Serie::JAEHRLICH_TAG]);
        $this->assertSame(['29.02.2028', '28.02.2029', '28.02.2030'], $this->tage($jahrestag, '2028-01-01', '2030-12-31'));
        $this->assertSame('jährlich am 29.02., ab 29.02.2028', $jahrestag->serieText());
    }

    public function test_taegliche_serie_mit_ausnahme_und_mehrtaegigen_terminen(): void
    {
        $e = $this->eintrag(['beginn_datum' => '2027-03-01', 'ende_datum' => '2027-03-02', 'serie' => true,
            'serienmuster' => Serie::TAEGLICH, 'serie_intervall' => 3]);
        KalenderAusnahme::query()->create(['kalendereintrag_id' => $e->id, 'datum' => '2027-03-07']);

        // Der Termin vom 04.03. reicht bis zum 05.03. in den Zeitraum hinein.
        $this->assertSame(['04.03.2027', '10.03.2027'], $this->tage($e, '2027-03-05', '2027-03-12'));
        $this->assertSame('alle 3 Tage, ab 01.03.2027', $e->serieText());

        $einzeln = $this->eintrag(['beginn_datum' => '2027-03-01', 'ende_datum' => '2027-03-05']);
        $this->assertSame(['01.03.2027'], $this->tage($einzeln, '2027-03-05', '2027-03-06'));
        $this->assertSame([], $this->tage($einzeln, '2027-03-06', '2027-03-31'));
    }

    public function test_ohne_serie_werden_die_serienfelder_geleert(): void
    {
        $e = $this->eintrag(['beginn_datum' => '2027-05-03', 'beginn_zeit' => '18:00', 'ende_zeit' => '19:30', 'serie' => true,
            'serienmuster' => Serie::WOECHENTLICH]);
        $this->assertSame(2, $e->serie_wochentage);
        $this->assertSame('18:00–19:30', $e->zeittext());
        $this->assertSame('2027-05-03', $e->ende_datum->toDateString());

        $e->update(['serie' => false, 'ganztaegig' => true]);
        $e->refresh();
        foreach (Kalendereintrag::SERIENFELDER as $feld) {
            $this->assertNull($e->{$feld}, $feld);
        }
        $this->assertNull($e->beginn_zeit);
        $this->assertSame('ganztägig', $e->zeittext());
        $this->assertNull($e->serieText());
    }

    public function test_formular_legt_serie_mit_personen_an(): void
    {
        $max = Person::query()->create(['nachname' => 'Mustermann', 'vorname' => 'Max']);
        $erika = Person::query()->create(['nachname' => 'Mustermann', 'vorname' => 'Erika']);

        Livewire::withQueryParams(['person' => $max->id])->test(KalendereintragAnlegen::class)
            ->assertSet('data.personen', [(string) $max->id])
            ->fillForm(['titel' => 'Vorstandssitzung', 'typ' => 50, 'beginn_datum' => '2027-01-04', 'beginn_zeit' => '19:00',
                'serie' => true, 'serienmuster' => Serie::MONATLICH_WOCHENTAG])
            ->assertSet('data.serie_instanz', 1)
            ->assertSet('data.serie_wochentage', 2)
            ->fillForm(['serie_anzahl' => 3, 'personen' => [$max->id, $erika->id]])
            ->assertSee('Nächste Termine')
            ->call('create')
            ->assertHasNoFormErrors();

        $e = Kalendereintrag::query()->sole();
        $this->assertSame('monatlich am 1. Montag, ab 04.01.2027, 3 Termine', $e->serieText());
        $this->assertSame('2027-03-01', $e->serie_ende->toDateString());
        $this->assertEqualsCanonicalizing([$max->id, $erika->id], $e->personen->pluck('id')->all());
        $this->assertTrue(Protokolleintrag::query()->where('tabelle', 'kalendereintrag_person')->where('aktion', Protokolleintrag::ZUGEORDNET)->exists());

        Livewire::test(KalendereintragBearbeiten::class, ['record' => $e->getRouteKey()])
            ->fillForm(['serienmuster' => Serie::WOECHENTLICH, 'wochentage' => [2, 32], 'serie_anzahl' => null, 'serie_ende' => '2027-01-31'])
            ->call('save')
            ->assertHasNoFormErrors();
        $this->assertSame('wöchentlich am Mo, Fr, ab 04.01.2027, bis 31.01.2027', $e->refresh()->serieText());

        Livewire::test(KalendereintragAnlegen::class)
            ->fillForm(['titel' => 'Falsch', 'beginn_datum' => '2027-01-04', 'ende_datum' => '2027-01-03'])
            ->call('create')
            ->assertHasFormErrors(['ende_datum']);
    }

    public function test_reiter_termine_bei_der_person_und_rechte(): void
    {
        $max = Person::query()->create(['nachname' => 'Mustermann', 'vorname' => 'Max', 'reiter' => ['termine']]);
        $this->eintrag(['beginn_datum' => '2027-06-01'])->personen()->attach($max);

        $sitzung = $this->eintrag(['beginn_datum' => '2027-07-01', 'titel' => 'Sitzung']);
        $this->get('/personen/'.$max->id.'/bearbeiten')->assertOk()->assertSee('Termine');
        Livewire::test(TermineRelationManager::class, ['ownerRecord' => $max, 'pageClass' => PersonBearbeiten::class])
            ->assertSee('Gruppenstunde')->assertDontSee('Sitzung')
            ->callTableAction('attach', data: ['recordId' => $sitzung->id])
            ->assertSee('Sitzung');
        $this->assertSame(2, $max->kalendereintraege()->count());
        $ohneReiter = Person::query()->create(['nachname' => 'Muster', 'vorname' => 'Moritz', 'reiter' => []]);
        $this->assertFalse(TermineRelationManager::canViewForRecord($ohneReiter, PersonBearbeiten::class));
        $this->get('/kalender')->assertOk()->assertSee('Gruppenstunde');

        $nurLesen = Benutzer::factory()->create();
        $this->flushSession();
        $this->actingAs($nurLesen);
        $this->get('/kalender')->assertOk();
        $this->get('/kalender/anlegen')->assertForbidden();
    }

    public function test_datenschutz_beruecksichtigt_die_verknuepfungen(): void
    {
        $max = Person::query()->create(['nachname' => 'Mustermann', 'vorname' => 'Max']);
        $doppel = Person::query()->create(['nachname' => 'Mustermann', 'vorname' => 'Max']);
        $gemeinsam = $this->eintrag(['beginn_datum' => '2027-06-01']);
        $nurDoppel = $this->eintrag(['beginn_datum' => '2027-07-01', 'titel' => 'Geburtstagsfeier']);
        $gemeinsam->personen()->attach([$max->id, $doppel->id]);
        $nurDoppel->personen()->attach($doppel);

        $this->assertSame(2, Zusammenfuehren::vorschau($doppel)['Termine im Kalender']);
        $this->assertCount(2, Datenauskunft::rohdaten($doppel)['kalendereintraege']);
        $this->assertSame([['Beginn', 'Titel', 'Serie'], ['01.06.2027', 'Gruppenstunde', ''], ['01.07.2027', 'Geburtstagsfeier', '']],
            Datenauskunft::abschnitte($doppel)['Termine im Kalender']);

        Zusammenfuehren::ausfuehren($max, $doppel);
        $this->assertEqualsCanonicalizing([$gemeinsam->id, $nurDoppel->id], $max->kalendereintraege()->pluck('kalendereintraege.id')->all());

        Loeschung::reduzieren($max);
        $this->assertSame(0, $max->kalendereintraege()->count());
        $this->assertSame(2, Kalendereintrag::query()->count());
    }

    public function test_terminliste_mit_serien_geburtstagen_und_freizeiten(): void
    {
        $max = Person::query()->create(['nachname' => 'Mustermann', 'vorname' => 'Max', 'geburtsdatum' => '2012-02-29', 'geburtstag_im_kalender' => true]);
        Person::query()->create(['nachname' => 'Muster', 'vorname' => 'Moritz', 'geburtsdatum' => '2010-03-01']);
        $serie = $this->eintrag(['beginn_datum' => '2027-02-01', 'beginn_zeit' => '18:00', 'serie' => true,
            'serienmuster' => Serie::WOECHENTLICH, 'typ' => 50, 'ort' => 'Gemeindehaus']);
        $serie->personen()->attach($max);
        $this->eintrag(['beginn_datum' => '2027-02-10', 'titel' => 'Sitzung', 'typ' => 60, 'ganztaegig' => true]);
        Freizeit::query()->create(['titel' => 'Winterfreizeit', 'beginn' => '2027-02-26', 'ende' => '2027-03-02']);

        $titel = fn (array $filter): array => array_map(fn (array $t): string => $t['beginn']->format('d.m.').' '.$t['titel'],
            Termine::liste(['von' => '2027-02-01', 'bis' => '2027-02-28', ...$filter]));

        $this->assertSame(['01.02. Gruppenstunde', '08.02. Gruppenstunde', '10.02. Sitzung', '15.02. Gruppenstunde',
            '22.02. Gruppenstunde', '28.02. Geburtstag Max Mustermann (15)'], $titel([]));
        $this->assertSame(['10.02. Sitzung'], $titel(['typ' => 60]));
        $this->assertSame(['01.02. Gruppenstunde', '08.02. Gruppenstunde', '15.02. Gruppenstunde', '22.02. Gruppenstunde'],
            $titel(['suche' => 'gemeinde*haus']));
        $this->assertSame(['28.02. Geburtstag Max Mustermann (15)'], $titel(['suche' => 'geburtstag']));
        $this->assertContains('26.02. Winterfreizeit', $titel(['freizeiten' => true]));
        $this->assertCount(4, $titel(['person_id' => $max->id, 'geburtstage' => false]));

        // Fehlt das Ende, gilt ein Jahr ab dem Beginn.
        [$von, $bis] = Termine::zeitraum(['von' => '2027-02-01']);
        $this->assertSame('2028-02-01', $bis->toDateString());
        $this->expectException(ValidationException::class);
        Termine::zeitraum(['von' => '2027-01-01', 'bis' => '2033-01-02']);
    }

    public function test_einzelnen_termin_herausloesen_und_absagen(): void
    {
        $max = Person::query()->create(['nachname' => 'Mustermann', 'vorname' => 'Max']);
        $serie = $this->eintrag(['beginn_datum' => '2027-02-01', 'ende_datum' => '2027-02-02', 'beginn_zeit' => '18:00', 'serie' => true,
            'serienmuster' => Serie::WOECHENTLICH]);
        $serie->personen()->attach($max);

        $einzeln = Termine::herausloesen($serie, CarbonImmutable::parse('2027-02-08'));
        $this->assertFalse($einzeln->serie);
        $this->assertSame('2027-02-09', $einzeln->ende_datum->toDateString());
        $this->assertSame([$max->id], $einzeln->personen()->pluck('personen.id')->all());
        Termine::absagen($serie, CarbonImmutable::parse('2027-02-15'));
        $this->assertSame(['01.02.2027', '22.02.2027'], $this->tage($serie, '2027-02-01', '2027-02-28'));

        $titel = array_map(fn (array $t): string => $t['beginn']->format('d.m.').' '.$t['art'],
            Termine::liste(['von' => '2027-02-01', 'bis' => '2027-02-28']));
        $this->assertSame(['01.02. serie', '08.02. termin', '22.02. serie'], $titel);

        try {
            Termine::absagen($serie, CarbonImmutable::parse('2027-02-16'));
            $this->fail('Kein Termin am 16.02.');
        } catch (ValidationException $e) {
            $this->assertSame('Am 16.02.2027 gibt es keinen Termin dieser Serie.', $e->getMessage());
        }

        // Rückgängig in den Ausnahmen der Serie: der Einzeltermin wird gelöscht.
        Livewire::test(AusnahmenRelationManager::class, ['ownerRecord' => $serie, 'pageClass' => KalendereintragBearbeiten::class])
            ->assertSee('fällt aus')->assertSee('Einzeltermin am 08.02.2027')
            ->callTableAction('rueckgaengig', $serie->ausnahmen()->where('datum', '2027-02-08')->first());
        $this->assertNull(Kalendereintrag::query()->find($einzeln->id));
        $this->assertSame(['01.02.2027', '08.02.2027', '22.02.2027'], $this->tage($serie, '2027-02-01', '2027-02-28'));
    }

    public function test_seiten_terminliste_und_monatsansicht(): void
    {
        $serie = $this->eintrag(['beginn_datum' => '2027-02-01', 'serie' => true, 'serienmuster' => Serie::WOECHENTLICH]);

        Livewire::withQueryParams(['von' => '2027-02-01', 'bis' => '2027-02-28'])->test(Terminliste::class)
            ->assertSee('Gruppenstunde')->assertSee('Mo 08.02.2027')
            ->callTableAction('absagen', 'e'.$serie->id.'-20270208')
            ->assertDontSee('Mo 08.02.2027');
        $this->assertSame(1, $serie->ausnahmen()->count());

        Livewire::test(Terminliste::class)->set('data.von', '2027-03-01')->set('data.bis', '2026-03-01')
            ->assertNotified('Das Ende des Zeitraums liegt vor dem Beginn.');

        Livewire::withQueryParams(['monat' => '2027-02'])->test(Monatsansicht::class)
            ->assertSee('Februar 2027')->assertSee('Gruppenstunde')
            ->call('blaettern', 1)->assertSee('März 2027');
        $this->get('/monatsansicht')->assertOk();
        $this->get('/termine')->assertOk();
    }
}

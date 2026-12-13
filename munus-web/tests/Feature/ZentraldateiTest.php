<?php

namespace Tests\Feature;

use App\Filament\Resources\Personen\Beziehungen\FuehrungszeugnisseRelationManager;
use App\Filament\Resources\Personen\Beziehungen\QualifikationenRelationManager;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Models\Benutzer;
use App\Models\Fuehrungszeugnis;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Qualifikation;
use App\Models\Rolle;
use App\Zentraldatei\Zentraldatei;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Die Zentraldatei läuft im Test über eine eigene Verbindung zur Testdatenbank (eigene Sitzung,
 * außerhalb der Transaktion des Tests); ihre Tabellen werden vor jedem Test geleert.
 */
class ZentraldateiTest extends TestCase
{
    use RefreshDatabase;

    private const TABELLEN = ['zentral_fuehrungszeugnisse', 'zentral_qualifikationen', 'zentral_verbaende'];

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class]);
        config([
            'database.connections.zentraldatei' => config('database.connections.'.config('database.default')),
            'munus.zentraldatei.kennung' => 'EIGEN',
            'munus.zentraldatei.schluessel' => str_repeat('MusterSchluessel', 3),
        ]);
        DB::purge('zentraldatei');
        if (! Schema::connection('zentraldatei')->hasTable('zentral_verbaende')) {
            (require base_path('database/zentraldatei/2026_12_12_000001_zentraldatei_anlegen.php'))->up();
        }
        foreach (self::TABELLEN as $tabelle) {
            DB::connection('zentraldatei')->table($tabelle)->delete();
        }
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($benutzer);
    }

    protected function tearDown(): void
    {
        foreach (self::TABELLEN as $tabelle) {
            DB::connection('zentraldatei')->table($tabelle)->delete();
        }
        parent::tearDown();
    }

    private function person(string $vorname): Person
    {
        return Person::query()->where('vorname', $vorname)->firstOrFail();
    }

    private function zeugnis(Person $person, array $daten = []): Fuehrungszeugnis
    {
        return Fuehrungszeugnis::query()->create(['person_id' => $person->id, 'ausgestellt_am' => today()->subYear(),
            'eingesehen_am' => today()->subYear()->addWeek(), 'eingesehen_durch' => 'Admin Munus', 'verurteilung' => false, ...$daten]);
    }

    private function zentral(string $tabelle = 'zentral_fuehrungszeugnisse'): Collection
    {
        return DB::connection('zentraldatei')->table($tabelle)->get();
    }

    /** Ab jetzt als anderer Verband arbeiten */
    private function andererVerband(): void
    {
        config(['munus.zentraldatei.kennung' => 'ANDERER']);
    }

    public function test_melden_nur_pruefsummen_und_ohne_verurteilung(): void
    {
        $max = $this->person('Max');
        $zeugnis = $this->zeugnis($max, ['hinweistext' => 'vertraulich']);
        $zeile = $this->zentral()->sole();
        $this->assertSame(['EIGEN', $zeugnis->id], [$zeile->verband_kennung, (int) $zeile->lokale_id]);
        $this->assertSame(Zentraldatei::pruefsummen($max)['pruefsumme_voll'], $zeile->pruefsumme_voll);
        $this->assertSame(64, strlen($zeile->pruefsumme_namen));
        $inhalt = json_encode($this->zentral()->all()).json_encode($this->zentral('zentral_verbaende')->all());
        foreach (['Mustermann', 'Max', '1978', 'vertraulich', 'Admin'] as $verboten) {
            $this->assertStringNotContainsString($verboten, $inhalt);
        }

        // Verurteilung eingetragen: verschwindet aus der Zentraldatei
        $zeugnis->update(['verurteilung' => true]);
        $this->assertCount(0, $this->zentral());
        $zeugnis->update(['verurteilung' => false]);
        $this->assertCount(1, $this->zentral());
        $zeugnis->delete();
        $this->assertCount(0, $this->zentral());

        // Qualifikationen mit Klartext aus dem Katalog
        $art = (int) array_key_first(Katalogwert::auswahl(Qualifikation::KATALOG_ART));
        Qualifikation::query()->create(['person_id' => $max->id, 'art' => $art, 'gueltig_bis' => '2028-12-31']);
        $q = $this->zentral('zentral_qualifikationen')->sole();
        $this->assertSame([Katalogwert::klartext(Qualifikation::KATALOG_ART, $art), '2028-12-31'], [$q->art, $q->gueltig_bis]);

        // Namensänderung: neue Prüfsummen
        $max->update(['nachname' => 'Neumann']);
        $this->assertSame(Zentraldatei::pruefsummen($max->fresh())['pruefsumme_namen'], $this->zentral('zentral_qualifikationen')->sole()->pruefsumme_namen);
        // Person im Papierkorb: Einträge verschwinden, nach dem Wiederherstellen kommen sie zurück
        $max->delete();
        $this->assertCount(0, $this->zentral('zentral_qualifikationen'));
        $max->restore();
        $this->assertCount(1, $this->zentral('zentral_qualifikationen'));
    }

    public function test_suchen_in_stufen(): void
    {
        $max = $this->person('Max');
        $this->zeugnis($max);
        $this->zeugnis($max, ['ausgestellt_am' => today()->subYears(6)]); // abgelaufen
        $this->assertSame([], Zentraldatei::suchen($max, 'fuehrungszeugnisse'), 'eigene Einträge zählen nicht');

        $this->andererVerband();
        $treffer = Zentraldatei::suchen($max, 'fuehrungszeugnisse');
        $this->assertCount(1, $treffer);
        $this->assertSame([1, 'EIGEN'], [$treffer[0]['trefferart'], $treffer[0]['verband_kennung']]);

        // Andere Schreibweise (Groß- und Kleinschreibung, Leerzeichen) gilt gleich.
        $gleich = new Person(['vorname' => ' max ', 'nachname' => 'MUSTERMANN', 'geburtsdatum' => $max->geburtsdatum]);
        $this->assertSame(1, Zentraldatei::suchen($gleich, 'fuehrungszeugnisse')[0]['trefferart']);
        $geschwister = new Person(['vorname' => 'Moritz', 'nachname' => 'Mustermann', 'geburtsdatum' => $max->geburtsdatum]);
        $this->assertSame(2, Zentraldatei::suchen($geschwister, 'fuehrungszeugnisse')[0]['trefferart']);
        $namensvetter = new Person(['vorname' => 'Max', 'nachname' => 'Mustermann', 'geburtsdatum' => '1990-01-01']);
        $this->assertSame(3, Zentraldatei::suchen($namensvetter, 'fuehrungszeugnisse')[0]['trefferart']);
        $fremd = new Person(['vorname' => 'Max', 'nachname' => 'Beispiel', 'geburtsdatum' => $max->geburtsdatum]);
        $this->assertSame([], Zentraldatei::suchen($fremd, 'fuehrungszeugnisse'));
    }

    public function test_uebernehmen(): void
    {
        $max = $this->person('Max');
        $this->zeugnis($max);
        $art = (int) array_key_first(Katalogwert::auswahl(Qualifikation::KATALOG_ART));
        Qualifikation::query()->create(['person_id' => $max->id, 'art' => $art, 'gueltig_von' => '2025-01-01']);
        DB::connection('zentraldatei')->table('zentral_verbaende')->update(['name' => 'Musterjugendverband e.V.']);
        // Die Einträge des ersten Verbands „gehören“ jetzt einer anderen Datenbank.
        Fuehrungszeugnis::query()->delete();
        Qualifikation::query()->delete();
        DB::connection('zentraldatei')->table('zentral_fuehrungszeugnisse')->update(['verband_kennung' => 'ANDERER']);
        DB::connection('zentraldatei')->table('zentral_qualifikationen')->update(['verband_kennung' => 'ANDERER']);
        DB::connection('zentraldatei')->table('zentral_verbaende')->update(['kennung' => 'ANDERER']);

        $parameter = ['ownerRecord' => $max, 'pageClass' => PersonBearbeiten::class];
        $eintrag = $this->zentral()->sole();
        Livewire::test(FuehrungszeugnisseRelationManager::class, $parameter)
            ->assertActionVisible(TestAction::make('zentraldatei')->table())
            ->callAction(TestAction::make('zentraldatei')->table(), ['eintrag' => $eintrag->id])
            ->assertHasNoActionErrors();
        $zeugnis = $max->fuehrungszeugnisse()->sole();
        $this->assertSame(['Musterjugendverband e.V.', 'Musterjugendverband e.V.', 'gueltig'],
            [$zeugnis->aus_zentraldatei, $zeugnis->eingesehen_durch, $zeugnis->stand()]);
        // Übernommenes wird nicht wieder gemeldet.
        $this->assertCount(1, $this->zentral());

        $q = $this->zentral('zentral_qualifikationen')->sole();
        $max->update(['reiter' => ['qualifikationen']]); // Reiter einblenden (er ist leer)
        Livewire::test(QualifikationenRelationManager::class, $parameter)
            ->callAction(TestAction::make('zentraldatei')->table(), ['eintrag' => $q->id, 'art' => $art])
            ->assertHasNoActionErrors();
        $this->assertSame([$art, '2025-01-01', 'Musterjugendverband e.V.'],
            [$max->qualifikationen()->sole()->art, $max->qualifikationen()->sole()->gueltig_von->toDateString(), $max->qualifikationen()->sole()->aus_zentraldatei]);
        $this->assertSame($art, Zentraldatei::katalogwert(Qualifikation::KATALOG_ART, $q->art));
        $this->assertCount(1, $this->zentral('zentral_qualifikationen'));
    }

    public function test_abgleich_und_abgeschaltet(): void
    {
        $max = $this->person('Max');
        $zeugnis = $this->zeugnis($max);
        DB::connection('zentraldatei')->table('zentral_fuehrungszeugnisse')->insert(['verband_kennung' => 'EIGEN', 'lokale_id' => 999999,
            'pruefsumme_namen' => str_repeat('a', 64), 'ausgestellt_am' => '2026-01-01']);
        DB::connection('zentraldatei')->table('zentral_fuehrungszeugnisse')->insert(['verband_kennung' => 'ANDERER', 'lokale_id' => 999999,
            'pruefsumme_namen' => str_repeat('b', 64), 'ausgestellt_am' => '2026-01-01']);
        Fuehrungszeugnis::query()->whereKey($zeugnis->id)->update(['ausgestellt_am' => '2026-02-02']); // ohne Ereignis

        $this->artisan('munus:zentraldatei')->expectsOutputToContain('Gemeldet: 1 Führungszeugnisse, 0 Qualifikationen; entfernt: 1.')->assertSuccessful();
        $this->assertSame(['ANDERER', 'EIGEN'], $this->zentral()->pluck('verband_kennung')->sort()->values()->all());
        $this->assertSame('2026-02-02', $this->zentral()->firstWhere('verband_kennung', 'EIGEN')->ausgestellt_am);

        // Ohne Einrichtung: keine Aktion, keine Meldung, kein Fehler
        config(['munus.zentraldatei.kennung' => null]);
        $this->assertFalse(Zentraldatei::eingerichtet());
        $this->zeugnis($this->person('Erika'));
        $this->assertCount(2, $this->zentral());
        Livewire::test(FuehrungszeugnisseRelationManager::class, ['ownerRecord' => $max, 'pageClass' => PersonBearbeiten::class])
            ->assertActionHidden(TestAction::make('zentraldatei')->table());
        $this->artisan('munus:zentraldatei')->expectsOutputToContain('nicht eingerichtet')->assertSuccessful();
    }

    public function test_musterverband(): void
    {
        $person = Person::query()->whereNotNull('geburtsdatum')->whereDoesntHave('fuehrungszeugnisse')->orderBy('id')->firstOrFail();
        $this->artisan('munus:zentraldatei --musterverband')->expectsOutputToContain('Musterverband Süd:')->assertSuccessful();
        $this->artisan('munus:zentraldatei --musterverband')->assertSuccessful();

        $treffer = Zentraldatei::suchen($person, 'fuehrungszeugnisse');
        $this->assertCount(1, $treffer);
        $this->assertSame('Musterverband Süd e.V.', $treffer[0]['verband']);
        $this->assertSame(1, $treffer[0]['trefferart']);
        $this->assertCount(1, Zentraldatei::suchen($person, 'qualifikationen'));

        $this->app['env'] = 'production';
        $this->artisan('munus:zentraldatei --musterverband')->expectsOutputToContain('nur in Test- und Musterumgebungen')->assertFailed();
    }
}

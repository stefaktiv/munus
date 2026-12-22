<?php

namespace Tests\Feature;

use App\Filament\Pages\Kalenderimport;
use App\Filament\Pages\Terminliste;
use App\Kalender\Export;
use App\Kalender\Import;
use App\Kalender\Serie;
use App\Models\Benutzer;
use App\Models\Emailadresse;
use App\Models\Kalendereintrag;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Rolle;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use RuntimeException;
use Tests\TestCase;

class KalenderImportTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($benutzer);
    }

    private function datei(string $name, string $inhalt): string
    {
        $pfad = sys_get_temp_dir().'/'.uniqid('kalender-').'-'.$name;
        file_put_contents($pfad, $inhalt);

        return $pfad;
    }

    private const ICS = <<<'ICS'
BEGIN:VCALENDAR
VERSION:2.0
PRODID:-//Muster//DE
BEGIN:VEVENT
UID:einzeln-1@example.org
DTSTART;TZID=Europe/Berlin:20270304T190000
DTEND;TZID=Europe/Berlin:20270304T213000
SUMMARY:Vorstandssitzung
LOCATION:Gemeindehaus
DESCRIPTION:Mit Haushalt\nund Wahlen
CATEGORIES:Ehrenamt,Rot
ATTENDEE;CN=Max:mailto:MAX@example.org
ATTENDEE;CN=Geteilt:mailto:familie@example.org
END:VEVENT
BEGIN:VEVENT
UID:ganztags-1@example.org
DTSTART;VALUE=DATE:20270320
DTEND;VALUE=DATE:20270322
SUMMARY:Wochenende
CATEGORIES:Sport
END:VEVENT
BEGIN:VEVENT
UID:serie-1@example.org
DTSTART:20270301T180000Z
DTEND:20270301T193000Z
RRULE:FREQ=WEEKLY;INTERVAL=1;BYDAY=MO;COUNT=6
EXDATE:20270315T180000Z
SUMMARY:Gruppenstunde
END:VEVENT
BEGIN:VEVENT
UID:serie-1@example.org
RECURRENCE-ID:20270322T180000Z
DTSTART:20270323T180000Z
DTEND:20270323T193000Z
SUMMARY:Gruppenstunde (verschoben)
END:VEVENT
BEGIN:VEVENT
UID:serie-1@example.org
RECURRENCE-ID:20270329T180000Z
STATUS:CANCELLED
DTSTART:20270329T180000Z
SUMMARY:Gruppenstunde
END:VEVENT
BEGIN:VEVENT
UID:sonder-1@example.org
DTSTART;VALUE=DATE:20270312
RRULE:FREQ=MONTHLY;BYDAY=-2FR
SUMMARY:Stammtisch
END:VEVENT
END:VCALENDAR
ICS;

    public function test_regeln_aus_ics(): void
    {
        $beginn = CarbonImmutable::parse('2027-03-01');
        $this->assertSame(Serie::WOECHENTLICH, Import::serie('FREQ=WEEKLY;BYDAY=MO,TH;INTERVAL=2', $beginn)[0]['serienmuster']);
        $this->assertSame(18, Import::serie('FREQ=WEEKLY;BYDAY=MO,TH', $beginn)[0]['serie_wochentage']);
        $this->assertSame(['serie_intervall' => 1, 'serie_anzahl' => null, 'serie_ende' => null, 'serienmuster' => Serie::MONATLICH_WOCHENTAG,
            'serie_wochentage' => 32, 'serie_instanz' => 5, 'serie_tag' => null, 'serie_monat' => null],
            Import::serie('FREQ=MONTHLY;BYDAY=FR;BYSETPOS=-1', $beginn)[0]);
        $this->assertSame(['serie_intervall' => 1, 'serie_anzahl' => null, 'serie_ende' => '2028-12-31', 'serienmuster' => Serie::JAEHRLICH_WOCHENTAG,
            'serie_wochentage' => 1, 'serie_instanz' => 2, 'serie_tag' => null, 'serie_monat' => 5],
            Import::serie('FREQ=YEARLY;BYMONTH=5;BYDAY=2SU;UNTIL=20281231', $beginn)[0]);
        $this->assertSame(Serie::WOECHENTLICH, Import::serie('FREQ=DAILY;BYDAY=MO,TU,WE,TH,FR', $beginn)[0]['serienmuster']);
        $this->assertSame([null, 'Regel mit BYHOUR'], Import::serie('FREQ=DAILY;BYHOUR=9', $beginn));
        $this->assertSame([null, 'Wiederholung am -2. Wochentag'], Import::serie('FREQ=MONTHLY;BYDAY=-2FR', $beginn));
    }

    public function test_ics_import_mit_serie_ausnahmen_teilnehmern_und_typen(): void
    {
        $max = Person::query()->create(['nachname' => 'Mustermann', 'vorname' => 'Max']);
        $max->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'max@example.org']));
        $familie = Emailadresse::query()->create(['adresse' => 'familie@example.org']);
        foreach (['Erika', 'Moritz'] as $vorname) {
            Person::query()->create(['nachname' => 'Mustermann', 'vorname' => $vorname])->emailadressen()->attach($familie);
        }
        $pfad = $this->datei('kalender.ics', str_replace("\n", "\r\n", self::ICS));

        $termine = Import::pruefen($pfad, 'kalender.ics');
        $this->assertCount(5, $termine);
        $this->assertSame(['Sport'], Import::fehlendeTypen($termine));
        $ergebnis = Import::importieren($termine, 'kalender.ics', true);
        $this->assertSame(['angelegt' => 5, 'vorhanden' => 0, 'verknuepfungen' => 1, 'ausnahmen' => 3, 'typen' => ['Sport']], $ergebnis);

        $sitzung = Kalendereintrag::query()->where('uid', 'einzeln-1@example.org')->sole();
        $this->assertSame(['2027-03-04', '19:00:00', '21:30:00', 'Gemeindehaus', "Mit Haushalt\nund Wahlen", 50],
            [$sitzung->beginn_datum->toDateString(), $sitzung->beginn_zeit, $sitzung->ende_zeit, $sitzung->ort, $sitzung->beschreibung, $sitzung->typ]);
        $this->assertSame([$max->id], $sitzung->personen()->pluck('personen.id')->all(), 'Gemeinsame E-Mail-Adressen ordnen nicht zu');

        $wochenende = Kalendereintrag::query()->where('titel', 'Wochenende')->sole();
        $this->assertTrue($wochenende->ganztaegig);
        $this->assertSame('2027-03-21', $wochenende->ende_datum->toDateString());
        $this->assertSame('Sport', Katalogwert::klartext(Kalendereintrag::KATALOG_TYP, $wochenende->typ));

        $serie = Kalendereintrag::query()->where('uid', 'serie-1@example.org')->sole();
        $this->assertSame('wöchentlich am Mo, ab 01.03.2027, 6 Termine', $serie->serieText());
        $this->assertSame('19:00:00', $serie->beginn_zeit, 'UTC in Ortszeit umgerechnet');
        $tage = array_map(fn (array $t): string => $t['beginn']->format('d.m.'), $serie->termine(CarbonImmutable::parse('2027-03-01'), CarbonImmutable::parse('2027-04-30')));
        $this->assertSame(['01.03.', '08.03.', '05.04.'], $tage);
        $verschoben = Kalendereintrag::query()->where('titel', 'Gruppenstunde (verschoben)')->sole();
        $this->assertSame($verschoben->id, $serie->ausnahmen()->where('datum', '2027-03-22')->value('ersatz_id'));

        $stammtisch = Kalendereintrag::query()->where('titel', 'Stammtisch')->sole();
        $this->assertFalse($stammtisch->serie);

        // Ein zweiter Import überspringt alles.
        $wieder = Import::pruefen($pfad, 'kalender.ics');
        $this->assertSame([true, true, true, true, true], array_column($wieder, 'vorhanden'));
    }

    public function test_excel_import_wie_in_munus1(): void
    {
        $max = Person::query()->create(['nachname' => 'Mustermann', 'vorname' => 'Max']);
        $fehlerhaft = "Datum;Wochentag;Typ;Personen;Titel;Beschreibung\r\n04.01.2027;Montag;Feier;{$max->id};Neujahrsempfang;\r\n"
            ."32.01.2027;;;;Falsch;\r\n05.01.2027;;;abc, 999999;;\r\n";
        $termine = Import::pruefen($this->datei('liste.csv', $fehlerhaft), 'liste.csv');
        $this->assertSame([[], ['kein gültiges Datum (32.01.2027)'],
            ['kein Titel und keine Beschreibung', 'Person „abc“ ist keine ID (bitte die ID der Person eintragen)', 'Person mit der ID 999999 gibt es nicht']],
            array_column($termine, 'fehler'));
        try {
            Import::importieren($termine, 'liste.csv', true);
            $this->fail('Mit Fehlern wird nichts eingelesen.');
        } catch (RuntimeException $e) {
            $this->assertSame('Die Datei enthält 2 fehlerhafte Termine. Es wurde nichts eingelesen.', $e->getMessage());
        }
        $this->assertSame(0, Kalendereintrag::query()->count());

        $lang = str_repeat('Sehr langer Titel ', 8);
        $richtig = "Termine\r\n04.01.2027;Montag;Feier;{$max->id};Neujahrsempfang;\r\n06.01.2027;;Ausflug;;;Nur Beschreibung\r\n07.01.2027;;;;{$lang};\r\n";
        $termine = Import::pruefen($this->datei('liste.csv', $richtig), 'liste.csv', ['person_id' => $max->id]);
        $this->assertSame(['Ausflug'], Import::fehlendeTypen($termine));
        $ergebnis = Import::importieren($termine, 'liste.csv', false);
        $this->assertSame(3, $ergebnis['angelegt']);
        $this->assertSame([], $ergebnis['typen']);

        $empfang = Kalendereintrag::query()->where('titel', 'Neujahrsempfang')->sole();
        $this->assertTrue($empfang->ganztaegig);
        $this->assertSame(60, $empfang->typ);
        $this->assertSame([$max->id], $empfang->personen()->pluck('personen.id')->all());
        $ausflug = Kalendereintrag::query()->where('titel', 'Nur Beschreibung')->sole();
        $this->assertNull($ausflug->typ);
        $this->assertNull($ausflug->beschreibung);
        $langer = Kalendereintrag::query()->whereDate('beginn_datum', '2027-01-07')->sole();
        $this->assertSame(100, mb_strlen($langer->titel));
        $this->assertSame(trim($lang), trim((string) $langer->beschreibung));

        $wieder = Import::pruefen($this->datei('liste.csv', $richtig), 'liste.csv');
        $this->assertSame([true, true, true], array_column($wieder, 'vorhanden'));
    }

    public function test_export_und_wieder_einlesen(): void
    {
        $serie = Kalendereintrag::query()->create(['titel' => 'Gruppenstunde', 'typ' => 50, 'ort' => 'Gemeindehaus', 'beginn_datum' => '2027-03-01',
            'beginn_zeit' => '18:00', 'ende_zeit' => '19:30', 'serie' => true, 'serienmuster' => Serie::MONATLICH_WOCHENTAG,
            'serie_wochentage' => 2, 'serie_instanz' => 5, 'serie_ende' => '2027-12-31']);
        $serie->ausnahmen()->create(['datum' => '2027-05-31']);
        Kalendereintrag::query()->create(['titel' => 'Sommerfest', 'beginn_datum' => '2027-07-03', 'ende_datum' => '2027-07-04', 'ganztaegig' => true]);

        $ics = Export::ics(Kalendereintrag::query()->orderBy('id')->get());
        $this->assertStringContainsString('RRULE:FREQ=MONTHLY;BYDAY=-1MO;UNTIL=20271231T235959', $ics);
        $this->assertStringContainsString('DTSTART:20270301T180000', $ics);
        $this->assertStringContainsString('EXDATE:20270531T180000', $ics);
        $this->assertStringContainsString("DTSTART;VALUE=DATE:20270703\r\nDTEND;VALUE=DATE:20270705", $ics);
        $this->assertStringContainsString('CATEGORIES:Ehrenamt', $ics);

        $vorher = $serie->serieText();
        Kalendereintrag::query()->delete();
        Import::importieren(Import::pruefen($this->datei('termine.ics', $ics), 'termine.ics'), 'termine.ics', true);
        $neu = Kalendereintrag::query()->where('titel', 'Gruppenstunde')->sole();
        $this->assertSame($vorher, $neu->serieText());
        $this->assertSame(['18:00:00', '19:30:00', 50, 'Gemeindehaus'], [$neu->beginn_zeit, $neu->ende_zeit, $neu->typ, $neu->ort]);
        $this->assertSame(['2027-05-31'], $neu->ausnahmen->map(fn ($a) => $a->datum->toDateString())->all());
        $this->assertSame('2027-07-04', Kalendereintrag::query()->where('titel', 'Sommerfest')->sole()->ende_datum->toDateString());
    }

    public function test_seiten_einlesen_und_herunterladen(): void
    {
        Storage::fake('local');
        $this->get(Kalenderimport::getUrl())->assertOk();
        $datei = UploadedFile::fake()->createWithContent('kalender.ics', str_replace("\n", "\r\n", self::ICS));
        Livewire::test(Kalenderimport::class)
            ->fillForm(['upload' => $datei])
            ->assertSee('Sport')->assertSee('wird eingelesen')->assertSee('Serie nicht übernommen')
            ->fillForm(['typen' => 'ohne'])
            ->call('importieren')
            ->assertSet('datei', null)
            ->assertSee('5 Termine eingelesen.');
        $this->assertNull(Kalendereintrag::query()->where('titel', 'Wochenende')->value('typ'));
        $this->assertSame([], Storage::disk('local')->allFiles(Kalenderimport::ORDNER));

        Livewire::withQueryParams(['von' => '2027-03-01', 'bis' => '2027-03-31'])->test(Terminliste::class)
            ->callAction('ics')->assertFileDownloaded('termine.ics');

        $nurLesen = Benutzer::factory()->create();
        $this->flushSession();
        $this->actingAs($nurLesen)->get(Kalenderimport::getUrl())->assertForbidden();
    }
}

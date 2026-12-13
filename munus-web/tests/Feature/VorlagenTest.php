<?php

namespace Tests\Feature;

use App\Filament\Resources\Buchungen\Seiten\BuchungenVerwalten;
use App\Filament\Resources\Freizeiten\Seiten\FreizeitBearbeiten;
use App\Filament\Resources\Personen\Seiten\PersonBearbeiten;
use App\Filament\Resources\Wordvorlagen\Seiten\WordvorlagenVerwalten;
use App\Filament\Verknuepfungen\AnmeldungenRelationManager;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungskonto;
use App\Models\Einstellung;
use App\Models\Freizeit;
use App\Models\Konto;
use App\Models\Person;
use App\Models\Rolle;
use App\Models\Verband;
use App\Models\Wordvorlage;
use App\Versand\Druck;
use App\Vorlagen\Belegaufkleber;
use App\Vorlagen\Fahrtkostenabrechnung;
use App\Vorlagen\Formbrief;
use App\Vorlagen\Platzhalter;
use App\Vorlagen\Worddokument;
use Database\Seeders\MusterBuchhaltungSeeder;
use Database\Seeders\MusterPersonenSeeder;
use Database\Seeders\MusterStammdatenSeeder;
use Filament\Actions\Testing\TestAction;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Storage;
use InvalidArgumentException;
use Livewire\Livewire;
use PhpOffice\PhpWord\IOFactory;
use PhpOffice\PhpWord\PhpWord;
use Tests\TestCase;
use ZipArchive;

class VorlagenTest extends TestCase
{
    use RefreshDatabase;

    private Benutzer $benutzer;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-12 10:00:00');
        Storage::fake('local');
        $this->seed([MusterStammdatenSeeder::class, MusterPersonenSeeder::class, MusterBuchhaltungSeeder::class]);
        $verband = Verband::query()->create(['name' => 'Musterjugendverband e.V.']);
        Einstellung::setzen(Druck::EINSTELLUNG_ABSENDER, $verband->id);
        $verband->konten()->attach(Konto::query()->create(['inhaber' => 'Musterjugendverband e.V.', 'iban' => 'DE89370400440532013000', 'bank' => 'Musterbank']));
        $this->benutzer = Benutzer::factory()->create(['vorname' => 'Admin', 'nachname' => 'Munus', 'funktion' => 'Geschäftsführung']);
        $this->benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->firstOrFail());
        $this->actingAs($this->benutzer);
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    /** Kleine Wordvorlage mit den angegebenen Zeilen */
    private function docx(array $zeilen): string
    {
        $word = new PhpWord;
        $abschnitt = $word->addSection();
        foreach ($zeilen as $zeile) {
            $abschnitt->addText($zeile);
        }
        $datei = tempnam(sys_get_temp_dir(), 'test-docx-');
        IOFactory::createWriter($word, 'Word2007')->save($datei);
        $inhalt = (string) file_get_contents($datei);
        unlink($datei);

        return $inhalt;
    }

    /** Text des Hauptdokuments eines DOCX */
    private function text(string $docx): string
    {
        $datei = tempnam(sys_get_temp_dir(), 'test-docx-');
        file_put_contents($datei, $docx);
        $zip = new ZipArchive;
        $zip->open($datei);
        $xml = (string) $zip->getFromName('word/document.xml');
        $zip->close();
        unlink($datei);

        return html_entity_decode(strip_tags(str_replace(['<w:br/>', '</w:p>'], ["\n", "\n"], $xml)), ENT_QUOTES | ENT_XML1);
    }

    private function vorlage(string $art, array $zeilen, ?int $freizeitId = null): Wordvorlage
    {
        Storage::disk('local')->put('wordvorlagen/'.$art.'.docx', $this->docx($zeilen));

        return Wordvorlage::query()->create(['art' => $art, 'bezeichnung' => $art === 'person' ? 'Offizielles Schreiben' : 'Freizeitticket',
            'freizeit_id' => $freizeitId, 'datei' => 'wordvorlagen/'.$art.'.docx', 'dateiname' => $art.'.docx']);
    }

    public function test_wordvorlage_ausfuellen(): void
    {
        $max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $vorlage = $this->vorlage('person', ['${Anschrift}', '${Anrede}, Deine IBAN: ${IBAN} (${Bank})', 'Gruß ${Benutzer}, ${Funktion} & ${Unbekannt}']);
        $this->assertSame(['Anschrift', 'Anrede', 'IBAN', 'Bank', 'Benutzer', 'Funktion', 'Unbekannt'], Worddokument::platzhalter((string) $vorlage->inhalt()));

        $text = $this->text(Worddokument::fuellen($vorlage, Platzhalter::person($max, $this->benutzer)));
        $this->assertStringContainsString("Max Mustermann\nMusterstraße 1\n77777 Musterstadt", $text);
        $this->assertStringContainsString('Lieber Max, Deine IBAN: DE02 1203 0000 0000 2020 51 (Musterbank)', $text);
        $this->assertStringContainsString('Gruß Admin Munus, Geschäftsführung & ', $text);
        $this->assertStringNotContainsString('${', $text);

        $this->expectException(InvalidArgumentException::class);
        Worddokument::aus('kein Word-Dokument', []);
    }

    public function test_wordvorlagen_verwalten(): void
    {
        $datei = UploadedFile::fake()->createWithContent('schreiben.docx', $this->docx(['${Name}']));
        Livewire::test(WordvorlagenVerwalten::class)
            ->callAction('create', ['bezeichnung' => 'Offizielles Schreiben', 'art' => 'person', 'datei' => $datei])
            ->assertHasNoActionErrors();
        $vorlage = Wordvorlage::query()->firstOrFail();
        $this->assertSame(['schreiben.docx', 'person'], [$vorlage->dateiname, $vorlage->art]);
        $this->assertGreaterThan(0, $vorlage->groesse);
        Livewire::test(WordvorlagenVerwalten::class)->assertSee('Offizielles Schreiben')->assertSee('Name');

        $kaputt = UploadedFile::fake()->createWithContent('kaputt.docx', 'kein Word');
        Livewire::test(WordvorlagenVerwalten::class)
            ->callAction('create', ['bezeichnung' => 'Kaputt', 'art' => 'person', 'datei' => $kaputt])
            ->assertHasActionErrors(['datei']);

        $mitarbeiter = Benutzer::factory()->create();
        $mitarbeiter->rollen()->attach(Rolle::query()->where('kuerzel', 'mitarbeiter')->firstOrFail());
        $this->actingAs($mitarbeiter);
        $this->get('/wordvorlagen')->assertForbidden();
    }

    public function test_schreiben_an_person(): void
    {
        $max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $this->assertStringStartsWith('%PDF', Formbrief::pdf($max, $this->benutzer,
            ['betreff' => 'Einladung', 'anrede' => 'Lieber Max,', 'text' => "Erster Absatz.\n\nZweiter Absatz.", 'betrag' => '25', 'zweck' => 'Beitrag']));
        $this->assertStringStartsWith('%PDF', Fahrtkostenabrechnung::pdf($max, 'Vorbereitungstreffen'));

        Livewire::test(PersonBearbeiten::class, ['record' => $max->getRouteKey()])
            ->assertActionHidden('wordvorlage')
            ->callAction('formbrief', ['betreff' => 'Einladung zum Treffen', 'anrede' => 'Lieber Max,', 'text' => 'Hallo', 'gruss' => 'Viele Grüße'])
            ->assertHasNoActionErrors()->assertFileDownloaded('einladung-zum-treffen-max-mustermann.pdf');
        Livewire::test(PersonBearbeiten::class, ['record' => $max->getRouteKey()])
            ->callAction('fahrtkosten', ['anlass' => 'Treffen', 'kilometersatz' => '0.30'])
            ->assertHasNoActionErrors()->assertFileDownloaded('fahrtkostenabrechnung-max-mustermann.pdf');

        $vorlage = $this->vorlage('person', ['${Betreff}', '${Text}']);
        Livewire::test(PersonBearbeiten::class, ['record' => $max->getRouteKey()])
            ->assertActionVisible('wordvorlage')
            ->callAction('formbrief', ['betreff' => 'Einladung', 'anrede' => 'Lieber Max,', 'text' => 'Hallo', 'wordvorlage' => $vorlage->id])
            ->assertHasNoActionErrors()->assertFileDownloaded('offizielles-schreiben-max-mustermann.docx');
    }

    public function test_wordvorlage_zu_anmeldungen(): void
    {
        $freizeit = Freizeit::query()->create(['titel' => 'Sommerfreizeit', 'titel_geschlecht' => 'die', 'art' => 1000, 'ort' => 'Musterstadt',
            'beginn' => '2027-07-01 10:00', 'ende' => '2027-07-10 16:00', 'preis' => 290]);
        $andere = Freizeit::query()->create(['titel' => 'Zeltlager', 'art' => 1000, 'beginn' => '2027-08-01 10:00', 'ende' => '2027-08-05 16:00']);
        $max = Anmeldung::query()->create(['freizeit_id' => $freizeit->id, 'person_id' => Person::query()->where('vorname', 'Max')->value('id'), 'angemeldet_am' => '2026-11-20']);
        $paul = Anmeldung::query()->create(['freizeit_id' => $freizeit->id, 'person_id' => Person::query()->where('vorname', 'Paul')->value('id'), 'angemeldet_am' => '2026-11-21']);
        Buchung::query()->create(['datum' => '2026-12-01', 'betrag' => 100, 'buchungsart_id' => Buchungsart::TEILNEHMERGEBUEHREN_GELDEINGANG, 'anmeldung_id' => $max->id]);

        $text = $this->text(Worddokument::fuellen($this->vorlage('anmeldung', ['${Name}: ${Freizeit} (${Zeitraum}) in ${Ort}, Nr. ${Anmeldenummer}', 'Bezahlt ${Bezahlt}, offen ${Noch offen}']),
            Platzhalter::anmeldung($max->fresh(), $this->benutzer)));
        $this->assertStringContainsString('Max Mustermann: Sommerfreizeit (01.07.–10.07.2027) in Musterstadt, Nr. '.$max->id, $text);
        $this->assertStringContainsString('Bezahlt 100,00 €, offen 190,00 €, fällig bis 11.06.2027', $text);

        // Vorlagen einer anderen Freizeit stehen nicht zur Auswahl.
        $nurAndere = Wordvorlage::query()->create(['art' => 'anmeldung', 'bezeichnung' => 'Zeltlagerticket', 'freizeit_id' => $andere->id,
            'datei' => 'wordvorlagen/anmeldung.docx', 'dateiname' => 'ticket.docx']);
        $this->assertSame(['Freizeitticket'], array_values(Wordvorlage::auswahl('anmeldung', $freizeit->id)));
        $this->assertArrayHasKey($nurAndere->id, Wordvorlage::auswahl('anmeldung', $andere->id));
        $this->assertNull(Wordvorlage::query()->create(['art' => 'person', 'bezeichnung' => 'X', 'freizeit_id' => $freizeit->id,
            'datei' => 'wordvorlagen/person.docx', 'dateiname' => 'x.docx'])->freizeit_id);

        $vorlage = Wordvorlage::query()->where('bezeichnung', 'Freizeitticket')->firstOrFail();
        Livewire::test(AnmeldungenRelationManager::class, ['ownerRecord' => $freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->selectTableRecords([$max->id, $paul->id])
            ->callAction(TestAction::make('wordvorlage')->table()->bulk(), ['vorlage' => $vorlage->id])
            ->assertHasNoActionErrors()->assertFileDownloaded('freizeitticket-2-anmeldungen.zip');
        Livewire::test(AnmeldungenRelationManager::class, ['ownerRecord' => $freizeit, 'pageClass' => FreizeitBearbeiten::class])
            ->selectTableRecords([$paul->id])
            ->callAction(TestAction::make('wordvorlage')->table()->bulk(), ['vorlage' => $vorlage->id])
            ->assertHasNoActionErrors()->assertFileDownloaded('freizeitticket-paul-mustermann-'.$paul->id.'.docx');
    }

    public function test_belegaufkleber(): void
    {
        $buchungen = collect([
            Buchung::query()->create(['datum' => '2026-12-01', 'betrag' => 12.5, 'buchungsart_id' => Buchungsart::query()->value('id'),
                'buchungskonto_id' => Buchungskonto::query()->value('id'), 'text' => 'Briefmarken']),
            Buchung::query()->create(['datum' => '2026-12-02', 'betrag' => 7, 'buchungsart_id' => Buchungsart::query()->value('id'),
                'buchungskonto_id' => Buchungskonto::query()->value('id'), 'text' => 'Kopien']),
        ]);
        $pdf = Belegaufkleber::pdf($buchungen);
        $this->assertStringStartsWith('%PDF', $pdf);
        $this->assertSame(2, preg_match_all('#/Type\s*/Page[^s]#', $pdf));

        Livewire::test(BuchungenVerwalten::class)
            ->callAction(TestAction::make('belegaufkleber')->table($buchungen[0]))
            ->assertFileDownloaded('belegaufkleber-'.$buchungen[0]->id.'.pdf');
        Livewire::test(BuchungenVerwalten::class)
            ->selectTableRecords($buchungen->pluck('id')->all())
            ->callAction(TestAction::make('belegaufkleber')->table()->bulk())
            ->assertFileDownloaded('belegaufkleber-2-buchungen.pdf');
    }
}

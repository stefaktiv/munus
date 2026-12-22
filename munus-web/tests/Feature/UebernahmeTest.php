<?php

namespace Tests\Feature;

use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Einstellung;
use App\Models\Freizeit;
use App\Models\Fuehrungszeugnis;
use App\Models\Gemeinde;
use App\Models\Jugendring;
use App\Models\Katalogwert;
use App\Models\Konto;
use App\Models\Person;
use App\Models\Qualifikation;
use App\Models\Ressource;
use App\Models\Verband;
use App\Uebernahme\SqlSkript;
use App\Uebernahme\Uebernahme;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class UebernahmeTest extends TestCase
{
    use RefreshDatabase;

    private const ORDNER = __DIR__.'/../Fixtures/uebernahme';

    public function test_skript_leser_versteht_ssms_format(): void
    {
        $skript = new SqlSkript("INSERT [dbo].[T] ([a], [b], [c], [d], [e]) VALUES (1, N'x''y' + NCHAR(13) + NCHAR(10) + N'z', NULL, CAST(N'2020-01-31T00:00:00.000' AS DateTime), 0x00FF), (2, 'ä', -1, 1.5, CONVERT(date, GETDATE())), (3, CAST(250.00 AS Decimal(10, 2)), CAST(-5.5000 AS Money), CAST(7 AS Decimal(10, 0)), CAST(N'18:30:00' AS Time))");
        $zeilen = iterator_to_array($skript->zeilen(), false);

        $this->assertSame(['T', ['a' => 1, 'b' => "x'y\r\nz", 'c' => null, 'd' => '2020-01-31T00:00:00.000', 'e' => null]], $zeilen[0]);
        $this->assertSame(['a' => 2, 'b' => 'ä', 'c' => -1, 'd' => 1.5, 'e' => SqlSkript::JETZT], $zeilen[1][1]);
        $this->assertSame(['a' => 3, 'b' => 250.0, 'c' => -5.5, 'd' => 7, 'e' => '18:30:00'], $zeilen[2][1]);
    }

    public function test_skript_leser_erkennt_utf16(): void
    {
        $utf16 = "\xFF\xFE".mb_convert_encoding("INSERT [dbo].[T] ([a]) VALUES (N'Ölmühle')", 'UTF-16LE', 'UTF-8');

        $this->assertSame('Ölmühle', iterator_to_array((new SqlSkript($utf16))->zeilen(), false)[0][1]['a']);
    }

    public function test_uebernahme_der_freizeiten(): void
    {
        $uebernahme = new Uebernahme;
        $uebernahme->ordnerLesen(self::ORDNER);
        $bericht = $uebernahme->ausfuehren();
        $abgewiesen = implode("\n", $bericht->abgewiesen);
        $hinweise = implode("\n", $bericht->hinweise);

        // Freizeiten mit Preisen, Katalogzuordnung des Landes und Bearbeitern
        $sommer = Freizeit::query()->findOrFail(7);
        $this->assertSame(['Sommerfreizeit', 'am See', 1000, 1], [$sommer->titel, $sommer->titel_zusatz, $sommer->art, $sommer->verband_id]);
        $this->assertSame('2027-07-26 10:00', $sommer->beginn->format('Y-m-d H:i'));
        $this->assertSame(['250.00', '50.00', '230.00'], [(string) $sommer->preis, (string) $sommer->anzahlung, (string) $sommer->fruehbucherpreis]);
        $this->assertSame('2027-03-31', $sommer->fruehbucherrabatt_bis->toDateString());
        $this->assertSame(['Max Mustermann', 'inklusive Busfahrt', 2], [$sommer->leitung, $sommer->preis_hinweis, $sommer->veroeffentlichung]);
        $this->assertTrue($sommer->fuehrungszeugnis_erforderlich);
        $this->assertSame('Deutschland', Katalogwert::klartext(10, $sommer->land));
        $this->assertSame([1, 2], [$sommer->angelegt_von, $sommer->geaendert_von]);
        $this->assertSame([2], $sommer->weitereVeranstalter()->pluck('verbaende.id')->all());
        $schulung = Freizeit::query()->findOrFail(8);
        $this->assertNull($schulung->verband_id);
        $this->assertNull($schulung->fuehrungszeugnis_erforderlich); // noch offen
        $this->assertStringContainsString('Freizeiten ID 8: VER_ID 99 nicht vorhanden, leer gelassen', $hinweise);
        $this->assertStringContainsString('Freizeiten ID 9: kein Titel', $abgewiesen);
        $this->assertStringContainsString('FZVER ID 2: doppelte Zuordnung', $abgewiesen);
        $this->assertStringContainsString('FZVER ID 3: FZ_ID 9 nicht vorhanden', $abgewiesen);

        // Anmeldungen: Ja/Nein-Felder werden Aufgaben, Datum und Zeit ein Feld
        $max = Anmeldung::query()->findOrFail(1);
        $this->assertSame([10, 40], $max->aufgaben);
        $this->assertSame([300, '2027-01-15 18:30'], [$max->status, $max->angemeldet_am->format('Y-m-d H:i')]);
        $this->assertTrue($max->anwesend);
        $erika = Anmeldung::query()->findOrFail(2);
        $this->assertTrue($erika->warteliste && $erika->elternbestaetigung);
        $this->assertSame(['vegetarisch', 3], [$erika->hinweistext, $erika->aufmerksam]);
        $this->assertNull($erika->aufgaben);
        $this->assertStringContainsString('PersFZ ID 4: Person bei dieser Freizeit doppelt angemeldet', $abgewiesen);
        $this->assertStringContainsString('PersFZ ID 5: Pers_ID 999 nicht vorhanden', $abgewiesen);
        // Keine IP-Adresse, keine Bestätigungslinks, keine Optionsfelder der Onlinekomponente
        $this->assertSame([], array_intersect(['anmelde_ip', 'link_zc', 'optionsfeld_1_titel'], array_keys($max->getAttributes())));

        // Optionen, Gruppen und Auswahl
        $gruppe = Ressource::query()->findOrFail(1);
        $this->assertSame([Ressource::KATEGORIE_GRUPPE, 100, 10, 12], [$gruppe->kategorie, $gruppe->person_id, $gruppe->gemeinde_id, $gruppe->max_gesamt]);
        $this->assertSame([1, '5.00'], [Ressource::query()->findOrFail(2)->freizeitoption_id, (string) Ressource::query()->findOrFail(2)->aufpreis]);
        $this->assertTrue($sommer->optionen()->sole()->vorlage);
        $this->assertSame([1], $max->ressourcen()->pluck('ressourcen.id')->all());
        $this->assertSame([], $erika->ressourcen()->pluck('ressourcen.id')->all()); // Zuordnung nicht mehr aktuell
        $this->assertSame(1, DB::table('anmeldung_ressource')->where('anmeldung_id', 2)->where('inaktuell', true)->count());
        $this->assertStringContainsString('Ressourcen ID 3: FZO_ID 5 nicht vorhanden', $abgewiesen);
        $this->assertStringContainsString('PersFZRes ID 3: PersFZ_ID 5 nicht vorhanden', $abgewiesen);

        // Führungszeugnisse verschlüsselt; was nach der Löschfrist fällig ist, kommt nicht an
        $zeugnis = Fuehrungszeugnis::query()->findOrFail(1);
        $this->assertSame(['Admin Munus', false, 'Original gesehen'], [$zeugnis->eingesehen_durch, $zeugnis->verurteilung, $zeugnis->hinweistext]);
        $roh = DB::table('fuehrungszeugnisse')->where('id', 1)->first();
        $this->assertStringNotContainsString('Admin', $roh->eingesehen_durch);
        $this->assertStringNotContainsString('Original', $roh->hinweistext);
        $this->assertNull(Fuehrungszeugnis::query()->find(2));
        $this->assertStringContainsString('Führungszeugnisse: 1 nach Ablauf der Löschfrist sofort gelöscht', $hinweise);
        $this->assertStringContainsString('Führungszeugnisse ID 3: kein Ausstellungsdatum', $abgewiesen);

        // Qualifikation: Verweis auf die Anmeldung wird zum Verweis auf die Freizeit
        $qualifikation = Qualifikation::query()->findOrFail(1);
        $this->assertSame([100, 1010, 8], [$qualifikation->person_id, $qualifikation->art, $qualifikation->freizeit_id]);
        $this->assertStringContainsString('Qualifikationen ID 2: keine Art', $abgewiesen);

        // Konto der Freizeit und Standardkonto aus den Datenbankeinstellungen
        $this->assertSame(71, $sommer->konto_id);
        $this->assertNull($schulung->konto_id);
        $this->assertSame(72, (int) Einstellung::wert(Konto::EINSTELLUNG_STANDARDKONTO));
        $this->assertStringContainsString('PersKto ID 2: Zuordnung entfällt, das Konto wird als Standardkonto übernommen', $abgewiesen);

        // Kontaktdaten einer Freizeit gibt es nicht; das Änderungsprotokoll wird nicht übernommen
        $this->assertStringContainsString('PersAdr ID 4: gehört zu einer Freizeit', $abgewiesen);
        $this->assertContains('LogPersFZ (1 Zeilen)', $bericht->nichtVerarbeitet);
    }

    public function test_uebernahme_mit_verwalter(): void
    {
        Gemeinde::query()->create(['name' => 'Wird ersetzt']);

        $this->artisan('munus:uebernahme', ['ordner' => self::ORDNER, '--verwalter' => 'admin@example.org', '--force' => true])
            ->expectsQuestion('Startkennwort für admin@example.org (mindestens 8 Zeichen)', 'geheim123')
            ->expectsOutputToContain('LogPersFZ (1 Zeilen)')
            ->expectsOutputToContain('PersGmd ID 3: Pers_ID 999 nicht vorhanden')
            ->expectsOutputToContain('PersGmd_Mitarbeiter ID 3: PersGmd_ID 3 nicht vorhanden')
            ->expectsOutputToContain('PersPers ID 4: Beziehung zu sich selbst')
            ->expectsOutputToContain('PersPers ID 5: keine gültige Beziehung (999)')
            ->expectsOutputToContain('PersPers: 1 fehlende Gegenstücke')
            ->expectsOutputToContain('Personen ID 102: kein Nachname')
            ->expectsOutputToContain('PersAdr ID 4: gehört zu einer Freizeit')
            ->expectsOutputToContain('PersAdr ID 5: Pers_ID 999 nicht vorhanden')
            ->expectsOutputToContain('PersEmail ID 2: doppelte Zuordnung')
            ->expectsOutputToContain('Emailadressen ID 61: keine E-Mail-Adresse')
            ->expectsOutputToContain('Gemeinden ID 12: kein Name')
            ->assertSuccessful();

        // Benutzer: Rechte als Einzelrechte, Verwalter mit Startkennwort, ohne Mail inaktiv
        $admin = Benutzer::query()->findOrFail(1);
        $this->assertTrue(Hash::check('geheim123', $admin->kennwort));
        $this->assertTrue($admin->kennwort_aendern);
        $this->assertTrue($admin->darf('kataloge.verwalten'));
        $this->assertSame(2, $admin->geaendert_von);
        $mitarbeiter = Benutzer::query()->findOrFail(2);
        $this->assertFalse($mitarbeiter->aktiv);
        $this->assertTrue($mitarbeiter->rechte()->where('kuerzel', 'daten.aendern')->exists());
        $this->assertFalse($mitarbeiter->rechte()->where('kuerzel', 'daten.loeschen')->exists());

        // Stammdaten mit IDs und Katalogzuordnung
        $this->assertNull(Gemeinde::query()->where('name', 'Wird ersetzt')->first());
        $gemeinde = Gemeinde::query()->findOrFail(10);
        $this->assertSame(3, $gemeinde->konfession); // FEG
        $this->assertSame(1, $gemeinde->bezirk);
        $this->assertSame(2, $gemeinde->erwachsenenverband_id);
        $this->assertSame("Zusatz mit 'Hochkomma'", $gemeinde->zusatz);
        $tal = Gemeinde::query()->findOrFail(11);
        $this->assertSame('Neue Konfession', Katalogwert::klartext(12, $tal->konfession));
        $this->assertSame(3, $tal->bezirk); // „bezirk mitte“ = neuer Wert 3 aus den Katalogwerten
        $this->assertNull($tal->erwachsenenverband_id);
        $this->assertSame('Dachverband', Katalogwert::klartext(42, 30));
        $this->assertSame('Kreisjugendring Musterkreis', Jugendring::query()->findOrFail(5)->bezeichnung());
        $this->assertNull(Verband::query()->findOrFail(2)->angelegt_von); // Benutzer 99 gibt es nicht

        // Personen: verschlüsselt, anonymisiert, Zeilenumbruch
        $max = Person::query()->findOrFail(100);
        $this->assertSame('5', $max->religion);
        $this->assertSame('Heuschnupfen', $max->krankheiten);
        $this->assertSame("Zeile 1\r\nZeile 2", $max->hinweistext);
        $this->assertSame('1978-04-12', $max->geburtsdatum->toDateString());
        $this->assertTrue($max->geburtstag_im_kalender);
        $this->assertTrue(Person::query()->findOrFail(101)->anonymisiert);
        $this->assertStringNotContainsString('Heuschnupfen', (string) DB::table('personen')->where('id', 100)->value('krankheiten'));

        // Kontaktdaten und Zuordnungen
        $this->assertSame(['Musterstraße 1a', 'Beispielgasse 2–4'], $max->adressen()->orderBy('adressen.id')->get()->map->strasseUndNummer()->all());
        $this->assertTrue($max->adressen()->whereKey(1001)->first()->pivot->inaktuell);
        $this->assertSame(151, Adresse::query()->findOrFail(1001)->land); // Österreich
        $this->assertSame('Musterkreis', Adresse::query()->findOrFail(1000)->kreis);
        $this->assertSame('Gemeindebüro', $gemeinde->adressen()->first()->pivot->zuordnung_hinweis);
        $this->assertTrue($max->rufnummern()->first()->mobil);
        $this->assertSame('DE02120300000000202051', Verband::query()->findOrFail(1)->konten()->first()->iban);
        $this->assertSame(1, DB::table('postleitzahlen')->count());
        $this->assertSame(1, DB::table('postleitzahlen')->value('verband_id')); // Munus 1: PLZVorwahl.VER_ID

        // Verknüpfungen
        $pg = $max->personGemeinde()->sole();
        $this->assertSame(10, $pg->gemeinde_id);
        $this->assertTrue($pg->mitglied);
        $this->assertSame('2001-05-01', $pg->mitglied_seit->toDateString());
        $this->assertSame('Kuchenbuffet', $pg->sonstige_aufgabe);
        $this->assertSame(['Jugendarbeit (Ehrenamtlicher Mitarbeiter)', 'Kaffeeküche (Hauptamtlicher Mitarbeiter)'],
            $pg->aufgaben()->orderBy('id')->get()->map->bezeichnung()->all());
        $erika = Person::query()->findOrFail(102);
        $this->assertTrue($erika->personGemeinde()->sole()->inaktuell);

        $pv = $max->personVerband()->sole();
        $this->assertSame([5, 5], [$pv->arbeitsbereich, $pv->funktion]); // Jugend, Leiter
        $this->assertFalse($pv->inaktuell); // DEFAULT = aktuell
        $this->assertSame(20, $pv->stundenzahl);
        $this->assertSame('2024-03-02', $pv->geaendert_am->toDateString());
        $bastel = $erika->personVerband()->sole();
        $this->assertTrue($bastel->inaktuell);
        $this->assertSame('Bastelkreis', Katalogwert::klartext(6, $bastel->arbeitsbereich));

        $pj = $max->personJugendring()->sole();
        $this->assertTrue($pj->verbandsvertreter);
        $this->assertSame('Delegierter', Katalogwert::klartext(39, $pj->funktion));
        $this->assertSame('Mitglied', $gemeinde->gemeindeJugendring()->sole()->status());
        $this->assertTrue($max->personOrganisation()->sole()->inaktuell);

        // Beziehungen: Paar 100/102 vollständig, zu 101 das Gegenstück ergänzt (Sohn → Vater)
        $this->assertSame(4, DB::table('person_beziehungen')->count());
        $this->assertSame(303, $erika->beziehungen()->where('bezugsperson_id', 100)->value('beziehung'));
        $this->assertSame(201, Person::query()->findOrFail(101)->beziehungen()->where('bezugsperson_id', 100)->value('beziehung'));
    }

    public function test_nur_pruefen_speichert_nichts(): void
    {
        $vorher = Benutzer::factory()->create();

        $this->artisan('munus:uebernahme', ['ordner' => self::ORDNER, '--nur-pruefen' => true])
            ->expectsOutputToContain('nichts gespeichert')
            ->assertSuccessful();

        $this->assertSame(0, Person::query()->count());
        $this->assertNotNull($vorher->fresh());
    }

    public function test_ohne_verwalter_wird_abgebrochen_wenn_benutzer_ersetzt_werden(): void
    {
        $this->artisan('munus:uebernahme', ['ordner' => self::ORDNER, '--force' => true])->assertFailed();
        $this->assertSame(0, Person::query()->count());
    }

    public function test_in_der_testumgebung_verboten(): void
    {
        $this->app['env'] = 'testumgebung';

        $this->artisan('munus:uebernahme', ['ordner' => self::ORDNER, '--nur-pruefen' => true])->assertFailed();
    }

    public function test_wiederholbar(): void
    {
        $ablauf = new Uebernahme;
        $ablauf->ordnerLesen(self::ORDNER);
        $ablauf->ausfuehren();
        $zweiter = new Uebernahme;
        $zweiter->ordnerLesen(self::ORDNER);
        $bericht = $zweiter->ausfuehren();

        $this->assertSame(3, $bericht->tabellen['Personen']['uebernommen']);
        $this->assertSame(3, Person::query()->count());
    }
}

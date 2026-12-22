<?php

namespace App\Datenschutz;

use App\Briefe\Schreiben;
use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Fuehrungszeugnis;
use App\Models\Gemeinde;
use App\Models\Jugendring;
use App\Models\Kalendereintrag;
use App\Models\Katalogwert;
use App\Models\Konto;
use App\Models\Mitarbeiterrueckmeldung;
use App\Models\Modell;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\PersonBeziehung;
use App\Models\Qualifikation;
use App\Models\Verband;
use App\Online\Mitarbeiteraktualisierung;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use ZipArchive;

/**
 * Auskunft über die gespeicherten Daten einer Person (Art. 15 und 20 DSGVO; Munus 1: Export von
 * 30 Tabellen nach Excel mit Anschreiben 308).
 *
 * - abschnitte(): lesbare Übersicht für das PDF hinter dem Anschreiben.
 * - rohdaten(): echter Rohdatenabzug je Tabelle mit allen Spalten, IDs und technischen Feldern;
 *   verschlüsselte Felder entschlüsselt. Ausgabe als CSV-Dateien in einer ZIP-Datei.
 *
 * Beide Ausgaben werden im Protokoll der Person vermerkt.
 */
final class Datenauskunft
{
    /** Verschlüsselte Spalten je Tabelle => Modell zum Entschlüsseln */
    private const VERSCHLUESSELT = [
        'personen' => [Person::class, ['religion', 'krankheiten']],
        'fuehrungszeugnisse' => [Fuehrungszeugnis::class, ['eingesehen_durch', 'verurteilung', 'hinweistext']],
    ];

    /**
     * Alle Datensätze zur Person je Tabelle.
     *
     * @return array<string, list<array<string, mixed>>>
     */
    public static function rohdaten(Person $person): array
    {
        $id = $person->id;
        $daten = ['personen' => DB::table('personen')->where('id', $id)->get()];
        foreach (['adresse' => 'adressen', 'rufnummer' => 'rufnummern', 'emailadresse' => 'emailadressen', 'konto' => 'konten'] as $art => $tabelle) {
            $zuordnungen = DB::table($art.'_inhaber')->where('inhaber_typ', 'person')->where('inhaber_id', $id)->orderBy('id')->get();
            $daten[$art.'_inhaber'] = $zuordnungen;
            $daten[$tabelle] = DB::table($tabelle)->whereIn('id', $zuordnungen->pluck($art.'_id'))->orderBy('id')->get();
        }
        foreach (['person_gemeinde', 'person_verband', 'person_jugendring', 'person_organisation', 'fuehrungszeugnisse', 'qualifikationen', 'anmeldungen'] as $tabelle) {
            $daten[$tabelle] = DB::table($tabelle)->where('person_id', $id)->orderBy('id')->get();
        }
        $daten['person_gemeinde_aufgaben'] = DB::table('person_gemeinde_aufgaben')->whereIn('person_gemeinde_id', $daten['person_gemeinde']->pluck('id'))->orderBy('id')->get();
        // Gemeldete Angaben sind verschlüsselt; ihr Inhalt steht entschlüsselt im Abschnitt „Rückmeldungen als Gemeindemitarbeiter“.
        $daten['mitarbeiterrueckmeldungen'] = DB::table('mitarbeiterrueckmeldungen')->whereIn('person_gemeinde_id', $daten['person_gemeinde']->pluck('id'))
            ->orderBy('id')->get()->map(fn ($z) => tap($z, fn ($z) => $z->daten = $z->daten === null ? null : 'verschlüsselt'));
        $daten['person_beziehungen'] = DB::table('person_beziehungen')->where('person_id', $id)->orWhere('bezugsperson_id', $id)->orderBy('id')->get();
        $anmeldungen = $daten['anmeldungen']->pluck('id');
        $daten['anmeldung_ressource'] = DB::table('anmeldung_ressource')->whereIn('anmeldung_id', $anmeldungen)->orderBy('id')->get();
        $daten['buchungen'] = DB::table('buchungen')->where('person_id', $id)->orWhereIn('anmeldung_id', $anmeldungen)->orderBy('id')->get();
        $daten['ressourcen'] = DB::table('ressourcen')->where('person_id', $id)->orderBy('id')->get();
        $daten['zuwendungsbestaetigungen'] = DB::table('zuwendungsbestaetigungen')->where('empfaenger_typ', 'person')->where('empfaenger_id', $id)->orderBy('id')->get();
        $daten['mailversand_empfaenger'] = DB::table('mailversand_empfaenger')->where('empfaenger_typ', 'person')->where('empfaenger_id', $id)->orderBy('id')->get();
        $daten['kalendereintrag_person'] = DB::table('kalendereintrag_person')->where('person_id', $id)->orderBy('id')->get();
        $daten['kalendereintraege'] = DB::table('kalendereintraege')->whereIn('id', $daten['kalendereintrag_person']->pluck('kalendereintrag_id'))->orderBy('id')->get();
        $daten['newsletterabos'] = DB::table('newsletterabos')->whereIn('emailadresse_id', $daten['emailadressen']->pluck('id'))->orderBy('id')->get();
        $daten['dubletten_geprueft'] = DB::table('dubletten_geprueft')->where('person_id', $id)->orWhere('andere_person_id', $id)->orderBy('id')->get();

        $protokoll = collect();
        foreach ($daten as $tabelle => $zeilen) {
            foreach ($zeilen->pluck('id')->chunk(500) as $teil) {
                $protokoll = $protokoll->merge(DB::table('protokoll')->where('tabelle', $tabelle)->whereIn('datensatz_id', $teil)->get());
            }
        }
        $daten['protokoll'] = $protokoll->sortBy('id')->values();

        $ergebnis = [];
        foreach ($daten as $tabelle => $zeilen) {
            $ergebnis[$tabelle] = $zeilen->map(fn ($zeile): array => self::entschluesseln($tabelle, (array) $zeile))->values()->all();
        }

        return $ergebnis;
    }

    /** @param  array<string, mixed>  $zeile @return array<string, mixed> */
    private static function entschluesseln(string $tabelle, array $zeile): array
    {
        if (! isset(self::VERSCHLUESSELT[$tabelle])) {
            return $zeile;
        }
        [$klasse, $spalten] = self::VERSCHLUESSELT[$tabelle];
        /** @var Modell $modell */
        $modell = (new $klasse)->newFromBuilder($zeile);
        foreach ($spalten as $spalte) {
            $wert = $modell->getAttribute($spalte);
            $zeile[$spalte] = is_bool($wert) ? ($wert ? '1' : '0') : $wert;
        }

        return $zeile;
    }

    /** CSV-Dateien (Semikolon, UTF-8 mit BOM) in einer ZIP-Datei; liefert den Inhalt. */
    public static function zip(Person $person): string
    {
        $datei = tempnam(sys_get_temp_dir(), 'auskunft');
        $zip = new ZipArchive;
        $zip->open($datei, ZipArchive::OVERWRITE);
        foreach (self::rohdaten($person) as $tabelle => $zeilen) {
            $zip->addFromString($tabelle.'.csv', self::csv($zeilen, DB::getSchemaBuilder()->getColumnListing($tabelle)));
        }
        $zip->addFromString('LIESMICH.txt', self::liesmich($person));
        $zip->close();
        $inhalt = (string) file_get_contents($datei);
        @unlink($datei);
        Personenbrief::vermerken($person, Schreiben::AUSKUNFT, 'als CSV-Dateien');

        return $inhalt;
    }

    public static function zipDateiname(Person $person): string
    {
        return Str::slug('Datenauskunft '.$person->vorname.' '.$person->nachname.' '.today()->format('Y-m-d'), '-', 'de').'.zip';
    }

    /** @param  list<array<string, mixed>>  $zeilen @param  list<string>  $spalten */
    public static function csv(array $zeilen, array $spalten): string
    {
        $puffer = fopen('php://temp', 'r+');
        fwrite($puffer, "\u{FEFF}");
        fputcsv($puffer, $spalten, ';', '"', '');
        foreach ($zeilen as $zeile) {
            fputcsv($puffer, array_map(fn (string $s) => $zeile[$s] ?? '', $spalten), ';', '"', '');
        }
        rewind($puffer);
        $text = (string) stream_get_contents($puffer);
        fclose($puffer);

        return $text;
    }

    private static function liesmich(Person $person): string
    {
        return "Datenauskunft nach Art. 15 und 20 DSGVO\r\n"
            .'Person Nr. '.$person->id.', erstellt am '.now()->format('d.m.Y H:i')."\r\n\r\n"
            ."Jede CSV-Datei enthält die Datensätze einer Tabelle mit allen Spalten (Trennzeichen Semikolon, Zeichensatz UTF-8).\r\n"
            ."Die Spalte id ist die Nummer des Datensatzes; Spalten auf _id verweisen auf Datensätze anderer Tabellen.\r\n"
            ."Spalten mit Zahlen statt Text (z. B. geschlecht, status, art) verweisen auf Auswahllisten (Kataloge) der Datenbank.\r\n"
            ."angelegt_am, geaendert_am, angelegt_von und geaendert_von geben an, wann und von welchem Benutzer (Nummer) ein Datensatz angelegt oder geändert wurde.\r\n"
            ."Die Datei protokoll.csv enthält die Änderungen an diesen Datensätzen.\r\n";
    }

    /**
     * Lesbare Übersicht: Abschnitt => Zeilen (jede Zeile eine Liste von Zellen; die erste Zeile
     * ist die Überschrift der Spalten).
     *
     * @return array<string, list<list<string>>>
     */
    public static function abschnitte(Person $person): array
    {
        $datum = fn ($d): string => $d ? Carbon::parse($d)->format('d.m.Y') : '';
        $ja = fn ($w): string => $w ? 'ja' : 'nein';
        $p = $person;
        $a = [];

        $a['Angaben zur Person'] = [['Angabe', 'Wert'], ...array_values(array_filter([
            ['Nummer', (string) $p->id],
            ['Nachname', (string) $p->nachname], ['Vorname', (string) $p->vorname], ['Weitere Vornamen', (string) $p->weitere_vornamen],
            ['Rufname', (string) $p->rufname], ['Geburtsname', (string) $p->geburtsname], ['Geburtsdatum', $datum($p->geburtsdatum)],
            ['Geburtsort', (string) $p->geburtsort], ['Geburtsland', (string) Katalogwert::klartext(Person::KATALOG_LAND, $p->geburtsland)],
            ['Geschlecht', (string) Katalogwert::klartext(Person::KATALOG_GESCHLECHT, $p->geschlecht)],
            ['Religion', (string) Katalogwert::klartext(Person::KATALOG_RELIGION, is_numeric($p->religion) ? (int) $p->religion : null) ?: (string) $p->religion],
            ['Krankheiten', (string) $p->krankheiten], ['Hinweistext', (string) $p->hinweistext],
            ['Freizeitsperre', $p->freizeitsperre ? 'ja' : ''], ['Angelegt am', $datum($p->angelegt_am)], ['Geändert am', $datum($p->geaendert_am)],
        ], fn (array $z): bool => $z[1] !== ''))];

        $kontakte = [['Art', 'Angabe']];
        foreach (['adressen' => 'Adresse', 'rufnummern' => 'Rufnummer', 'emailadressen' => 'E-Mail-Adresse', 'konten' => 'Konto'] as $beziehung => $art) {
            foreach ($p->{$beziehung}()->get() as $k) {
                $kontakte[] = [$art, $k instanceof Konto ? trim(($k->inhaber ? $k->inhaber.', ' : '').'IBAN '.Konto::ibanFormatiert($k->iban)) : $k->bezeichnung()];
            }
        }
        $a['Kontaktdaten'] = $kontakte;

        $zuordnungen = [['Art', 'Bezeichnung', 'Aktuell']];
        foreach ($p->personGemeinde()->get() as $z) {
            $zuordnungen[] = ['Gemeinde', (string) Gemeinde::query()->withTrashed()->find($z->gemeinde_id)?->bezeichnung(), $ja(! $z->inaktuell)];
        }
        foreach ($p->personVerband()->get() as $z) {
            $zuordnungen[] = ['Verband', (string) Verband::query()->withTrashed()->find($z->verband_id)?->name, $ja(! $z->inaktuell)];
        }
        foreach ($p->personJugendring()->get() as $z) {
            $zuordnungen[] = ['Jugendring', (string) Jugendring::query()->withTrashed()->find($z->jugendring_id)?->bezeichnung(), $ja(! $z->inaktuell)];
        }
        foreach ($p->personOrganisation()->get() as $z) {
            $zuordnungen[] = ['Organisation', (string) Organisation::query()->withTrashed()->find($z->organisation_id)?->name, $ja(! $z->inaktuell)];
        }
        foreach ($p->beziehungen()->with('bezugsperson')->get() as $b) {
            /** @var PersonBeziehung $b */
            $zuordnungen[] = ['Beziehung', $b->bezeichnung().': '.($b->bezugsperson?->name() ?? '?'), $ja(! $b->inaktuell)];
        }
        $a['Zuordnungen und Beziehungen'] = $zuordnungen;

        $anmeldungen = [['Freizeit', 'Zeitraum', 'Angemeldet am', 'Stand']];
        foreach ($p->anmeldungen()->with(['freizeit' => fn ($q) => $q->withTrashed()])->orderBy('angemeldet_am')->get() as $an) {
            /** @var Anmeldung $an */
            $stand = $an->stornierung ? 'storniert' : ($an->absage ? 'abgesagt' : ($an->warteliste ? 'Warteliste' : (string) Katalogwert::klartext(3, $an->status)));
            $anmeldungen[] = [(string) $an->freizeit?->bezeichnung(), (string) $an->freizeit?->zeitraum(), $datum($an->angemeldet_am), $stand];
        }
        $a['Anmeldungen zu Freizeiten'] = $anmeldungen;

        $anmeldungIds = $p->anmeldungen()->pluck('id');
        $buchungen = [['Datum', 'Betrag', 'Text']];
        foreach (Buchung::query()->where('person_id', $p->id)->orWhereIn('anmeldung_id', $anmeldungIds)->orderBy('datum')->get() as $b) {
            $buchungen[] = [$datum($b->datum), Buchung::euro((float) $b->betrag), (string) $b->text];
        }
        $a['Buchungen'] = $buchungen;

        $qualifikationen = [['Qualifikation', 'Gültig von', 'Gültig bis']];
        foreach ($p->qualifikationen()->get() as $q) {
            /** @var Qualifikation $q */
            $qualifikationen[] = [$q->bezeichnung(), $datum($q->gueltig_von), $datum($q->gueltig_bis)];
        }
        $a['Qualifikationen'] = $qualifikationen;

        $rueckmeldungen = [['Datum', 'Gemeinde', 'Antwort', 'Stand', 'Gemeldete Angaben']];
        foreach (Mitarbeiterrueckmeldung::query()->whereIn('person_gemeinde_id', $p->personGemeinde()->pluck('id'))->orderBy('id')->get() as $r) {
            $angaben = collect(Mitarbeiteraktualisierung::vergleich($r))->flatten(1)->map(fn (array $z): string => $z['feld'].': '.$z['neu'])->implode('; ');
            $rueckmeldungen[] = [$datum($r->rueckgemeldet_am), (string) $r->personGemeinde?->gemeinde?->bezeichnung(),
                Mitarbeiterrueckmeldung::STATUS[$r->status] ?? '', Mitarbeiterrueckmeldung::STAENDE[$r->stand] ?? $r->stand, $angaben ?: (string) $r->ergebnis];
        }
        $a['Rückmeldungen als Gemeindemitarbeiter'] = $rueckmeldungen;

        $termine = [['Beginn', 'Titel', 'Serie']];
        foreach ($p->kalendereintraege()->orderBy('beginn_datum')->get() as $k) {
            /** @var Kalendereintrag $k */
            $termine[] = [$datum($k->beginn_datum), $k->titel, (string) $k->serieText()];
        }
        $a['Termine im Kalender'] = $termine;

        $abos = [['Newsletter', 'E-Mail-Adresse', 'Seit', 'Bis']];
        foreach ($p->emailadressen()->get() as $mail) {
            foreach ($mail->newsletterabos()->with('newsletter')->orderBy('id')->get() as $abo) {
                $abos[] = [(string) $abo->newsletter?->titel, $mail->adresse, $datum($abo->beginn), $datum($abo->ende)];
            }
        }
        $a['Newsletterabos'] = $abos;

        $zeugnisse = [['Ausgestellt am', 'Eingesehen am', 'Verurteilung eingetragen']];
        foreach ($p->fuehrungszeugnisse()->get() as $f) {
            $zeugnisse[] = [$datum($f->ausgestellt_am), $datum($f->eingesehen_am), $f->verurteilung === null ? '' : $ja($f->verurteilung)];
        }
        $a['Erweiterte Führungszeugnisse'] = $zeugnisse;

        $mails = [['Datum', 'Betreff', 'Stand']];
        foreach (DB::table('mailversand_empfaenger')->join('mailversaende', 'mailversaende.id', '=', 'mailversand_empfaenger.mailversand_id')
            ->where('empfaenger_typ', 'person')->where('empfaenger_id', $p->id)->orderBy('mailversand_empfaenger.id')
            ->get(['mailversaende.betreff', 'mailversand_empfaenger.stand', 'mailversand_empfaenger.gesendet_am', 'mailversand_empfaenger.angelegt_am']) as $m) {
            $mails[] = [$datum($m->gesendet_am ?? $m->angelegt_am), (string) $m->betreff, (string) $m->stand];
        }
        $a['Mails an die Person'] = $mails;

        $protokoll = [['Zeitpunkt', 'Aktion', 'Bereich']];
        foreach (self::rohdaten($p)['protokoll'] as $e) {
            $protokoll[] = [Carbon::parse($e['zeitpunkt'])->format('d.m.Y H:i'), (string) $e['aktion'], (string) $e['tabelle']];
        }
        $a['Änderungsprotokoll'] = $protokoll;

        return $a;
    }

    /** Für den Test der Vollständigkeit: Tabellen, die rohdaten() berücksichtigt @return list<string> */
    public static function tabellen(): array
    {
        return ['personen', 'adresse_inhaber', 'adressen', 'rufnummer_inhaber', 'rufnummern', 'emailadresse_inhaber', 'emailadressen',
            'konto_inhaber', 'konten', 'person_gemeinde', 'person_gemeinde_aufgaben', 'mitarbeiterrueckmeldungen', 'person_verband', 'person_jugendring',
            'person_organisation', 'person_beziehungen', 'fuehrungszeugnisse', 'qualifikationen', 'anmeldungen', 'anmeldung_ressource',
            'buchungen', 'ressourcen', 'zuwendungsbestaetigungen', 'mailversand_empfaenger', 'kalendereintrag_person', 'kalendereintraege',
            'newsletterabos', 'dubletten_geprueft', 'protokoll'];
    }

    /** Hinweis für das Protokoll, wenn die Auskunft erstellt wird */
    public static function vermerken(Person $person, string $wie): void
    {
        Personenbrief::vermerken($person, Schreiben::AUSKUNFT, $wie);
    }
}

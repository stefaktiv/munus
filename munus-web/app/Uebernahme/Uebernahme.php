<?php

namespace App\Uebernahme;

use App\Models\Einstellung;
use App\Models\Fuehrungszeugnis;
use App\Models\Katalogwert;
use App\Models\Konto;
use App\Models\PersonBeziehung;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Throwable;

/**
 * Übernimmt die Daten aus Munus 1 (SSMS-Datenskripte) in die Munus-2-Datenbank.
 *
 * - Die IDs bleiben erhalten, Verweise zwischen den Tabellen also auch.
 * - Die Zieltabellen werden vorher geleert; die Übernahme lässt sich beliebig wiederholen.
 * - Katalogwerte werden ergänzt bzw. aktualisiert (Schlüssel: Katalog und Wert). Klartexte,
 *   die Munus 1 statt einer Nummer gespeichert hat (Konfession, Bezirk, Ebene, Land), werden
 *   den Katalogwerten zugeordnet; unbekannte Klartexte werden als neuer Wert ergänzt.
 * - Benutzer bekommen ihre Rechte als Einzelrechte, aber kein Kennwort (Startkennwort setzt
 *   die Verwaltung). Ohne E-Mail-Adresse bleiben sie inaktiv.
 * - Alles läuft in einer Transaktion; bei einem Fehler bleibt die Datenbank unverändert.
 *
 * - Verknüpfungen (PersGmd mit PersGmd_Mitarbeiter, PersVER, PersJUR, GmdJUR, OrgVerknüpfung,
 *   PersPers) werden übernommen. Die alten Ja/Nein-Aufgabenfelder in PersGmd und die Felder
 *   der Mitarbeiteraktualisierung (PersGmd_Link_…) entfallen; fehlende Gegenstücke von
 *   Beziehungen werden ergänzt.
 *
 * - Freizeiten mit Veranstaltern, Anmeldungen, Optionen, Gruppen und Auswahl, Führungszeugnisse
 *   und Qualifikationen werden übernommen. Die Ja/Nein-Felder der Mitarbeiter (Freizeitleiter,
 *   Kassierer, Materialwart, Küche) werden zu Aufgaben (Katalog 49). Angaben zu
 *   Führungszeugnissen werden verschlüsselt; danach greifen sofort die Löschfristen.
 *   Felder der Onlinekomponente und der Buchhaltung, die IP-Adresse der Anmeldung und das
 *   Änderungsprotokoll (LogPersFZ) werden nicht übernommen.
 *
 * Tabellen, die Munus 2 noch nicht kennt, erscheinen im Bericht unter „nicht verarbeitet“.
 */
class Uebernahme
{
    /** Munus-1-Tabellen in der Reihenfolge der Übernahme */
    public const TABELLEN = ['Katalogwerte', 'Benutzer', 'PLZVorwahl', 'Verbände', 'Gemeinden', 'Jugendringe',
        'Organisationen', 'Personen', 'Adressen', 'Rufnummern', 'Emailadressen', 'Konten',
        'PersAdr', 'PersTel', 'PersEmail', 'PersKto', 'PersGmd', 'PersGmd_Mitarbeiter', 'PersVER', 'PersJUR',
        'GmdJUR', 'OrgVerknüpfung', 'PersPers',
        'Freizeiten', 'FZVER', 'PersFZ', 'Freizeitoptionen', 'Ressourcen', 'PersFZRes', 'Führungszeugnisse', 'Qualifikationen'];

    /** Inhaber-Spalten der Zuordnungstabellen in Munus 1 => [inhaber_typ, Zieltabelle] */
    private const INHABER = [
        'Pers_ID' => ['person', 'personen'], 'Gmd_ID' => ['gemeinde', 'gemeinden'],
        'VER_ID' => ['verband', 'verbaende'], 'JUR_ID' => ['jugendring', 'jugendringe'],
        'Org_ID' => ['organisation', 'organisationen'],
    ];

    public Bericht $bericht;

    /** @var array<string, list<array<string, mixed>>> */
    private array $daten = [];

    /** @var array<int, true> */
    private array $benutzerIds = [];

    /** @var array<string, array<int, true>> vorhandene IDs je Zieltabelle */
    private array $ids = [];

    private Carbon $jetzt;

    public function __construct()
    {
        $this->bericht = new Bericht;
        $this->jetzt = now();
    }

    /** Liest alle *.sql-Dateien eines Ordners (auch Unterordner). */
    public function ordnerLesen(string $ordner): void
    {
        $dateien = [];
        $iterator = new \RecursiveIteratorIterator(new \RecursiveDirectoryIterator($ordner, \FilesystemIterator::SKIP_DOTS));
        foreach ($iterator as $datei) {
            if (strtolower($datei->getExtension()) === 'sql') {
                $dateien[] = $datei->getPathname();
            }
        }
        sort($dateien);
        foreach ($dateien as $pfad) {
            $this->skriptLesen(SqlSkript::datei($pfad));
        }
    }

    public function skriptLesen(SqlSkript $skript): void
    {
        foreach ($skript->zeilen() as [$tabelle, $zeile]) {
            $this->daten[$tabelle][] = $zeile;
        }
    }

    public function hatTabelle(string $tabelle): bool
    {
        return ! empty($this->daten[$tabelle]);
    }

    /**
     * Führt die Übernahme aus. Mit $nurPruefen wird am Ende zurückgerollt.
     *
     * @param  callable(): void|null  $danach  läuft noch in der Transaktion (z. B. Verwalter einrichten)
     */
    public function ausfuehren(bool $nurPruefen = false, ?callable $danach = null): Bericht
    {
        foreach ($this->daten as $tabelle => $zeilen) {
            if (! in_array($tabelle, self::TABELLEN, true)) {
                $this->bericht->nichtVerarbeitet[] = $tabelle.' ('.count($zeilen).' Zeilen)';
            }
        }
        foreach (self::TABELLEN as $tabelle) {
            if ($this->hatTabelle($tabelle)) {
                $this->bericht->gelesen($tabelle, count($this->daten[$tabelle]));
            }
        }

        DB::beginTransaction();
        try {
            $this->leeren();
            $this->katalogwerte();
            $this->benutzer();
            $this->postleitzahlen();
            $this->verbaende();
            $this->postleitzahlenVerbaende();
            $this->gemeinden();
            $this->jugendringe();
            $this->organisationen();
            $this->personen();
            $this->kontaktdaten();
            $this->zuordnungen();
            $this->verknuepfungen();
            $this->freizeiten();
            if ($this->standardkonto !== null) {
                Einstellung::setzen(Konto::EINSTELLUNG_STANDARDKONTO, $this->standardkonto);
            }
            $this->anmeldungen();
            $this->fuehrungszeugnisse();
            if ($danach !== null) {
                $danach();
            }
            $nurPruefen ? DB::rollBack() : DB::commit();
        } catch (Throwable $fehler) {
            DB::rollBack();
            throw $fehler;
        } finally {
            Katalogwert::zwischenspeicherLeeren();
        }

        return $this->bericht;
    }

    private function leeren(): void
    {
        $tabellen = ['anmeldung_ressource', 'ressourcen', 'freizeitoptionen', 'anmeldungen', 'freizeit_verband',
            'qualifikationen', 'fuehrungszeugnisse', 'freizeiten', 'person_beziehungen', 'person_organisation', 'gemeinde_jugendring', 'person_jugendring',
            'person_verband', 'person_gemeinde_aufgaben', 'person_gemeinde', 'adresse_inhaber', 'rufnummer_inhaber', 'emailadresse_inhaber', 'konto_inhaber',
            'adressen', 'rufnummern', 'emailadressen', 'konten', 'personen', 'organisationen', 'jugendringe',
            'gemeinden', 'verbaende', 'protokoll'];
        if ($this->hatTabelle('PLZVorwahl')) {
            $tabellen[] = 'postleitzahlen';
        }
        if ($this->hatTabelle('Benutzer')) {
            array_push($tabellen, 'benutzer_recht', 'benutzer_rolle', 'sitzungen', 'kennwort_ruecksetzungen', 'benutzer');
        }

        DB::statement('SET FOREIGN_KEY_CHECKS=0');
        try {
            foreach ($tabellen as $tabelle) {
                DB::table($tabelle)->delete();
            }
        } finally {
            DB::statement('SET FOREIGN_KEY_CHECKS=1');
        }

        $this->benutzerIds = array_fill_keys(DB::table('benutzer')->pluck('id')->all(), true);
    }

    // ---------------------------------------------------------------- Kataloge

    private function katalogwerte(): void
    {
        foreach ($this->daten['Katalogwerte'] ?? [] as $z) {
            $katalog = (int) $z['Kat_Schlüssel'];
            if (in_array($katalog, [Katalogwert::RECHTE, Katalogwert::ROLLEN], true)) {
                $this->bericht->abweisen('Katalogwerte', $z['Kat_ID'] ?? '?', "Katalog {$katalog} ist in Munus 2 belegt");

                continue;
            }
            DB::table('katalogwerte')->updateOrInsert(
                ['katalog' => $katalog, 'wert' => (int) $z['Kat_Wert']],
                [
                    'kuerzel' => $this->text($z['Kat_Kürzel'] ?? null), 'klartext' => (string) ($z['Kat_Klartext'] ?? ''),
                    'beschreibung' => $this->text($z['Kat_Beschreibung'] ?? null),
                    'nicht_loeschbar' => $this->ja($z['Kat_nicht_löschbar'] ?? 0), 'inaktuell' => $this->ja($z['Kat_inaktuell'] ?? 0),
                    'angelegt_am' => $this->datum($z['Kat_Anlagedatum'] ?? null) ?? $this->jetzt,
                    'geaendert_am' => $this->datum($z['Kat_Letzte_Änderung'] ?? null) ?? $this->jetzt,
                ],
            );
            $this->bericht->uebernommen('Katalogwerte');
        }
    }

    /** @var array<int, array<string, int>> Katalog => normalisierter Klartext/Kürzel => Wert */
    private array $katalogtexte = [];

    /** Ordnet einen Klartext aus Munus 1 einem Katalogwert zu; unbekannte werden ergänzt. */
    private function katalogwert(int $katalog, mixed $text, string $herkunft): ?int
    {
        $text = $this->text($text);
        if ($text === null) {
            return null;
        }
        if (! isset($this->katalogtexte[$katalog])) {
            $this->katalogtexte[$katalog] = [];
            foreach (DB::table('katalogwerte')->where('katalog', $katalog)->orderBy('wert')->get() as $wert) {
                // Auch „FEG“ und „Freie evangelische Gemeinde“ zu „FEG - Freie evangelische Gemeinde“
                $teile = preg_split('/\s+[-–]\s+/u', (string) $wert->klartext, 2) ?: [];
                foreach ([$wert->klartext, $wert->kuerzel, ...(count($teile) === 2 ? $teile : [])] as $schluessel) {
                    if ($schluessel !== null && $schluessel !== '') {
                        $this->katalogtexte[$katalog][$this->normal($schluessel)] ??= (int) $wert->wert;
                    }
                }
            }
        }
        $normal = $this->normal($text);
        if (isset($this->katalogtexte[$katalog][$normal])) {
            return $this->katalogtexte[$katalog][$normal];
        }

        $neu = (int) DB::table('katalogwerte')->where('katalog', $katalog)->max('wert') + 1;
        DB::table('katalogwerte')->insert([
            'katalog' => $katalog, 'wert' => $neu, 'klartext' => mb_substr($text, 0, 255),
            'beschreibung' => "Bei der Übernahme ergänzt ({$herkunft})", 'nicht_loeschbar' => false, 'inaktuell' => false,
            'angelegt_am' => $this->jetzt, 'geaendert_am' => $this->jetzt,
        ]);
        $this->katalogtexte[$katalog][$normal] = $neu;
        $this->bericht->hinweis("Katalog {$katalog}: Wert {$neu} „{$text}“ ergänzt (aus {$herkunft}), bitte prüfen");

        return $neu;
    }

    private function normal(string $text): string
    {
        return mb_strtolower((string) preg_replace('/\s+/u', ' ', trim($text)));
    }

    // ---------------------------------------------------------------- Benutzer

    private function benutzer(): void
    {
        if (! $this->hatTabelle('Benutzer')) {
            return;
        }
        $rechte = [];
        foreach (DB::table('katalogwerte')->where('katalog', Katalogwert::RECHTE)->get() as $recht) {
            if (preg_match('/^Munus 1: (Benutzer_\S+)$/u', (string) $recht->beschreibung, $t)) {
                $rechte[$t[1]] = $recht->id;
            }
        }

        $vergeben = [];
        foreach ($this->daten['Benutzer'] as $z) {
            $id = (int) $z['Benutzer_ID'];
            $mail = $this->text($z['Benutzer_Emailadresse'] ?? null);
            $mail = $mail !== null ? mb_strtolower($mail) : null;
            $gueltig = $mail !== null && filter_var($mail, FILTER_VALIDATE_EMAIL) && ! isset($vergeben[$mail]);
            if (! $gueltig) {
                $this->bericht->hinweis("Benutzer ID {$id}: keine gültige oder eine doppelte E-Mail-Adresse, bleibt inaktiv");
                $mail = "ohne-mailadresse-{$id}@example.org";
            }
            $vergeben[$mail] = true;

            DB::table('benutzer')->insert([
                'id' => $id,
                'vorname' => $this->text($z['Benutzer_Vorname'] ?? null) ?? '',
                'nachname' => $this->text($z['Benutzer_Nachname'] ?? null) ?? "Benutzer {$id}",
                'emailadresse' => $mail,
                'kennwort' => Hash::make(Str::random(40)),
                'kennwort_aendern' => true,
                'aktiv' => $gueltig && ! $this->ja($z['Benutzer_inaktiv'] ?? 0),
                'angelegt_am' => $this->datum($z['Benutzer_Anlagedatum'] ?? null) ?? $this->jetzt,
                'geaendert_am' => $this->datum($z['Benutzer_Letzte_Änderung'] ?? null) ?? $this->jetzt,
            ]);
            $this->benutzerIds[$id] = true;

            foreach ($rechte as $spalte => $rechtId) {
                if ($this->ja($z[$spalte] ?? 0)) {
                    DB::table('benutzer_recht')->insert(['benutzer_id' => $id, 'recht_id' => $rechtId]);
                }
            }
            $this->bericht->uebernommen('Benutzer');
        }

        // Bearbeiter erst jetzt, weil sie auf andere Benutzer verweisen können
        foreach ($this->daten['Benutzer'] as $z) {
            DB::table('benutzer')->where('id', (int) $z['Benutzer_ID'])->update($this->bearbeiter($z, 'Benutzer'));
        }
    }

    // ---------------------------------------------------------------- Stammdaten

    private function postleitzahlen(): void
    {
        $this->uebertragen('PLZVorwahl', 'postleitzahlen', 'PLZ_ID', fn (array $z) => [
            'plz' => $this->text($z['PLZ_PLZ'] ?? null) ?? throw new Abweisung('keine PLZ'),
            'ort' => $this->text($z['PLZ_Ort'] ?? null),
            'bundesland_schluessel' => $this->text($z['PLZ_Bundesland_Schlüssel'] ?? null),
            'bundesland' => $this->text($z['PLZ_Bundesland_Klartext'] ?? null),
            'regierungsbezirk_schluessel' => $this->text($z['PLZ_Bezirk_Schlüssel'] ?? null),
            'regierungsbezirk' => $this->text($z['PLZ_Bezirk_Klartext'] ?? null),
            'kreis_schluessel' => $this->text($z['PLZ_Kreis_Schlüssel'] ?? null),
            'kreis' => $this->text($z['PLZ_Kreis_Klartext'] ?? null),
            'kommune_schluessel' => $this->text($z['PLZ_Gemeinde_Schlüssel'] ?? null),
            'kommune' => $this->text($z['PLZ_Gemeinde_Klartext'] ?? null),
            'ortsteil_schluessel' => $this->text($z['PLZ_Gemeindeteil_Schlüssel'] ?? null),
            'vorwahl' => $this->text($z['PLZ_Tel_Vorwahl'] ?? null),
            'strasse' => $this->text($z['PLZ_Straße'] ?? null),
        ], mitZeitstempel: false);
    }

    /** Verband der Gemeinde (Munus 1: PLZVorwahl.VER_ID), erst nach den Verbänden möglich. */
    private function postleitzahlenVerbaende(): void
    {
        $zuordnung = [];
        foreach ($this->daten['PLZVorwahl'] ?? [] as $z) {
            $plz = $this->zahl($z['PLZ_ID'] ?? null);
            $verband = $this->zahl($z['VER_ID'] ?? $z['PLZ_VER_ID'] ?? null);
            if ($plz !== null && $verband !== null && isset($this->ids['postleitzahlen'][$plz])) {
                if (isset($this->ids['verbaende'][$verband])) {
                    $zuordnung[$verband][] = $plz;
                } else {
                    $this->bericht->hinweis("PLZVorwahl ID {$plz}: Verband {$verband} nicht vorhanden, ohne Zuordnung übernommen");
                }
            }
        }
        foreach ($zuordnung as $verband => $plzIds) {
            foreach (array_chunk($plzIds, 1000) as $block) {
                DB::table('postleitzahlen')->whereIn('id', $block)->update(['verband_id' => $verband]);
            }
        }
    }

    private function verbaende(): void
    {
        $this->uebertragen('Verbände', 'verbaende', 'VER_ID', fn (array $z) => [
            'name' => $this->text($z['VER_Name'] ?? null) ?? throw new Abweisung('kein Name'),
            'kuerzel' => $this->text($z['VER_Kürzel'] ?? null),
            'art' => $this->zahl($z['VER_Art'] ?? null),
            'homepage' => $this->text($z['VER_Homepage'] ?? null),
            'zusatz' => $this->text($z['VER_Zusatz'] ?? null),
            'zentralaustausch' => $this->ja($z['VER_Zentralaustausch'] ?? 0),
        ], 'VER');
    }

    private function gemeinden(): void
    {
        $this->uebertragen('Gemeinden', 'gemeinden', 'Gmd_ID', function (array $z) {
            $verband = $this->verband($z['Gmd_Erwachsenenverband'] ?? null);
            if ($verband === false) {
                $this->bericht->hinweis("Gemeinden ID {$z['Gmd_ID']}: Erwachsenenverband nicht zuzuordnen, leer gelassen");
                $verband = null;
            }

            return [
                'name' => $this->text($z['Gmd_Name'] ?? null) ?? throw new Abweisung('kein Name'),
                'ort' => $this->text($z['Gmd_Ort'] ?? null),
                'konfession' => $this->katalogwert(12, $z['Gmd_Konfession'] ?? null, 'Gemeinden.Gmd_Konfession'),
                'bezirk' => $this->katalogwert(9, $z['Gmd_Bezirk'] ?? null, 'Gemeinden.Gmd_Bezirk'),
                'erwachsenenverband_id' => $verband,
                'internationale_gemeinde' => $this->ja($z['Gmd_internationale_Gemeinde'] ?? 0),
                'homepage' => $this->text($z['Gmd_Homepage'] ?? null),
                'zusatz' => $this->text($z['Gmd_Zusatz'] ?? null),
                'aktuell' => $this->ja($z['Gmd_aktuell'] ?? 1),
            ];
        }, 'Gmd');
    }

    /** @var array<string, int>|null normalisierter Name/Kürzel => VER_ID */
    private ?array $verbandsnamen = null;

    /**
     * Munus 1 speichert den Erwachsenenverband als Text: meist die VER_ID, teils den Namen.
     * Liefert die ID, null (leer) oder false (nicht zuzuordnen).
     */
    private function verband(mixed $wert): int|false|null
    {
        $text = $this->text($wert);
        if ($text === null) {
            return null;
        }
        if (is_numeric($text)) {
            return isset($this->ids['verbaende'][(int) $text]) ? (int) $text : false;
        }
        if ($this->verbandsnamen === null) {
            $this->verbandsnamen = [];
            foreach ($this->daten['Verbände'] ?? [] as $v) {
                foreach ([$v['VER_Name'] ?? null, $v['VER_Kürzel'] ?? null] as $name) {
                    if ($this->text($name) !== null && isset($this->ids['verbaende'][(int) $v['VER_ID']])) {
                        $this->verbandsnamen[$this->normal((string) $name)] ??= (int) $v['VER_ID'];
                    }
                }
            }
        }

        return $this->verbandsnamen[$this->normal($text)] ?? false;
    }

    private function jugendringe(): void
    {
        $this->uebertragen('Jugendringe', 'jugendringe', 'JUR_ID', fn (array $z) => [
            'ebene' => $this->katalogwert(37, $z['JUR_Art'] ?? null, 'Jugendringe.JUR_Art'),
            'ort' => $this->text($z['JUR_Ort'] ?? null),
            'bezirk' => $this->katalogwert(38, $z['JUR_Bezirk'] ?? null, 'Jugendringe.JUR_Bezirk'),
            'homepage' => $this->text($z['JUR_Homepage'] ?? null),
            'zusatz' => $this->text($z['JUR_Zusatz'] ?? null),
            'aktuell' => $this->ja($z['JUR_aktuell'] ?? 1),
        ], 'JUR');
    }

    private function organisationen(): void
    {
        $this->uebertragen('Organisationen', 'organisationen', 'Org_ID', fn (array $z) => [
            'name' => $this->text($z['Org_Name'] ?? null) ?? throw new Abweisung('kein Name'),
            'rechtsform' => $this->zahl($z['Org_Rechtsform'] ?? null),
            'art' => $this->zahl($z['Org_Art'] ?? null),
            'homepage' => $this->text($z['Org_Homepage'] ?? null),
            'zusatz' => $this->text($z['Org_Zusatz'] ?? null),
            'aktuell' => $this->ja($z['Org_aktuell'] ?? 1),
        ], 'Org');
    }

    private function personen(): void
    {
        $this->uebertragen('Personen', 'personen', 'Pers_ID', function (array $z) {
            $nachname = $this->text($z['Pers_Nachname'] ?? null);
            if ($nachname === null) {
                $nachname = '(ohne Nachname)';
                $this->bericht->hinweis("Personen ID {$z['Pers_ID']}: kein Nachname, „(ohne Nachname)“ eingetragen");
            }
            $religion = $this->zahl($z['Pers_Religion'] ?? null);
            $krankheiten = $this->text($z['Pers_Krankheiten'] ?? null);

            return [
                'nachname' => $nachname,
                'vorname' => $this->text($z['Pers_Vorname'] ?? null),
                'weitere_vornamen' => $this->text($z['Pers_Vorname_Weitere'] ?? null),
                'rufname' => $this->text($z['Pers_Nickname'] ?? null),
                'geburtsname' => $this->text($z['Pers_Geburtsname'] ?? null),
                'geburtsdatum' => $this->datum($z['Pers_Geburtsdatum'] ?? null)?->toDateString(),
                'geburtsort' => $this->text($z['Pers_Geburtsort'] ?? null),
                'geburtsland' => $this->zahl($z['Pers_Geburtsland'] ?? null),
                'geschlecht' => $this->zahl($z['Pers_Geschlecht'] ?? null),
                'religion' => $religion !== null ? Crypt::encryptString((string) $religion) : null,
                'krankheiten' => $krankheiten !== null ? Crypt::encryptString($krankheiten) : null,
                'hinweistext' => $this->text($z['Pers_Hinweistext'] ?? null),
                'freizeitsperre' => $this->ja($z['Pers_Freizeitsperre'] ?? 0),
                'zwilling' => $this->ja($z['Pers_Zwilling'] ?? 0),
                'geburtstag_im_kalender' => $this->ja($z['Pers_Geburtstag_Kalender'] ?? 0),
                'anonymisiert' => (int) ($z['Pers_Status'] ?? 1) === 300,
            ];
        }, 'Pers');
    }

    // ---------------------------------------------------------------- Kontaktdaten

    private function kontaktdaten(): void
    {
        $this->uebertragen('Adressen', 'adressen', 'Adr_ID', fn (array $z) => [
            'strasse' => $this->text($z['Adr_Straße'] ?? null),
            'hausnummer_von' => $this->zahl($z['Adr_Nr_von'] ?? null),
            'hausnummer_bis' => $this->zahl($z['Adr_Nr_bis'] ?? null),
            'hausnummer_zusatz' => $this->text($z['Adr_Buchstabe'] ?? null),
            'plz' => $this->text($z['Adr_PLZ'] ?? null),
            'ort' => $this->text($z['Adr_Ort'] ?? null),
            'land' => $this->katalogwert(10, $z['Adr_Land'] ?? null, 'Adressen.Adr_Land'),
            'zusatz' => $this->text($z['Adr_Zusatz'] ?? null),
            'aktuell' => $this->ja($z['Adr_aktuell'] ?? 1),
            'newslettersperre' => $this->ja($z['Adr_Newslettersperre'] ?? 0),
            'bundesland_schluessel' => $this->text($z['Adr_Bundesland_Schlüssel'] ?? null),
            'bundesland' => $this->text($z['Adr_Bundesland_Klartext'] ?? null),
            'regierungsbezirk_schluessel' => $this->text($z['Adr_Bezirk_Schlüssel'] ?? null),
            'regierungsbezirk' => $this->text($z['Adr_Bezirk_Klartext'] ?? null),
            'kreis_schluessel' => $this->text($z['Adr_Kreis_Schlüssel'] ?? null),
            'kreis' => $this->text($z['Adr_Kreis_Klartext'] ?? null),
            'kommune_schluessel' => $this->text($z['Adr_Gemeinde_Schlüssel'] ?? null),
            'kommune' => $this->text($z['Adr_Gemeinde_Klartext'] ?? null),
            'quelle' => $this->text($z['Adr_Quelle'] ?? null),
        ], 'Adr');

        $this->uebertragen('Rufnummern', 'rufnummern', 'Tel_ID', fn (array $z) => [
            'landesvorwahl' => $this->text($z['Tel_Landesvorwahl'] ?? null),
            'vorwahl' => $this->text($z['Tel_Vorwahl'] ?? null),
            'rufnummer' => $this->text($z['Tel_Rufnummer'] ?? null) ?? throw new Abweisung('keine Rufnummer'),
            'durchwahl' => $this->text($z['Tel_Durchwahl'] ?? null),
            'dienstlich' => $this->ja($z['Tel_Dienstlich'] ?? 0),
            'privat' => $this->ja($z['Tel_Privat'] ?? 0),
            'mobil' => $this->ja($z['Tel_Handy'] ?? 0),
            'fax' => $this->ja($z['Tel_Fax'] ?? 0),
            'aktuell' => $this->ja($z['Tel_Aktuell'] ?? 1),
            'hinweistext' => $this->text($z['Tel_Hinweistext'] ?? null),
        ], 'Tel');

        $this->uebertragen('Emailadressen', 'emailadressen', 'Email_ID', fn (array $z) => [
            'adresse' => $this->text($z['Email_Adresse'] ?? null) ?? throw new Abweisung('keine E-Mail-Adresse'),
            'dienstlich' => $this->ja($z['Email_Dienstlich'] ?? 0),
            'privat' => $this->ja($z['Email_Privat'] ?? 0),
            'verbandsadresse' => $this->ja($z['Email_VER'] ?? 0),
            'aktuell' => $this->ja($z['Email_Aktuell'] ?? 1),
            'newslettersperre' => $this->ja($z['Email_Newslettersperre'] ?? 0),
            'sperre_mitarbeiteraktualisierung' => $this->ja($z['Email_Sperre_Mitarbeiteraktualisierung'] ?? 0),
            'sperre_geburtstagsmails' => $this->ja($z['Email_Sperre_Geburtstagsmails'] ?? 0),
            'hinweistext' => $this->text($z['Email_Hinweistext'] ?? null),
        ], 'Email');

        $this->uebertragen('Konten', 'konten', 'Kto_ID', fn (array $z) => [
            'inhaber' => $this->text($z['Kto_Inhaber'] ?? null),
            'iban' => ($iban = $this->text($z['Kto_IBAN'] ?? null)) !== null ? strtoupper((string) preg_replace('/\s+/', '', $iban)) : null,
            'bic' => $this->text($z['Kto_BIC'] ?? null),
            'bank' => $this->text($z['Kto_Bank'] ?? null),
            'bank_ort' => $this->text($z['Kto_Bank_Ort'] ?? null),
            'bank_region' => $this->text($z['Kto_Bank_Region'] ?? null),
            'kontonummer' => $this->text($z['Kto_Nr'] ?? null),
            'blz' => $this->text($z['Kto_BLZ'] ?? null),
            'barkonto' => $this->ja($z['Kto_Barkonto'] ?? 0),
            'onlinebanking' => $this->ja($z['Kto_Onlinebanking'] ?? 0),
            'aktuell' => $this->ja($z['Kto_aktuell'] ?? 1),
            'zusatz' => $this->text($z['Kto_Zusatz'] ?? null),
        ], 'Kto');
    }

    private function zuordnungen(): void
    {
        foreach ([
            ['PersAdr', 'Adr_ID', 'adresse', 'adressen'], ['PersTel', 'Tel_ID', 'rufnummer', 'rufnummern'],
            ['PersEmail', 'Email_ID', 'emailadresse', 'emailadressen'], ['PersKto', 'Kto_ID', 'konto', 'konten'],
        ] as [$quelle, $kontaktspalte, $art, $kontakttabelle]) {
            $doppelt = [];
            $this->uebertragen($quelle, "{$art}_inhaber", "{$quelle}_ID", function (array $z) use ($quelle, $kontaktspalte, $art, $kontakttabelle, &$doppelt) {
                $kontakt = $this->zahl($z[$kontaktspalte] ?? null);
                if ($kontakt === null || ! isset($this->ids[$kontakttabelle][$kontakt])) {
                    throw new Abweisung("{$kontaktspalte} {$kontakt} nicht vorhanden");
                }
                $inhaber = null;
                foreach (self::INHABER as $spalte => [$typ, $tabelle]) {
                    $id = $this->zahl($z[$spalte] ?? null);
                    if ($id !== null && $id !== 0) {
                        if (! isset($this->ids[$tabelle][$id])) {
                            throw new Abweisung("{$spalte} {$id} nicht vorhanden");
                        }
                        $inhaber = [$typ, $id];
                        break;
                    }
                }
                if ($inhaber === null && $art === 'konto') {
                    // Konto der Freizeit (Munus 1: FZ_separates_Konto) und Standardkonto des Verbands (Datenbankeinstellungen)
                    if (($freizeit = $this->zahl($z['FZ_ID'] ?? null)) !== null) {
                        $this->freizeitKonten[$freizeit] ??= $kontakt;
                        throw new Abweisung('Zuordnung entfällt, das Konto wird als Konto der Freizeit übernommen');
                    }
                    if ($this->zahl($z['DE_ID'] ?? null) !== null) {
                        $this->standardkonto ??= $kontakt;
                        throw new Abweisung('Zuordnung entfällt, das Konto wird als Standardkonto übernommen');
                    }
                }
                if ($inhaber === null) {
                    $fremd = $this->zahl($z['FZ_ID'] ?? null) ? 'Freizeit' : ($this->zahl($z['DE_ID'] ?? null) ? 'Datenbankeinstellungen' : null);
                    throw new Abweisung(match ($fremd) {
                        'Freizeit' => 'gehört zu einer Freizeit; Freizeiten haben in Munus 2 keine eigenen Kontaktdaten',
                        null => 'kein Inhaber',
                        default => "gehört zu {$fremd}, folgt in einem späteren Schritt",
                    });
                }
                $schluessel = "{$kontakt}/{$inhaber[0]}/{$inhaber[1]}";
                if (isset($doppelt[$schluessel])) {
                    throw new Abweisung('doppelte Zuordnung');
                }
                $doppelt[$schluessel] = true;

                return [
                    "{$art}_id" => $kontakt,
                    'inhaber_typ' => $inhaber[0],
                    'inhaber_id' => $inhaber[1],
                    'zuordnung_quelle' => $this->text($z["{$quelle}_Quelle"] ?? null),
                    'zuordnung_hinweis' => $this->text($z["{$quelle}_Hinweistext"] ?? null),
                    'inaktuell' => $this->ja($z["{$quelle}_inaktuell"] ?? 0),
                    'inaktuell_seit' => $this->datum($z["{$quelle}_inaktuell_seit"] ?? null),
                ];
            }, $quelle);
        }
    }

    // ---------------------------------------------------------------- Verknüpfungen

    private function verknuepfungen(): void
    {
        $this->uebertragen('PersGmd', 'person_gemeinde', 'PersGmd_ID', fn (array $z) => [
            'person_id' => $this->verweis($z, 'Pers_ID', 'personen'),
            'gemeinde_id' => $this->verweis($z, 'Gmd_ID', 'gemeinden'),
            'mitglied' => $this->ja($z['PersGmd_Mitglied'] ?? 0),
            'mitglied_seit' => $this->datum($z['PersGmd_Mitglied_seit'] ?? null)?->toDateString(),
            'freundesliste' => $this->ja($z['PersGmd_Freundesliste'] ?? 0),
            'freundesliste_seit' => $this->datum($z['PersGmd_Freundesliste_seit'] ?? null)?->toDateString(),
            'dauerbesuch' => $this->ja($z['PersGmd_Dauerbesuch'] ?? 0),
            'sonstige_aufgabe' => $this->text($z['PersGmd_Sonstige_Aufgabe'] ?? null),
            'quelle' => $this->text($z['PersGmd_Quelle'] ?? null),
            'hinweistext' => $this->text($z['PersGmd_Hinweistext'] ?? null),
            'inaktuell' => $this->ja($z['PersGmd_inaktuell'] ?? 0),
            'inaktuell_seit' => $this->datum($z['PersGmd_inaktuell_seit'] ?? null)?->toDateString(),
        ]);

        $this->uebertragen('PersGmd_Mitarbeiter', 'person_gemeinde_aufgaben', 'PGMA_ID', fn (array $z) => [
            'person_gemeinde_id' => $this->verweis($z, 'PersGmd_ID', 'person_gemeinde'),
            'art' => $this->zahl($z['PGMA_Art'] ?? null) ?? throw new Abweisung('keine Art'),
            'funktion' => $this->zahl($z['PGMA_Funktion'] ?? null) ?? throw new Abweisung('keine Funktion'),
            'funktion_freitext' => $this->text($z['PGMA_Funktion_Freitext'] ?? null),
            'beginn' => $this->datum($z['PGMA_Beginn'] ?? null)?->toDateString(),
            'ende' => $this->datum($z['PGMA_Ende'] ?? null)?->toDateString(),
            'inaktuell' => $this->ja($z['PGMA_inaktuell'] ?? 0),
        ], 'PGMA');

        $this->uebertragen('PersVER', 'person_verband', 'PersVER_ID', fn (array $z) => [
            'person_id' => $this->verweis($z, 'Pers_ID', 'personen'),
            'verband_id' => $this->verweis($z, 'VER_ID', 'verbaende'),
            'arbeitsbereich' => $this->katalogwert(6, $z['PersVER_Arbeitsbereich'] ?? null, 'PersVER_Arbeitsbereich'),
            'funktion' => $this->katalogwert(7, $z['PersVER_Funktion'] ?? null, 'PersVER_Funktion'),
            'vorstand' => $this->ja($z['PersVER_Vorstand'] ?? 0),
            'hauptamtlich' => $this->ja($z['PersVER_Hauptamtlich'] ?? 0),
            'stundenzahl' => $this->zahl($z['PersVER_Hauptamtlich_Stundenzahl'] ?? null),
            'gewaehlt' => $this->ja($z['PersVER_gewählt'] ?? 0),
            'letzte_wahl' => $this->datum($z['PersVER_letzte_Wahl'] ?? null)?->toDateString(),
            'seit' => $this->datum($z['PersVER_aktuell_seit'] ?? null)?->toDateString(),
            'inaktuell' => $this->inaktuell($z, 'PersVER'),
            'inaktuell_seit' => $this->datum($z['PersVER_inaktuell_seit'] ?? null)?->toDateString(),
        ]);

        $this->uebertragen('PersJUR', 'person_jugendring', 'PersJUR_ID', fn (array $z) => [
            'person_id' => $this->verweis($z, 'Pers_ID', 'personen'),
            'jugendring_id' => $this->verweis($z, 'JUR_ID', 'jugendringe'),
            'funktion' => $this->katalogwert(39, $z['PersJUR_Funktion'] ?? null, 'PersJUR_Funktion'),
            'hauptamtlich' => $this->ja($z['PersJUR_Hauptamtlich'] ?? 0),
            'verbandsvertreter' => $this->ja($z['PersJUR_VER_Vertreter'] ?? 0),
            'vertreter_seit' => $this->datum($z['PersJUR_Vertreter_seit'] ?? null)?->toDateString(),
            'vertreter_bis' => $this->datum($z['PersJUR_Vertreter_bis'] ?? null)?->toDateString(),
            'zusatz' => $this->text($z['PersJUR_Zusatz'] ?? null),
            'inaktuell' => $this->inaktuell($z, 'PersJUR'),
        ]);

        $this->uebertragen('GmdJUR', 'gemeinde_jugendring', 'GmdJUR_ID', fn (array $z) => [
            'gemeinde_id' => $this->verweis($z, 'Gmd_ID', 'gemeinden'),
            'jugendring_id' => $this->verweis($z, 'JUR_ID', 'jugendringe'),
            'mitglied' => $this->ja($z['GmdJUR_ist_Mitglied'] ?? 0),
            'mitglied_seit' => $this->datum($z['GmdJUR_ist_Mitglied_seit'] ?? null)?->toDateString(),
            'mitgliedschaft_beantragt' => $this->ja($z['GmdJUR_Mitgliedschaft_beantragt'] ?? 0),
            'mitgliedschaft_beendet' => $this->ja($z['GmdJUR_Mitgliedschaft_beendet'] ?? 0),
            'beendet_seit' => $this->datum($z['GmdJUR_Mitgliedschaft_beendet_seit'] ?? null)?->toDateString(),
            'alleiniger_vertreter' => $this->ja($z['GmdJUR_alleiniger_Vertreter'] ?? 0),
            'weitere_vertreter' => $this->text($z['GmdJUR_weiterere_Vertreter'] ?? null),
            'hinweistext' => $this->text($z['GmdJUR_Hinweistext'] ?? null),
        ]);

        $this->uebertragen('OrgVerknüpfung', 'person_organisation', 'OrgVer_ID', fn (array $z) => [
            'person_id' => $this->verweis($z, 'Pers_ID', 'personen'),
            'organisation_id' => $this->verweis($z, 'Org_ID', 'organisationen'),
            'art' => $this->zahl($z['OrgVer_Art'] ?? null),
            'zusatz' => $this->text($z['OrgVer_Zusatz'] ?? null),
            'inaktuell' => $this->inaktuell($z, 'OrgVer'),
        ], 'OrgVer');

        $this->beziehungen();
    }

    /** Beziehungen als Paare; fehlende Gegenstücke werden ergänzt. */
    private function beziehungen(): void
    {
        $paare = [];
        $this->uebertragen('PersPers', 'person_beziehungen', 'PersPers_ID', function (array $z) use (&$paare) {
            $person = $this->verweis($z, 'Pers_ID', 'personen');
            $bezugsperson = $this->verweis($z, 'Pers_ID_Bezugsperson', 'personen');
            $beziehung = $this->zahl($z['PersPers_Beziehung'] ?? null);
            if ($person === $bezugsperson) {
                throw new Abweisung('Beziehung zu sich selbst');
            }
            if (PersonBeziehung::gedreht($beziehung) === null) {
                throw new Abweisung('keine gültige Beziehung ('.($beziehung ?? 'leer').')');
            }
            if (isset($paare["{$person}/{$bezugsperson}"])) {
                throw new Abweisung('Beziehung doppelt');
            }
            $paare["{$person}/{$bezugsperson}"] = true;

            return [
                'person_id' => $person,
                'bezugsperson_id' => $bezugsperson,
                'beziehung' => $beziehung,
                'hinweistext' => $this->text($z['PersPers_Hinweistext'] ?? null),
                'inaktuell' => $this->ja($z['PersPers_inaktuell'] ?? 0),
                'inaktuell_seit' => $this->datum($z['PersPers_inaktuell_seit'] ?? null)?->toDateString(),
            ];
        });

        $ergaenzt = 0;
        $fehlend = DB::table('person_beziehungen as b')
            ->whereNotExists(fn ($q) => $q->from('person_beziehungen as g')
                ->whereColumn('g.person_id', 'b.bezugsperson_id')->whereColumn('g.bezugsperson_id', 'b.person_id'))
            ->get();
        foreach ($fehlend as $b) {
            DB::table('person_beziehungen')->insert([
                'person_id' => $b->bezugsperson_id, 'bezugsperson_id' => $b->person_id,
                'beziehung' => PersonBeziehung::gedreht((int) $b->beziehung), 'hinweistext' => $b->hinweistext,
                'inaktuell' => $b->inaktuell, 'inaktuell_seit' => $b->inaktuell_seit,
                'angelegt_am' => $this->jetzt, 'geaendert_am' => $this->jetzt,
            ]);
            $ergaenzt++;
        }
        if ($ergaenzt > 0) {
            $this->bericht->hinweis("PersPers: {$ergaenzt} fehlende Gegenstücke von Beziehungen ergänzt");
        }
    }

    // ---------------------------------------------------------------- Freizeiten

    /** Aufgaben der Mitarbeiter: Ja/Nein-Feld in PersFZ => Wert in Katalog 49 */
    private const AUFGABEN = ['PersFZ_Freizeitleiter' => 10, 'PersFZ_Kassierer' => 20, 'PersFZ_Materialwart' => 30, 'PersFZ_Küche' => 40];

    /** @var array<int, int> FZ_ID => Kto_ID, Konto der Freizeit */
    private array $freizeitKonten = [];

    /** Kto_ID des Kontos aus den Datenbankeinstellungen */
    private ?int $standardkonto = null;

    /** @var array<int, int> PersFZ_ID => FZ_ID, für Qualifikationen */
    private array $anmeldungFreizeit = [];

    /** Konto der Freizeit: zugeordnet über PersKto oder mit FZ_ID in den Konten selbst */
    private function freizeitkonto(int $freizeit): ?int
    {
        if (isset($this->freizeitKonten[$freizeit])) {
            return $this->freizeitKonten[$freizeit];
        }
        foreach ($this->daten['Konten'] ?? [] as $konto) {
            $id = $this->zahl($konto['Kto_ID'] ?? null);
            if ($this->zahl($konto['FZ_ID'] ?? null) === $freizeit && $id !== null && isset($this->ids['konten'][$id])) {
                return $id;
            }
        }

        return null;
    }

    private function freizeiten(): void
    {
        $this->uebertragen('Freizeiten', 'freizeiten', 'FZ_ID', function (array $z) {
            $land = $z['FZ_Land'] ?? null;
            $erforderlich = $z['FZ_Führungszeugnis_erforderlich'] ?? null;

            return [
                'titel' => $this->text($z['FZ_Titel'] ?? null) ?? throw new Abweisung('kein Titel'),
                'titel_zusatz' => $this->text($z['FZ_Titel_Zusatz'] ?? null),
                'titel_geschlecht' => $this->text($z['FZ_Titel_Geschlecht'] ?? null),
                'art' => $this->zahl($z['FZ_Art'] ?? null),
                'status' => $this->zahl($z['FZ_Status'] ?? null) ?? 1,
                'verband_id' => $this->verweisOder($z, 'VER_ID', 'verbaende', 'Freizeiten'),
                'beginn' => $this->datum($z['FZ_Beginn'] ?? null),
                'ende' => $this->datum($z['FZ_Ende'] ?? null),
                'anmeldeschluss' => $this->datum($z['FZ_Anmeldeschluss'] ?? null)?->toDateString(),
                'ort' => $this->text($z['FZ_Ort'] ?? null),
                'land' => is_numeric($land) ? (int) $land : $this->katalogwert(10, $land, 'Freizeiten.FZ_Land'),
                'abfahrtsort' => $this->text($z['FZ_Abfahrtsort'] ?? null),
                'anreise' => $this->text($z['FZ_Anreise'] ?? null),
                'altersgruppe' => $this->text($z['FZ_Altersgruppe'] ?? null),
                'alter_min' => $this->zahl($z['FZ_Alter_min'] ?? null),
                'alter_max' => $this->zahl($z['FZ_Alter_max'] ?? null),
                'teilnehmer_min' => $this->zahl($z['FZ_TN_min'] ?? null),
                'teilnehmer_max' => $this->zahl($z['FZ_TN_max'] ?? null),
                'geschlecht_egal' => $this->ja($z['FZ_TN_Geschlecht_egal'] ?? 1),
                'teilnehmer_max_maennlich' => $this->zahl($z['FZ_TN_max_männlich'] ?? null),
                'teilnehmer_max_weiblich' => $this->zahl($z['FZ_TN_max_weiblich'] ?? null),
                'preis' => $this->betrag($z['FZ_Preis'] ?? null) ?? 0,
                'anzahlung' => $this->betrag($z['FZ_Anzahlung'] ?? null) ?? 0,
                'mitarbeiterpreis' => $this->betrag($z['FZ_Mitarbeiterpreis'] ?? null) ?? 0,
                'fruehbucherrabatt' => $this->ja($z['FZ_Frühbucherrabatt'] ?? 0),
                'fruehbucherrabatt_bis' => $this->datum($z['FZ_Frühbucherrabatt_Datum'] ?? null)?->toDateString(),
                'fruehbucherpreis' => $this->betrag($z['FZ_Frühbucherrabatt_Preis'] ?? null),
                'gruppenrabatt' => $this->ja($z['FZ_Gruppenrabatt'] ?? 0),
                'gruppenpreis' => $this->betrag($z['FZ_Gruppenrabatt_Preis'] ?? null),
                'preis_hinweis' => $this->text($z['FZ_Preis_Info'] ?? null),
                'leitung' => $this->kuerzen($z['FZ_Leitung'] ?? null, 100),
                'beschreibung' => $this->text($z['FZ_Beschreibung'] ?? null),
                'leistungen' => $this->kuerzen($z['FZ_Leistungen'] ?? null, 255),
                'leistungen_extern' => $this->kuerzen($z['FZ_Leistungen_extern'] ?? null, 255),
                'bestaetigungsart' => $this->zahl($z['FZ_Bestätigungsart'] ?? null),
                'logo' => $this->zahl($z['FZ_Logo'] ?? null),
                'veroeffentlichung' => $this->zahl($z['FZ_Profil'] ?? null),
                'gruppen' => $this->ja($z['FZ_Gruppen'] ?? 0),
                'schwimmbadbesuch' => $this->ja($z['FZ_Schwimmbadbesuch'] ?? 1),
                'fuehrungszeugnis_erforderlich' => is_numeric($erforderlich) || is_string($erforderlich) ? $this->ja($erforderlich) : null,
                'konto_id' => $this->ja($z['FZ_separates_Konto'] ?? 0) ? $this->freizeitkonto((int) $z['FZ_ID']) : null,
            ];
        }, 'FZ');

        $doppelt = [];
        $this->uebertragen('FZVER', 'freizeit_verband', 'FZVER_ID', function (array $z) use (&$doppelt) {
            $zeile = ['freizeit_id' => $this->verweis($z, 'FZ_ID', 'freizeiten'), 'verband_id' => $this->verweis($z, 'VER_ID', 'verbaende')];
            if (isset($doppelt[$schluessel = implode('/', $zeile)])) {
                throw new Abweisung('doppelte Zuordnung');
            }
            $doppelt[$schluessel] = true;

            return $zeile + ['angelegt_am' => $this->datum($z['FZVER_Anlagedatum'] ?? null) ?? $this->jetzt, 'geaendert_am' => $this->jetzt,
                'angelegt_von' => $this->bearbeiter($z, 'FZVER')['angelegt_von'], 'geaendert_von' => null];
        }, mitZeitstempel: false);

        $this->uebertragen('Freizeitoptionen', 'freizeitoptionen', 'FZO_ID', fn (array $z) => [
            'freizeit_id' => $this->verweis($z, 'FZ_ID', 'freizeiten'),
            'titel' => $this->text($z['FZO_Titel'] ?? null) ?? throw new Abweisung('kein Titel'),
            'beschreibung' => $this->kuerzen($z['FZO_Beschreibung'] ?? null, 255),
            'anzahl_pro_person' => max(1, $this->zahl($z['FZO_Anzahl_pro_Person'] ?? null) ?? 1),
            'vorlage' => $this->ja($z['FZO_Vorlage'] ?? 0),
            'aktuell' => $this->ja($z['FZO_aktuell'] ?? 1),
        ], 'FZO');

        $this->uebertragen('Ressourcen', 'ressourcen', 'Res_ID', function (array $z) {
            $option = $this->zahl($z['FZO_ID'] ?? null);
            if ($option !== null && $option !== 0 && ! isset($this->ids['freizeitoptionen'][$option])) {
                throw new Abweisung("FZO_ID {$option} nicht vorhanden");
            }

            return [
                'freizeit_id' => $this->verweis($z, 'FZ_ID', 'freizeiten'),
                'freizeitoption_id' => $option ?: null,
                'kategorie' => $this->zahl($z['Res_Kategorie'] ?? null) ?? ($option ? 200 : 100),
                'titel' => $this->kuerzen($z['Res_Titel'] ?? null, 250) ?? throw new Abweisung('kein Titel'),
                'beschreibung' => $this->kuerzen($z['Res_Beschreibung'] ?? null, 255),
                'sortierung' => $this->zahl($z['Res_Sortierung'] ?? null) ?? 0,
                'zielgruppe' => $this->zahl($z['Res_Zielgruppe'] ?? null) ?? 7,
                'max_gesamt' => $this->zahl($z['Res_max_gesamt'] ?? null) ?: null,
                'geschlecht_egal' => $this->ja($z['Res_Geschlecht_egal'] ?? 1),
                'max_maennlich' => $this->zahl($z['Res_max_männlich'] ?? null) ?: null,
                'max_weiblich' => $this->zahl($z['Res_max_weiblich'] ?? null) ?: null,
                'nur_maennlich' => $this->ja($z['Res_nur_männlich'] ?? 0),
                'nur_weiblich' => $this->ja($z['Res_nur_weiblich'] ?? 0),
                'person_id' => $this->verweisOder($z, 'Pers_ID', 'personen', 'Ressourcen'),
                'gemeinde_id' => $this->verweisOder($z, 'Gmd_ID', 'gemeinden', 'Ressourcen'),
                'aufpreis' => $this->betrag($z['Res_Buchung_Betrag'] ?? null) ?? 0,
                'aktuell' => $this->ja($z['Res_aktuell'] ?? 1),
            ];
        }, 'Res');
    }

    private function anmeldungen(): void
    {
        $doppelt = [];
        $this->uebertragen('PersFZ', 'anmeldungen', 'PersFZ_ID', function (array $z) use (&$doppelt) {
            $person = $this->verweis($z, 'Pers_ID', 'personen');
            $freizeit = $this->verweis($z, 'FZ_ID', 'freizeiten');
            if (isset($doppelt["{$freizeit}/{$person}"])) {
                throw new Abweisung('Person bei dieser Freizeit doppelt angemeldet');
            }
            $doppelt["{$freizeit}/{$person}"] = true;
            $this->anmeldungFreizeit[(int) $z['PersFZ_ID']] = $freizeit;

            $aufgaben = [];
            foreach (self::AUFGABEN as $feld => $wert) {
                if ($this->ja($z[$feld] ?? 0)) {
                    $aufgaben[] = $wert;
                }
            }
            $angemeldet = $this->datum($z['PersFZ_Anmeldedatum'] ?? null);
            $zeit = $this->datum($z['PersFZ_Anmeldezeit'] ?? null);
            if ($angemeldet !== null && $zeit !== null) {
                $angemeldet->setTime($zeit->hour, $zeit->minute, $zeit->second);
            }

            return [
                'person_id' => $person,
                'freizeit_id' => $freizeit,
                'status' => $this->zahl($z['PersFZ_Status_Person'] ?? null) ?? 100,
                'aufgaben' => $aufgaben === [] ? null : json_encode($aufgaben),
                'angemeldet_am' => $angemeldet,
                'warteliste' => $this->ja($z['PersFZ_Warteliste'] ?? 0),
                'absage' => $this->ja($z['PersFZ_Absage'] ?? 0),
                'absage_am' => $this->datum($z['PersFZ_Absage_Datum'] ?? null)?->toDateString(),
                'absage_grund' => $this->kuerzen($z['PersFZ_Absage_Grund'] ?? null, 255),
                'stornierung' => $this->ja($z['PersFZ_Stornierung'] ?? 0),
                'stornierung_am' => $this->datum($z['PersFZ_Stornierung_am'] ?? null)?->toDateString(),
                'stornierung_bestaetigt_am' => $this->datum($z['PersFZ_Stornierung_bestätigt_am'] ?? null)?->toDateString(),
                'spaetere_anreise' => $this->datum($z['PersFZ_spätere_Anreise'] ?? null),
                'fruehere_abreise' => $this->datum($z['PersFZ_frühere_Abreise'] ?? null),
                'teilnahmebestaetigung' => $this->ja($z['PersFZ_Teilnahmebestätigung'] ?? 0),
                'teilnahmebestaetigung_am' => $this->datum($z['PersFZ_Teilnahmebestätigung_Datum'] ?? null)?->toDateString(),
                'teilnahmebestaetigung_per_post' => $this->ja($z['PersFZ_Teilnahmebestätigung_per_Post'] ?? 0),
                'freizeitbrief' => $this->ja($z['PersFZ_Freizeitbrief_verschickt'] ?? 0),
                'freizeitbrief_am' => $this->datum($z['PersFZ_Freizeitbrief_verschickt_am'] ?? null)?->toDateString(),
                'elternbestaetigung' => $this->ja($z['PersFZ_Elternbestätigung'] ?? 0),
                'elternbestaetigung_angefordert_am' => $this->datum($z['PersFZ_Elternbestätigung_angefordert_am'] ?? null)?->toDateString(),
                'mahnstufe' => $this->ja($z['PersFZ_Zahlung_angemahnt'] ?? 0) ? 1 : 0,
                'angemahnt_am' => $this->datum($z['PersFZ_Datum_Mahnung'] ?? null)?->toDateString(),
                'gruppenanmeldung' => $this->ja($z['PersFZ_Gruppenanmeldung'] ?? 0),
                'gruppenanmeldung_durch' => $this->kuerzen($z['PersFZ_Gruppenanmeldung_durch'] ?? null, 255),
                'aufmerksam' => $this->zahl($z['PersFZ_Aufmerksam'] ?? null),
                'quelle' => $this->kuerzen($z['PersFZ_Quelle'] ?? null, 255),
                'hinweistext' => $this->kuerzen($z['PersFZ_Hinweistext'] ?? null, 255),
                'anwesend' => $this->ja($z['PersFZ_TN_anwesend'] ?? 0),
            ];
        }, 'PersFZ');

        $doppelt = [];
        $this->uebertragen('PersFZRes', 'anmeldung_ressource', 'PersFZRes_ID', function (array $z) use (&$doppelt) {
            $zeile = ['anmeldung_id' => $this->verweis($z, 'PersFZ_ID', 'anmeldungen'), 'ressource_id' => $this->verweis($z, 'Res_ID', 'ressourcen')];
            if (isset($doppelt[$schluessel = implode('/', $zeile)])) {
                throw new Abweisung('doppelte Zuordnung');
            }
            $doppelt[$schluessel] = true;

            return $zeile + [
                'hinweistext' => $this->kuerzen($z['PersFZRes_Hinweistext'] ?? null, 255),
                'inaktuell' => $this->ja($z['PersFZRes_inaktuell'] ?? 0),
                'inaktuell_seit' => $this->datum($z['PersFZRes_inaktuell_seit'] ?? null)?->toDateString(),
            ];
        }, 'PersFZRes');
    }

    /** Führungszeugnisse (verschlüsselt, danach Löschfristen) und Qualifikationen. */
    private function fuehrungszeugnisse(): void
    {
        $this->uebertragen('Führungszeugnisse', 'fuehrungszeugnisse', 'FÜZ_ID', function (array $z) {
            $durch = $this->text($z['FÜZ_eingesehen_durch'] ?? null);
            $hinweis = $this->text($z['FÜZ_Hinweistext'] ?? null);
            $verurteilung = $z['FÜZ_72a_Abs1_SGB_8'] ?? null;

            return [
                'person_id' => $this->verweis($z, 'Pers_ID', 'personen'),
                'verband_id' => $this->verweisOder($z, 'VER_ID', 'verbaende', 'Führungszeugnisse'),
                'ausgestellt_am' => $this->datum($z['FÜZ_Ausstellungsdatum'] ?? null)?->toDateString() ?? throw new Abweisung('kein Ausstellungsdatum'),
                'eingesehen_am' => $this->datum($z['FÜZ_eingesehen_am'] ?? null)?->toDateString(),
                'eingesehen_durch' => $durch !== null ? Crypt::encryptString($durch) : null,
                'verurteilung' => $verurteilung !== null ? Crypt::encryptString($this->ja($verurteilung) ? '1' : '0') : null,
                'hinweistext' => $hinweis !== null ? Crypt::encryptString($hinweis) : null,
            ];
        }, 'FÜZ');

        $this->uebertragen('Qualifikationen', 'qualifikationen', 'QF_ID', function (array $z) {
            $anmeldung = $this->zahl($z['PersFZ_ID'] ?? null);

            return [
                'person_id' => $this->verweis($z, 'Pers_ID', 'personen'),
                'art' => $this->zahl($z['QF_Art'] ?? null) ?? throw new Abweisung('keine Art'),
                'stufe' => $this->zahl($z['QF_Stufe'] ?? null),
                'verband_id' => $this->verweisOder($z, 'VER_ID', 'verbaende', 'Qualifikationen'),
                // Munus 1 verweist auf die Anmeldung, Munus 2 auf die Freizeit
                'freizeit_id' => $anmeldung ? ($this->anmeldungFreizeit[$anmeldung] ?? null) : null,
                'gueltig_von' => $this->datum($z['QF_gültig_von'] ?? null)?->toDateString(),
                'gueltig_bis' => $this->datum($z['QF_gültig_bis'] ?? null)?->toDateString(),
                'hinweistext' => $this->kuerzen($z['QF_Hinweistext'] ?? null, 255),
            ];
        }, 'QF');

        // § 72a Abs. 5 SGB VIII: Was schon gelöscht sein müsste, kommt gar nicht erst an.
        $faellig = Fuehrungszeugnis::faellige();
        if ($faellig->isNotEmpty()) {
            DB::table('fuehrungszeugnisse')->whereIn('id', $faellig->modelKeys())->delete();
            $this->bericht->hinweis("Führungszeugnisse: {$faellig->count()} nach Ablauf der Löschfrist sofort gelöscht");
        }
    }

    /** Verweis, der fehlen darf; ein unbekannter Verweis wird leer gelassen und im Bericht genannt. */
    private function verweisOder(array $z, string $spalte, string $tabelle, string $quelle): ?int
    {
        $id = $this->zahl($z[$spalte] ?? null);
        if ($id === null || $id === 0) {
            return null;
        }
        if (! isset($this->ids[$tabelle][$id])) {
            $praefix = array_key_first($z);
            $this->bericht->hinweis("{$quelle} ID ".($z[$praefix] ?? '?').": {$spalte} {$id} nicht vorhanden, leer gelassen");

            return null;
        }

        return $id;
    }

    private function betrag(mixed $wert): ?float
    {
        return is_numeric($wert) ? round((float) $wert, 2) : null;
    }

    private function kuerzen(mixed $wert, int $laenge): ?string
    {
        $text = $this->text($wert);

        return $text === null ? null : mb_substr($text, 0, $laenge);
    }

    /** ID aus einer Verweisspalte, die in der Zieltabelle vorhanden sein muss. */
    private function verweis(array $z, string $spalte, string $tabelle): int
    {
        $id = $this->zahl($z[$spalte] ?? null);
        if ($id === null || ! isset($this->ids[$tabelle][$id])) {
            throw new Abweisung("{$spalte} ".($id ?? 'leer').' nicht vorhanden');
        }

        return $id;
    }

    /** Munus 1 führt teils „aktuell“, teils „inaktuell“ (oder beides); fehlt „aktuell“, gilt es als aktuell. */
    private function inaktuell(array $z, string $praefix): bool
    {
        $aktuell = $z["{$praefix}_aktuell"] ?? null;

        return $this->ja($z["{$praefix}_inaktuell"] ?? 0) || ($aktuell !== null && ! $this->ja($aktuell));
    }

    // ---------------------------------------------------------------- Hilfen

    /**
     * Überträgt eine Tabelle Zeile für Zeile (in Blöcken), mit derselben ID.
     *
     * @param  callable(array<string, mixed>): array<string, mixed>  $abbildung
     */
    private function uebertragen(string $quelle, string $ziel, string $idSpalte, callable $abbildung, ?string $praefix = null, bool $mitZeitstempel = true): void
    {
        $block = [];
        foreach ($this->daten[$quelle] ?? [] as $z) {
            $id = $this->zahl($z[$idSpalte] ?? null);
            try {
                if ($id === null) {
                    throw new Abweisung('keine ID');
                }
                if (isset($this->ids[$ziel][$id])) {
                    throw new Abweisung('ID doppelt');
                }
                $zeile = ['id' => $id, ...$abbildung($z)];
            } catch (Abweisung $abweisung) {
                $this->bericht->abweisen($quelle, $id ?? '?', $abweisung->getMessage());

                continue;
            }
            if ($mitZeitstempel) {
                $zeile += $this->zeitstempel($z, $praefix ?? $quelle);
                $zeile += $this->bearbeiter($z, $praefix ?? $quelle);
            }
            $block[] = $zeile;
            $this->ids[$ziel][$id] = true;
            if (count($block) >= 500) {
                DB::table($ziel)->insert($block);
                $this->bericht->uebernommen($quelle, count($block));
                $block = [];
            }
        }
        if ($block !== []) {
            DB::table($ziel)->insert($block);
            $this->bericht->uebernommen($quelle, count($block));
        }
    }

    /** @return array{angelegt_am: Carbon, geaendert_am: Carbon} */
    private function zeitstempel(array $z, string $praefix): array
    {
        $angelegt = $this->datum($z["{$praefix}_Anlagedatum"] ?? null) ?? $this->jetzt;

        $geaendert = $z["{$praefix}_Letzte_Änderung"] ?? $z["{$praefix}_letzte_Änderung"] ?? null;

        return ['angelegt_am' => $angelegt, 'geaendert_am' => $this->datum($geaendert) ?? $angelegt];
    }

    /** @return array{angelegt_von: int|null, geaendert_von: int|null} */
    private function bearbeiter(array $z, string $praefix): array
    {
        $id = fn (mixed $wert): ?int => ($w = $this->zahl($wert)) !== null && isset($this->benutzerIds[$w]) ? $w : null;

        return [
            'angelegt_von' => $id($z["{$praefix}_angelegt_durch"] ?? null),
            'geaendert_von' => $id($z["{$praefix}_geändert_durch"] ?? null),
        ];
    }

    private function text(mixed $wert): ?string
    {
        if ($wert === null || $wert === SqlSkript::JETZT) {
            return null;
        }
        $wert = trim((string) $wert);

        return $wert === '' ? null : $wert;
    }

    private function zahl(mixed $wert): ?int
    {
        return is_numeric($wert) ? (int) $wert : null;
    }

    private function ja(mixed $wert): bool
    {
        return is_numeric($wert) ? (int) $wert !== 0 : in_array(strtolower((string) $wert), ['true', 'wahr'], true);
    }

    private function datum(mixed $wert): ?Carbon
    {
        if ($wert === SqlSkript::JETZT) {
            return $this->jetzt->copy();
        }
        if (! is_string($wert) || trim($wert) === '') {
            return null;
        }
        try {
            return Carbon::parse(str_replace('T', ' ', $wert));
        } catch (Throwable) {
            return null;
        }
    }
}

<?php

namespace App\Stammdaten;

use App\Datenschutz\Dubletten;
use App\Models\Adresse;
use App\Models\Emailadresse;
use App\Models\Person;
use App\Models\Protokolleintrag;
use App\Models\Rufnummer;
use Carbon\CarbonImmutable;
use DateTimeInterface;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\MorphToMany;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use OpenSpout\Reader\CSV\Options as CsvOptionen;
use OpenSpout\Reader\CSV\Reader as CsvLeser;
use OpenSpout\Reader\XLSX\Reader as XlsxLeser;
use RuntimeException;
use Throwable;

/**
 * Import von Personen aus Excel oder CSV (Munus 1: Formular „Excelimport“ mit fester Vorlage).
 * Statt der festen Vorlage werden die Spalten zugeordnet; Überschriften wie in Munus 1
 * (Pers_Nachname, Adr_PLZ …) oder gängige Bezeichnungen werden erkannt.
 *
 * - Das Geschlecht wird aus der Angabe gelesen (m, w, Herr, Frau …); fehlt sie, wird es aus den
 *   Vornamen der schon erfassten Personen geschlossen (Munus 1: Tabelle „Vornamen“ der
 *   Zentraldatei).
 * - Straße mit Hausnummer und „PLZ Ort“ in einer Spalte werden getrennt.
 * - Personen, die es schon gibt (gleicher Name und Geburtstag, siehe Dubletten), werden nicht
 *   angelegt. Kontaktdaten werden wie bei der Übernahme von Onlineanmeldungen zugeordnet: ein
 *   gleiches vorhandenes Kontaktdatum wird verknüpft, sonst neu angelegt.
 * - Auf Wunsch werden alle Personen des Imports einer Gemeinde oder Organisation zugeordnet
 *   (Importzuordnung), auch schon vorhandene, wenn es genau eine gleiche Person gibt.
 */
final class Personenimport
{
    public const QUELLE = 'Import';

    public const HOECHSTENS = 5000;

    /** Felder der Zuordnung => Bezeichnung */
    public const FELDER = [
        'nachname' => 'Nachname',
        'vorname' => 'Vorname',
        'geburtsdatum' => 'Geburtsdatum',
        'geschlecht' => 'Geschlecht oder Anrede',
        'strasse' => 'Straße (auch mit Hausnummer)',
        'hausnummer' => 'Hausnummer',
        'plz' => 'PLZ (auch mit Ort)',
        'ort' => 'Ort',
        'telefon' => 'Telefon',
        'mobil' => 'Mobilnummer',
        'email' => 'E-Mail-Adresse',
        'hinweistext' => 'Hinweistext',
    ];

    /** Erkannte Überschriften (klein, nur Buchstaben und Ziffern) je Feld */
    private const UEBERSCHRIFTEN = [
        'nachname' => ['nachname', 'name', 'familienname', 'persnachname', 'lastname'],
        'vorname' => ['vorname', 'rufname', 'persvorname', 'firstname'],
        'geburtsdatum' => ['geburtsdatum', 'geburtstag', 'gebdat', 'gebdatum', 'geboren', 'persgeburtsdatum', 'birthday'],
        'geschlecht' => ['geschlecht', 'anrede', 'persgeschlecht', 'gender'],
        'strasse' => ['strasse', 'straße', 'strassenr', 'straßenr', 'strasseundhausnummer', 'straßeundhausnummer', 'anschrift', 'adrstraße', 'adrstrasse'],
        'hausnummer' => ['hausnummer', 'hausnr', 'nr', 'adrnrvon'],
        'plz' => ['plz', 'postleitzahl', 'plzort', 'adrplz'],
        'ort' => ['ort', 'wohnort', 'stadt', 'adrort'],
        'telefon' => ['telefon', 'tel', 'telefonnummer', 'rufnummer', 'festnetz', 'telrufnummer'],
        'mobil' => ['mobil', 'handy', 'mobilnummer', 'mobiltelefon'],
        'email' => ['email', 'mail', 'emailadresse', 'mailadresse', 'emailadresse'],
        'hinweistext' => ['hinweis', 'hinweistext', 'bemerkung', 'notiz', 'pershinweistext'],
    ];

    /** @var array<string, int>|null Vorname (klein) => Geschlecht */
    private ?array $vornamen = null;

    /**
     * Liest die erste Tabelle einer XLSX- oder CSV-Datei: erste Zeile Überschriften.
     *
     * @return array{kopf: list<string>, zeilen: list<list<string|null>>}
     */
    public static function lesen(string $pfad, string $dateiname): array
    {
        $endung = mb_strtolower(pathinfo($dateiname, PATHINFO_EXTENSION));
        if ($endung === 'csv' || $endung === 'txt') {
            $optionen = new CsvOptionen;
            $optionen->FIELD_DELIMITER = self::trennzeichen($pfad);
            $optionen->ENCODING = self::istUtf8($pfad) ? 'UTF-8' : 'Windows-1252';
            $leser = new CsvLeser($optionen);
        } elseif ($endung === 'xlsx') {
            $leser = new XlsxLeser;
        } else {
            throw new RuntimeException('Bitte eine Excel-Datei (XLSX) oder eine CSV-Datei wählen.');
        }

        $kopf = null;
        $zeilen = [];
        try {
            $leser->open($pfad);
            foreach ($leser->getSheetIterator() as $blatt) {
                foreach ($blatt->getRowIterator() as $zeile) {
                    $werte = array_map(fn (mixed $w): ?string => self::wert($w), $zeile->toArray());
                    if ($kopf === null) {
                        $kopf = array_map(fn (?string $w): string => trim((string) $w), $werte);

                        continue;
                    }
                    if (array_filter($werte, fn (?string $w): bool => $w !== null) === []) {
                        continue;
                    }
                    if (count($zeilen) >= self::HOECHSTENS) {
                        throw new RuntimeException('Die Datei hat mehr als '.self::HOECHSTENS.' Zeilen. Bitte in kleineren Teilen einlesen.');
                    }
                    $zeilen[] = $werte;
                }
                break;
            }
        } finally {
            $leser->close();
        }
        if ($kopf === null || $zeilen === []) {
            throw new RuntimeException('Die Datei enthält keine Daten (erste Zeile: Überschriften, darunter je Person eine Zeile).');
        }
        $kopf = str_starts_with($kopf[0], "\u{FEFF}") ? [mb_substr($kopf[0], 1), ...array_slice($kopf, 1)] : $kopf;

        return ['kopf' => $kopf, 'zeilen' => $zeilen];
    }

    /**
     * Vorschlag: Feld => Spaltennummer, aus den Überschriften.
     *
     * @param  list<string>  $kopf
     * @return array<string, int>
     */
    public static function zuordnungVorschlagen(array $kopf): array
    {
        $vorschlag = [];
        foreach ($kopf as $nummer => $ueberschrift) {
            $schluessel = preg_replace('/[^a-z0-9ß]/u', '', mb_strtolower(str_replace(['ä', 'ö', 'ü', 'Ä', 'Ö', 'Ü'], ['ae', 'oe', 'ue', 'ae', 'oe', 'ue'], $ueberschrift)));
            foreach (self::UEBERSCHRIFTEN as $feld => $namen) {
                if (! isset($vorschlag[$feld]) && in_array($schluessel, $namen, true)) {
                    $vorschlag[$feld] = $nummer;
                    break;
                }
            }
        }

        return $vorschlag;
    }

    /**
     * Bereitet die Zeilen auf und prüft sie.
     *
     * @param  list<list<string|null>>  $zeilen
     * @param  array<string, int|string|null>  $zuordnung  Feld => Spaltennummer
     * @return list<array{zeile: int, daten: array<string, mixed>, geschlecht_aus: string|null, dubletten: list<int>, fehler: list<string>, hinweise: list<string>}>
     */
    public function pruefen(array $zeilen, array $zuordnung): array
    {
        $ergebnis = [];
        $schonGesehen = [];
        foreach ($zeilen as $index => $zeile) {
            $roh = [];
            foreach (self::FELDER as $feld => $_) {
                $spalte = $zuordnung[$feld] ?? null;
                $roh[$feld] = $spalte === null || $spalte === '' ? null : self::text($zeile[(int) $spalte] ?? null);
            }
            $ergebnis[] = $this->zeilePruefen($index + 2, $roh, $schonGesehen);
        }

        return $ergebnis;
    }

    /**
     * @param  array<string, string|null>  $roh
     * @param  array<string, int>  $schonGesehen
     * @return array{zeile: int, daten: array<string, mixed>, geschlecht_aus: string|null, dubletten: list<int>, fehler: list<string>, hinweise: list<string>}
     */
    private function zeilePruefen(int $nummer, array $roh, array &$schonGesehen): array
    {
        $fehler = [];
        $hinweise = [];
        $daten = ['nachname' => $roh['nachname'], 'vorname' => $roh['vorname'], 'hinweistext' => $roh['hinweistext']];
        if ($daten['nachname'] === null) {
            $fehler[] = 'Nachname fehlt';
        }

        $daten['geburtsdatum'] = null;
        if ($roh['geburtsdatum'] !== null) {
            $daten['geburtsdatum'] = self::datum($roh['geburtsdatum']);
            if ($daten['geburtsdatum'] === null) {
                $hinweise[] = "Geburtsdatum „{$roh['geburtsdatum']}“ nicht lesbar";
            }
        }

        $geschlechtAus = null;
        $daten['geschlecht'] = self::geschlechtAusAngabe($roh['geschlecht']);
        if ($daten['geschlecht'] !== null) {
            $geschlechtAus = 'Angabe';
        } elseif (($ausVorname = $this->geschlechtAusVorname($daten['vorname'])) !== null) {
            $daten['geschlecht'] = $ausVorname;
            $geschlechtAus = 'Vorname';
        }

        $daten += self::adresse($roh['strasse'], $roh['hausnummer'], $roh['plz'], $roh['ort']);
        if ($daten['strasse'] !== null && ($daten['plz'] === null || $daten['ort'] === null)) {
            $hinweise[] = 'Anschrift unvollständig, wird nicht übernommen';
        }

        foreach (['telefon', 'mobil'] as $art) {
            $daten[$art] = $roh[$art] !== null ? self::rufnummer($roh[$art]) : null;
        }
        $daten['email'] = null;
        if ($roh['email'] !== null) {
            if (filter_var($roh['email'], FILTER_VALIDATE_EMAIL)) {
                $daten['email'] = mb_strtolower($roh['email']);
            } else {
                $hinweise[] = "E-Mail-Adresse „{$roh['email']}“ ungültig, wird nicht übernommen";
            }
        }

        $dubletten = [];
        if ($daten['nachname'] !== null) {
            // Ohne Geburtsdatum genügt der gleiche Name, damit nichts doppelt angelegt wird
            $dubletten = $daten['geburtsdatum'] !== null
                ? array_map(fn (Person $p): int => $p->id, Dubletten::gleichePersonen($daten['nachname'], $daten['vorname'], $daten['geburtsdatum']))
                : Person::query()->nichtAnonymisiert()->where('nachname', $daten['nachname'])->where('vorname', (string) $daten['vorname'])
                    ->orderBy('id')->pluck('id')->all();
            $schluessel = mb_strtolower($daten['nachname'].'|'.$daten['vorname'].'|'.$daten['geburtsdatum']);
            if (isset($schonGesehen[$schluessel])) {
                $fehler[] = 'Doppelt in der Datei (wie Zeile '.$schonGesehen[$schluessel].')';
            } else {
                $schonGesehen[$schluessel] = $nummer;
            }
        }

        return ['zeile' => $nummer, 'daten' => $daten, 'geschlecht_aus' => $geschlechtAus, 'dubletten' => $dubletten,
            'fehler' => $fehler, 'hinweise' => $hinweise];
    }

    /**
     * Legt die geprüften Zeilen an; Zeilen mit Fehlern und vorhandene Personen werden übersprungen.
     * Mit einer Zuordnung kommen die neuen Personen und (falls gewünscht) eindeutig vorhandene in
     * die Gemeinde oder Organisation; bei mehreren gleichen Personen wird nichts zugeordnet.
     *
     * @param  list<array{zeile: int, daten: array<string, mixed>, geschlecht_aus: string|null, dubletten: list<int>, fehler: list<string>, hinweise: list<string>}>  $geprueft
     * @return array{angelegt: list<int>, vorhanden: int, fehlerhaft: int, zugeordnet: list<int>, mehrdeutig: list<int>}
     */
    public function importieren(array $geprueft, string $dateiname, ?Importzuordnung $zuordnung = null): array
    {
        $angelegt = [];
        $vorhanden = 0;
        $fehlerhaft = 0;
        $zugeordnet = [];
        $mehrdeutig = [];
        DB::transaction(function () use ($geprueft, &$angelegt, &$vorhanden, &$fehlerhaft, &$zugeordnet, &$mehrdeutig, $dateiname, $zuordnung): void {
            foreach ($geprueft as $zeile) {
                if ($zeile['fehler'] !== []) {
                    $fehlerhaft++;

                    continue;
                }
                if ($zeile['dubletten'] !== []) {
                    $vorhanden++;
                    if ($zuordnung?->vorhandeneZuordnen) {
                        if (count($zeile['dubletten']) > 1) {
                            $mehrdeutig[] = $zeile['zeile'];
                        } elseif ($zuordnung->zuordnen(Person::query()->findOrFail($zeile['dubletten'][0]))) {
                            $zugeordnet[] = $zeile['dubletten'][0];
                        }
                    }

                    continue;
                }
                $person = $this->anlegen($zeile['daten']);
                $angelegt[] = $person->id;
                if ($zuordnung?->zuordnen($person)) {
                    $zugeordnet[] = $person->id;
                }
            }
            Protokolleintrag::query()->create([
                'zeitpunkt' => now(), 'benutzer_id' => Auth::id(), 'aktion' => Protokolleintrag::ANGELEGT,
                'tabelle' => 'personen', 'datensatz_id' => null,
                'aenderungen' => ['ids' => $angelegt, ...($zuordnung ? ['zugeordnet' => $zugeordnet] : [])],
                'hinweis' => Str::limit('Import aus „'.$dateiname.'“: '.count($angelegt).' Personen angelegt, '
                    .$vorhanden.' schon vorhanden, '.$fehlerhaft.' fehlerhaft'
                    .($zuordnung ? '; '.count($zugeordnet).' zugeordnet: '.$zuordnung->beschreibung() : ''), 250),
            ]);
        });

        return ['angelegt' => $angelegt, 'vorhanden' => $vorhanden, 'fehlerhaft' => $fehlerhaft,
            'zugeordnet' => $zugeordnet, 'mehrdeutig' => $mehrdeutig];
    }

    /** @param  array<string, mixed>  $d */
    private function anlegen(array $d): Person
    {
        $person = Person::query()->create(['nachname' => $d['nachname'], 'vorname' => $d['vorname'],
            'geburtsdatum' => $d['geburtsdatum'], 'geschlecht' => $d['geschlecht'], 'hinweistext' => $d['hinweistext']]);

        if ($d['strasse'] !== null && $d['plz'] !== null && $d['ort'] !== null) {
            $werte = ['strasse' => $d['strasse'], 'hausnummer_von' => $d['hausnummer_von'], 'hausnummer_bis' => $d['hausnummer_bis'],
                'hausnummer_zusatz' => $d['hausnummer_zusatz'], 'plz' => $d['plz'], 'ort' => $d['ort']];
            $suche = Adresse::query()->where('aktuell', true);
            foreach ($werte as $feld => $wert) {
                $wert === null ? $suche->where(fn (Builder $q) => $q->whereNull($feld)->orWhere($feld, in_array($feld, ['hausnummer_von', 'hausnummer_bis'], true) ? 0 : ''))
                    : $suche->where($feld, $wert);
            }
            self::zuordnen($person->adressen(), $suche, fn () => Adresse::query()->create([...$werte, 'quelle' => self::QUELLE]));
        }
        if ($d['email'] !== null) {
            self::zuordnen($person->emailadressen(), Emailadresse::query()->where('aktuell', true)->where('adresse', $d['email']),
                fn () => Emailadresse::query()->create(['adresse' => $d['email'], 'privat' => true]));
        }
        foreach (['telefon' => ['privat' => true], 'mobil' => ['mobil' => true, 'privat' => true]] as $art => $merkmale) {
            if ($d[$art] === null) {
                continue;
            }
            $werte = $d[$art];
            $suche = Rufnummer::query()->where('aktuell', true)->where('rufnummer', $werte['rufnummer'])
                ->where(fn (Builder $q) => $werte['vorwahl'] === null ? $q->whereNull('vorwahl')->orWhere('vorwahl', '') : $q->where('vorwahl', $werte['vorwahl']));
            self::zuordnen($person->rufnummern(), $suche, fn () => Rufnummer::query()->create([...$werte, ...$merkmale]));
        }

        return $person;
    }

    /** Wie bei der Übernahme von Onlineanmeldungen: genau ein gleiches vorhandenes verknüpfen, sonst neu anlegen. */
    private static function zuordnen(MorphToMany $beziehung, Builder $suche, callable $anlegen): void
    {
        $treffer = (clone $suche)->limit(2)->get();
        $beziehung->attach($treffer->count() === 1 ? $treffer->first() : $anlegen(), ['zuordnung_quelle' => self::QUELLE]);
    }

    // ------------------------------------------------------------ Aufbereitung

    /** m, männlich, Herr, Mann, Junge → 10; w, weiblich, Frau, Mädchen → 20; sonst null */
    public static function geschlechtAusAngabe(?string $angabe): ?int
    {
        $wert = mb_strtolower(trim((string) $angabe, " .\t"));

        return match (true) {
            in_array($wert, ['m', 'männlich', 'maennlich', 'herr', 'herrn', 'mann', 'junge', 'male', '10'], true) => 10,
            in_array($wert, ['w', 'weiblich', 'frau', 'mädchen', 'maedchen', 'female', 'f', '20'], true) => 20,
            default => null,
        };
    }

    /**
     * Geschlecht aus den Vornamen der erfassten Personen (Munus 1: Tabelle „Vornamen“): nur wenn
     * mindestens 90 % der Personen mit diesem Vornamen dasselbe Geschlecht haben.
     */
    public function geschlechtAusVorname(?string $vorname): ?int
    {
        if ($vorname === null) {
            return null;
        }
        if ($this->vornamen === null) {
            $zaehlung = [];
            foreach (Person::query()->whereIn('geschlecht', [10, 20])->whereNotNull('vorname')->toBase()->get(['vorname', 'geschlecht']) as $p) {
                $name = self::ersterVorname((string) $p->vorname);
                if ($name !== '') {
                    $zaehlung[$name][(int) $p->geschlecht] = ($zaehlung[$name][(int) $p->geschlecht] ?? 0) + 1;
                }
            }
            $this->vornamen = [];
            foreach ($zaehlung as $name => $je) {
                arsort($je);
                $haeufigstes = (int) array_key_first($je);
                if ($je[$haeufigstes] / array_sum($je) >= 0.9) {
                    $this->vornamen[$name] = $haeufigstes;
                }
            }
        }

        return $this->vornamen[self::ersterVorname($vorname)] ?? null;
    }

    private static function ersterVorname(string $vorname): string
    {
        return mb_strtolower(preg_split('/[\s\-]+/u', trim($vorname))[0] ?? '');
    }

    /**
     * Anschrift: „Musterstraße 12a“ und „77777 Musterstadt“ werden getrennt, wenn keine eigene
     * Spalte für Hausnummer bzw. Ort zugeordnet ist.
     *
     * @return array{strasse: string|null, hausnummer_von: int|null, hausnummer_bis: int|null, hausnummer_zusatz: string|null, plz: string|null, ort: string|null}
     */
    public static function adresse(?string $strasse, ?string $hausnummer, ?string $plz, ?string $ort): array
    {
        $nummer = $hausnummer;
        if ($strasse !== null && $hausnummer === null && preg_match('/^(.*\D)\s*(\d+\s*[a-zA-Z]?(?:\s*[-–\/]\s*\d+\s*[a-zA-Z]?)?)$/u', $strasse, $t)) {
            $strasse = trim($t[1]);
            $nummer = $t[2];
        }
        $von = $bis = null;
        $zusatz = null;
        if ($nummer !== null && preg_match('/^(\d+)\s*([a-zA-Z]?)(?:\s*[-–\/]\s*(\d+)\s*[a-zA-Z]?)?$/u', trim($nummer), $n)) {
            $von = (int) $n[1];
            $zusatz = $n[2] !== '' ? mb_strtolower($n[2]) : null;
            $bis = isset($n[3]) && $n[3] !== '' ? (int) $n[3] : null;
        } elseif ($nummer !== null && $strasse !== null) {
            $strasse .= ' '.$nummer;
        }
        if ($plz !== null && $ort === null && preg_match('/^(?:D-)?(\d{5})\s+(.+)$/u', $plz, $p)) {
            $plz = $p[1];
            $ort = trim($p[2]);
        }
        if ($plz !== null && preg_match('/^\d{4}$/', $plz)) {
            $plz = '0'.$plz;
        }

        return ['strasse' => $strasse, 'hausnummer_von' => $von, 'hausnummer_bis' => $bis, 'hausnummer_zusatz' => $zusatz, 'plz' => $plz, 'ort' => $ort];
    }

    /**
     * Rufnummer: „07777 123456“, „07777/123456“, „07777-123456“ oder „+49 7777 123456“.
     *
     * @return array{landesvorwahl: string|null, vorwahl: string|null, rufnummer: string}|null
     */
    public static function rufnummer(string $angabe): ?array
    {
        $text = trim(preg_replace('/\s+/u', ' ', $angabe));
        $land = null;
        if (preg_match('/^(\+\d{1,3}|00\d{1,3})\s*(?:\(0\))?\s*(.*)$/u', $text, $l)) {
            $land = '+'.ltrim($l[1], '+0');
            $text = $l[2];
            $text = str_starts_with($text, '0') ? $text : '0'.$text;
        }
        $teile = preg_split('/\s*[\/\-]\s*|\s+/u', $text, 2);
        $ziffern = fn (string $s): string => preg_replace('/\D/', '', $s);
        if (count($teile) === 2 && str_starts_with($teile[0], '0') && $ziffern($teile[1]) !== '') {
            return ['landesvorwahl' => $land, 'vorwahl' => $ziffern($teile[0]), 'rufnummer' => $ziffern($teile[1])];
        }
        $nummer = $ziffern($text);

        return $nummer === '' ? null : ['landesvorwahl' => $land, 'vorwahl' => null, 'rufnummer' => $nummer];
    }

    /** Datum aus „01.02.2015“, „1.2.15“, „2015-02-01“ oder einer Excel-Seriennummer; sonst null. */
    public static function datum(string $angabe): ?string
    {
        $angabe = trim($angabe);
        try {
            if (preg_match('/^\d{4}-\d{2}-\d{2}/', $angabe)) {
                return CarbonImmutable::parse(substr($angabe, 0, 10))->toDateString();
            }
            if (preg_match('/^(\d{1,2})\.(\d{1,2})\.(\d{2}|\d{4})$/', $angabe, $t)) {
                $jahr = (int) $t[3];
                if (strlen($t[3]) === 2) {
                    $jahr += $jahr > (int) now()->format('y') ? 1900 : 2000;
                }

                return checkdate((int) $t[2], (int) $t[1], $jahr) ? sprintf('%04d-%02d-%02d', $jahr, $t[2], $t[1]) : null;
            }
            if (preg_match('/^\d{4,5}(\.0+)?$/', $angabe)) {
                return CarbonImmutable::create(1899, 12, 30)->addDays((int) $angabe)->toDateString();
            }
        } catch (Throwable) {
            return null;
        }

        return null;
    }

    private static function wert(mixed $wert): ?string
    {
        if ($wert instanceof DateTimeInterface) {
            return $wert->format('Y-m-d');
        }
        if (is_float($wert) && floor($wert) === $wert) {
            $wert = (int) $wert;
        }

        return self::text(is_scalar($wert) ? (string) $wert : null);
    }

    private static function text(?string $wert): ?string
    {
        $wert = $wert === null ? null : trim(preg_replace('/\s+/u', ' ', $wert));

        return $wert === '' ? null : $wert;
    }

    private static function trennzeichen(string $pfad): string
    {
        $erste = (string) fgets(fopen($pfad, 'r') ?: throw new RuntimeException('Datei nicht lesbar.'));
        $anzahl = [';' => substr_count($erste, ';'), ',' => substr_count($erste, ','), "\t" => substr_count($erste, "\t")];
        arsort($anzahl);

        return (string) array_key_first($anzahl);
    }

    private static function istUtf8(string $pfad): bool
    {
        return mb_check_encoding((string) file_get_contents($pfad, false, null, 0, 65536), 'UTF-8');
    }
}

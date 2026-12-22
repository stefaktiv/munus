<?php

namespace App\Kalender;

use App\Models\KalenderAusnahme;
use App\Models\Kalendereintrag;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Protokolleintrag;
use App\Stammdaten\Personenimport;
use Carbon\CarbonImmutable;
use DateTimeInterface;
use DateTimeZone;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use OpenSpout\Reader\CSV\Options as CsvOptionen;
use OpenSpout\Reader\CSV\Reader as CsvLeser;
use OpenSpout\Reader\XLSX\Reader as XlsxLeser;
use RuntimeException;
use Sabre\VObject\Component\VCalendar;
use Sabre\VObject\Component\VEvent;
use Sabre\VObject\Reader;
use Throwable;

/**
 * Termine in den Kalender einlesen (Munus 1: Kalender_Excelimport und Kalender_Outlookimport).
 *
 * - Excel oder CSV im Format von Munus 1: Spalten Datum, Wochentag, Typ, Personen-IDs, Titel,
 *   Beschreibung. Zeilen vor dem ersten gültigen Datum gelten als Überschriften. Die Termine sind
 *   ganztägig; ein Fehler in der Datei verhindert den ganzen Import.
 * - ICS-Dateien (aus Outlook, Google, Apple und anderen) statt Outlook-Automatisierung und
 *   PST-Dateien: Titel, Beginn, Ende, ganztägig, Ort, Beschreibung, Serien mit Ausnahmen
 *   (geänderte Termine als Einzeltermin mit Ausnahme), die erste Kategorie als Typ und
 *   Teilnehmer, deren E-Mail-Adresse genau einer Person gehört.
 *
 * Termine, die es schon gibt (gleiche Kennung, ohne Kennung gleicher Beginn und Titel), werden
 * übersprungen; der Import lässt sich also wiederholen. Typen, die es im Katalog 45 noch nicht
 * gibt, werden angelegt oder weggelassen.
 */
final class Import
{
    public const QUELLE = 'Import';

    public const HOECHSTENS = 5000;

    public const ENDUNGEN = ['ics', 'xlsx', 'csv'];

    /**
     * Ein Termin aus der Datei.
     *
     * @var array{zeile: string, daten: array<string, mixed>, typ: ?string, personen: list<int>, ausnahmen: list<string>, ersatz_fuer: ?array{uid: string, datum: string}, fehler: list<string>, hinweise: list<string>, vorhanden: bool}
     */
    private const LEER = ['zeile' => '', 'daten' => [], 'typ' => null, 'personen' => [], 'ausnahmen' => [], 'ersatz_fuer' => null,
        'fehler' => [], 'hinweise' => [], 'vorhanden' => false];

    /**
     * Liest die Datei und prüft jeden Termin.
     *
     * @param  array{ab?: ?string, person_id?: int|string|null, eigene_mail?: ?string}  $optionen
     * @return list<array<string, mixed>>
     */
    public static function pruefen(string $pfad, string $dateiname, array $optionen = []): array
    {
        $endung = mb_strtolower(pathinfo($dateiname, PATHINFO_EXTENSION));
        $termine = match ($endung) {
            'ics' => self::ics((string) file_get_contents($pfad), $optionen),
            'xlsx', 'csv' => self::tabelle($pfad, $endung),
            default => throw new RuntimeException('Bitte eine ICS-Datei, eine Excel-Datei (XLSX) oder eine CSV-Datei wählen.'),
        };
        if ($termine === []) {
            throw new RuntimeException('Die Datei enthält keine Termine.');
        }
        if (count($termine) > self::HOECHSTENS) {
            throw new RuntimeException('Die Datei enthält mehr als '.self::HOECHSTENS.' Termine. Bitte in kleineren Teilen einlesen.');
        }

        $ab = filled($optionen['ab'] ?? null) ? CarbonImmutable::parse($optionen['ab'])->toDateString() : null;
        $person = filled($optionen['person_id'] ?? null) ? (int) $optionen['person_id'] : null;
        $uids = [];
        foreach ($termine as $i => $t) {
            if ($t['fehler'] !== []) {
                continue;
            }
            $d = $t['daten'];
            if ($person !== null && ! in_array($person, $t['personen'], true)) {
                $termine[$i]['personen'][] = $person;
            }
            if ($ab !== null && ($d['serie'] ? ($d['serie_ende'] !== null && $d['serie_ende'] < $ab) : ($d['ende_datum'] ?? $d['beginn_datum']) < $ab)) {
                $termine[$i]['vorhanden'] = true;
                $termine[$i]['hinweise'][] = 'vor dem '.CarbonImmutable::parse($ab)->format('d.m.Y');

                continue;
            }
            $uid = $d['uid'] ?? null;
            $schonDa = $uid !== null
                ? isset($uids[$uid]) || Kalendereintrag::query()->where('uid', $uid)->exists()
                : Kalendereintrag::query()->whereDate('beginn_datum', $d['beginn_datum'])->where('titel', $d['titel'])->exists();
            if ($schonDa) {
                $termine[$i]['vorhanden'] = true;
                $termine[$i]['hinweise'][] = 'steht schon im Kalender';
            }
            if ($uid !== null) {
                $uids[$uid] = true;
            }
        }

        return array_values($termine);
    }

    /** Typen aus der Datei, die es im Katalog 45 noch nicht gibt @return list<string> */
    public static function fehlendeTypen(array $termine): array
    {
        $bekannt = self::typen();
        $fehlend = [];
        foreach ($termine as $t) {
            if ($t['typ'] !== null && $t['fehler'] === [] && ! $t['vorhanden'] && ! isset($bekannt[mb_strtolower($t['typ'])])) {
                $fehlend[mb_strtolower($t['typ'])] ??= $t['typ'];
            }
        }

        return array_values($fehlend);
    }

    /**
     * Legt die geprüften Termine an. Mit einem Fehler in einer Zeile wird nichts eingelesen.
     *
     * @param  list<array<string, mixed>>  $termine
     * @return array{angelegt: int, vorhanden: int, verknuepfungen: int, ausnahmen: int, typen: list<string>}
     */
    public static function importieren(array $termine, string $dateiname, bool $typenAnlegen): array
    {
        if (($fehler = array_filter($termine, fn (array $t): bool => $t['fehler'] !== [])) !== []) {
            throw new RuntimeException('Die Datei enthält '.count($fehler).' fehlerhafte Termine. Es wurde nichts eingelesen.');
        }

        return DB::transaction(function () use ($termine, $dateiname, $typenAnlegen): array {
            $neueTypen = [];
            if ($typenAnlegen) {
                foreach (self::fehlendeTypen($termine) as $typ) {
                    $wert = intdiv(Katalogwert::naechsterWert(Kalendereintrag::KATALOG_TYP) - 1, 10) * 10 + 10;
                    Katalogwert::query()->create(['katalog' => Kalendereintrag::KATALOG_TYP, 'wert' => $wert, 'klartext' => mb_substr($typ, 0, 100)]);
                    $neueTypen[] = $typ;
                }
            }
            $typen = self::typen();
            $ergebnis = ['angelegt' => 0, 'vorhanden' => 0, 'verknuepfungen' => 0, 'ausnahmen' => 0, 'typen' => $neueTypen];
            $ids = [];
            foreach ($termine as $t) {
                if ($t['vorhanden']) {
                    $ergebnis['vorhanden']++;

                    continue;
                }
                $e = new Kalendereintrag;
                $e->forceFill($t['daten'] + ['typ' => $t['typ'] === null ? null : ($typen[mb_strtolower($t['typ'])] ?? null)]);
                $e->save();
                $ids[] = $e->id;
                $ergebnis['angelegt']++;
                if ($t['personen'] !== []) {
                    $e->personen()->attach(array_values(array_unique($t['personen'])));
                    $ergebnis['verknuepfungen'] += count(array_unique($t['personen']));
                }
                foreach (array_unique($t['ausnahmen']) as $datum) {
                    KalenderAusnahme::query()->firstOrCreate(['kalendereintrag_id' => $e->id, 'datum' => $datum]);
                    $ergebnis['ausnahmen']++;
                }
                if ($t['ersatz_fuer'] !== null) {
                    $serie = Kalendereintrag::query()->where('uid', $t['ersatz_fuer']['uid'])->where('serie', true)->first();
                    if ($serie !== null) {
                        KalenderAusnahme::query()->updateOrCreate(['kalendereintrag_id' => $serie->id, 'datum' => $t['ersatz_fuer']['datum']],
                            ['ersatz_id' => $e->id]);
                        $ergebnis['ausnahmen']++;
                    }
                }
            }
            if ($ids !== []) {
                Protokolleintrag::query()->create([
                    'zeitpunkt' => now(), 'benutzer_id' => Auth::id(), 'aktion' => Protokolleintrag::ANGELEGT, 'tabelle' => 'kalendereintraege',
                    'datensatz_id' => $ids[0], 'aenderungen' => ['ids' => $ids],
                    'hinweis' => 'Import aus „'.$dateiname.'“: '.count($ids).' Termine angelegt',
                ]);
            }

            return $ergebnis;
        });
    }

    /** Klartext (klein) => Wert der Typen im Katalog 45 @return array<string, int> */
    private static function typen(): array
    {
        return Katalogwert::query()->withoutGlobalScopes()->where('katalog', Kalendereintrag::KATALOG_TYP)->get(['wert', 'klartext'])
            ->mapWithKeys(fn (Katalogwert $k): array => [mb_strtolower($k->klartext) => $k->wert])->all();
    }

    /**
     * Excel oder CSV im Format von Munus 1.
     *
     * @return list<array<string, mixed>>
     */
    private static function tabelle(string $pfad, string $endung): array
    {
        if ($endung === 'csv') {
            $optionen = new CsvOptionen;
            $inhalt = (string) file_get_contents($pfad, length: 4096);
            $optionen->FIELD_DELIMITER = substr_count($inhalt, ';') >= substr_count($inhalt, ',') ? ';' : ',';
            $optionen->ENCODING = mb_check_encoding($inhalt, 'UTF-8') ? 'UTF-8' : 'Windows-1252';
            $leser = new CsvLeser($optionen);
        } else {
            $leser = new XlsxLeser;
        }
        $vorhandenePersonen = [];
        $termine = [];
        $kopf = true;
        $nummer = 0;
        try {
            $leser->open($pfad);
            foreach ($leser->getSheetIterator() as $blatt) {
                foreach ($blatt->getRowIterator() as $zeile) {
                    $nummer++;
                    $werte = array_map(fn (mixed $w): ?string => self::wert($w), array_pad($zeile->toArray(), 6, null));
                    [$datum, , $typ, $personen, $titel, $beschreibung] = array_slice($werte, 0, 6);
                    if (array_filter([$datum, $typ, $personen, $titel, $beschreibung], fn (?string $w): bool => $w !== null) === []) {
                        continue;
                    }
                    $tag = $datum === null ? null : Personenimport::datum(str_replace("\u{FEFF}", '', $datum));
                    if ($tag === null && $kopf) {
                        continue;
                    }
                    $kopf = false;
                    $t = self::LEER;
                    $t['zeile'] = 'Zeile '.$nummer;
                    if ($tag === null) {
                        $t['fehler'][] = 'kein gültiges Datum ('.($datum ?? 'leer').')';
                    }
                    if ($titel === null) {
                        [$titel, $beschreibung] = [$beschreibung, null];
                    }
                    if ($titel === null) {
                        $t['fehler'][] = 'kein Titel und keine Beschreibung';
                    } elseif (mb_strlen($titel) > 100) {
                        $beschreibung = $titel.($beschreibung !== null ? "\n\n".$beschreibung : '');
                        $titel = mb_substr($titel, 0, 97).'...';
                    }
                    foreach (preg_split('/[\s,;]+/', (string) $personen, -1, PREG_SPLIT_NO_EMPTY) ?: [] as $id) {
                        if (! ctype_digit($id)) {
                            $t['fehler'][] = 'Person „'.$id.'“ ist keine ID (bitte die ID der Person eintragen)';
                        } elseif ($vorhandenePersonen[$id] ??= Person::query()->whereKey((int) $id)->exists()) {
                            $t['personen'][] = (int) $id;
                        } else {
                            $t['fehler'][] = 'Person mit der ID '.$id.' gibt es nicht';
                        }
                    }
                    $t['typ'] = $typ;
                    $t['daten'] = ['titel' => (string) $titel, 'beginn_datum' => $tag, 'ende_datum' => $tag, 'ganztaegig' => true,
                        'serie' => false, 'beschreibung' => $beschreibung, 'uid' => null];
                    $termine[] = $t;
                    if (count($termine) > self::HOECHSTENS) {
                        return $termine;
                    }
                }
                break;
            }
        } finally {
            $leser->close();
        }

        return $termine;
    }

    /**
     * ICS-Datei: alle VEVENT, Serien mit Ausnahmen.
     *
     * @param  array{eigene_mail?: ?string}  $optionen
     * @return list<array<string, mixed>>
     */
    private static function ics(string $inhalt, array $optionen): array
    {
        try {
            $kalender = Reader::read($inhalt, Reader::OPTION_FORGIVING);
        } catch (Throwable $fehler) {
            throw new RuntimeException('Die ICS-Datei lässt sich nicht lesen: '.$fehler->getMessage());
        }
        if (! $kalender instanceof VCalendar) {
            throw new RuntimeException('Die Datei ist keine ICS-Datei (VCALENDAR).');
        }
        $zone = new DateTimeZone(config('app.timezone'));
        $mails = self::mailadressen();
        $eigene = mb_strtolower((string) ($optionen['eigene_mail'] ?? ''));
        $termine = [];
        $nummer = 0;
        foreach ($kalender->select('VEVENT') as $ereignis) {
            /** @var VEvent $ereignis */
            $nummer++;
            if (mb_strtoupper((string) ($ereignis->STATUS ?? '')) === 'CANCELLED' && ! isset($ereignis->{'RECURRENCE-ID'})) {
                continue;
            }
            $t = self::LEER;
            $titel = trim((string) ($ereignis->SUMMARY ?? '')) ?: '(ohne Titel)';
            $t['zeile'] = 'Termin '.$nummer;
            if (! isset($ereignis->DTSTART)) {
                $t['fehler'][] = 'ohne Beginn';
                $t['daten'] = ['titel' => $titel, 'beginn_datum' => null];
                $termine[] = $t;

                continue;
            }
            $ganztaegig = ! $ereignis->DTSTART->hasTime();
            $beginn = CarbonImmutable::instance($ereignis->DTSTART->getDateTime($zone))->setTimezone($zone);
            if (isset($ereignis->DTEND)) {
                $ende = CarbonImmutable::instance($ereignis->DTEND->getDateTime($zone))->setTimezone($zone);
            } elseif (isset($ereignis->DURATION)) {
                $ende = $beginn->add($ereignis->DURATION->getDateInterval());
            } else {
                $ende = $ganztaegig ? $beginn->addDay() : $beginn;
            }
            if ($ganztaegig) {
                // Das Ende ganztägiger Termine ist in ICS der Tag danach.
                $ende = $ende->subDay()->max($beginn);
            } elseif ($ende->format('H:i:s') === '00:00:00' && $ende->greaterThan($beginn)) {
                $ende = $ende->subSecond();
            }
            $beschreibung = trim(str_replace("\r\n", "\n", (string) ($ereignis->DESCRIPTION ?? '')));
            if (mb_strlen($titel) > 100) {
                $beschreibung = trim($titel."\n\n".$beschreibung);
                $titel = mb_substr($titel, 0, 97).'...';
            }
            $uid = trim((string) ($ereignis->UID ?? '')) ?: null;
            $t['daten'] = [
                'uid' => $uid === null ? null : mb_substr($uid, 0, 255), 'titel' => $titel,
                'ort' => mb_substr(trim((string) ($ereignis->LOCATION ?? '')), 0, 255) ?: null,
                'beschreibung' => $beschreibung ?: null, 'ganztaegig' => $ganztaegig,
                'beginn_datum' => $beginn->toDateString(), 'beginn_zeit' => $ganztaegig ? null : $beginn->format('H:i'),
                'ende_datum' => $ende->toDateString(), 'ende_zeit' => $ganztaegig ? null : $ende->format('H:i'),
                'serie' => false,
            ];
            $kategorien = isset($ereignis->CATEGORIES) ? $ereignis->CATEGORIES->getParts() : [];
            $t['typ'] = trim((string) ($kategorien[0] ?? '')) ?: null;

            foreach ($ereignis->select('ATTENDEE') as $teilnehmer) {
                $mail = mb_strtolower(preg_replace('/^mailto:/i', '', trim((string) $teilnehmer->getValue())));
                if ($mail !== '' && $mail !== $eigene && count($mails[$mail] ?? []) === 1) {
                    $t['personen'][] = $mails[$mail][0];
                }
            }

            if (isset($ereignis->{'RECURRENCE-ID'})) {
                $datum = CarbonImmutable::instance($ereignis->{'RECURRENCE-ID'}->getDateTime($zone))->setTimezone($zone)->toDateString();
                if ($uid === null) {
                    continue;
                }
                if (mb_strtoupper((string) ($ereignis->STATUS ?? '')) === 'CANCELLED') {
                    $termine[] = ['ausnahme_fuer' => $uid, 'datum' => $datum];

                    continue;
                }
                $t['daten']['uid'] = mb_substr($uid.'|'.str_replace('-', '', $datum), 0, 255);
                $t['ersatz_fuer'] = ['uid' => $uid, 'datum' => $datum];
                $t['hinweise'][] = 'geänderter Termin der Serie vom '.CarbonImmutable::parse($datum)->format('d.m.Y');
            } elseif (isset($ereignis->RRULE)) {
                [$serie, $hinweis] = self::serie((string) $ereignis->RRULE, $beginn, $zone);
                if ($serie === null) {
                    $t['hinweise'][] = 'Serie nicht übernommen ('.$hinweis.'), nur der erste Termin';
                } else {
                    $t['daten'] = [...$t['daten'], ...$serie, 'serie' => true];
                    foreach ($ereignis->select('EXDATE') as $ausnahmen) {
                        foreach ($ausnahmen->getDateTimes($zone) as $tag) {
                            $t['ausnahmen'][] = CarbonImmutable::instance($tag)->setTimezone($zone)->toDateString();
                        }
                    }
                    $e = (new Kalendereintrag)->forceFill($t['daten']);
                    $e->vervollstaendigen();
                    $t['daten']['serie_ende'] = $e->serie_ende?->toDateString();
                }
            }
            $termine[] = $t;
        }

        // Abgesagte Termine einer Serie als Ausnahme
        $liste = [];
        foreach ($termine as $t) {
            if (isset($t['ausnahme_fuer'])) {
                foreach ($liste as $i => $s) {
                    if (($s['daten']['uid'] ?? null) === $t['ausnahme_fuer'] && $s['daten']['serie']) {
                        $liste[$i]['ausnahmen'][] = $t['datum'];
                    }
                }

                continue;
            }
            $liste[] = $t;
        }

        // Serien vor ihren geänderten Terminen anlegen
        usort($liste, fn (array $a, array $b): int => ($a['ersatz_fuer'] !== null) <=> ($b['ersatz_fuer'] !== null));

        return $liste;
    }

    /**
     * Übersetzt eine RRULE in die Serienfelder von Munus. Nicht darstellbare Regeln liefern null
     * und den Grund.
     *
     * @return array{0: ?array<string, mixed>, 1: ?string}
     */
    public static function serie(string $regel, CarbonImmutable $beginn, ?DateTimeZone $zone = null): array
    {
        $teile = [];
        foreach (explode(';', strtoupper($regel)) as $teil) {
            [$name, $wert] = array_pad(explode('=', $teil, 2), 2, '');
            $teile[$name] = $wert;
        }
        $nicht = array_diff(array_keys($teile), ['FREQ', 'INTERVAL', 'COUNT', 'UNTIL', 'BYDAY', 'BYMONTHDAY', 'BYMONTH', 'BYSETPOS', 'WKST', '']);
        if ($nicht !== []) {
            return [null, 'Regel mit '.implode(', ', $nicht)];
        }
        $bits = ['SU' => 1, 'MO' => 2, 'TU' => 4, 'WE' => 8, 'TH' => 16, 'FR' => 32, 'SA' => 64];
        $tage = $teile['BYDAY'] ?? '';
        $instanz = null;
        $wochentage = 0;
        foreach (array_filter(explode(',', $tage)) as $tag) {
            if (! preg_match('/^([+-]?\d)?(SU|MO|TU|WE|TH|FR|SA)$/', $tag, $t)) {
                return [null, 'Wochentag '.$tag];
            }
            $wochentage |= $bits[$t[2]];
            if (($t[1] ?? '') !== '') {
                $instanz = (int) $t[1];
            }
        }
        if (isset($teile['BYSETPOS'])) {
            $instanz = (int) $teile['BYSETPOS'];
        }
        if ($instanz !== null) {
            if ($instanz === -1) {
                $instanz = 5;
            } elseif ($instanz < 1 || $instanz > 4) {
                return [null, 'Wiederholung am '.$instanz.'. Wochentag'];
            }
        }
        $monatstag = isset($teile['BYMONTHDAY']) ? $teile['BYMONTHDAY'] : null;
        if ($monatstag !== null && ! ctype_digit($monatstag)) {
            return [null, 'Monatstag '.$monatstag];
        }
        $monat = isset($teile['BYMONTH']) ? $teile['BYMONTH'] : null;
        if ($monat !== null && ! ctype_digit($monat)) {
            return [null, 'mehrere Monate'];
        }

        $felder = ['serie_intervall' => max(1, (int) ($teile['INTERVAL'] ?? 1)), 'serie_anzahl' => null, 'serie_ende' => null];
        $einWochentag = in_array($wochentage, $bits, true);
        $muster = match ($teile['FREQ'] ?? '') {
            'DAILY' => $wochentage === 0 ? Serie::TAEGLICH : ($felder['serie_intervall'] === 1 ? Serie::WOECHENTLICH : null),
            'WEEKLY' => Serie::WOECHENTLICH,
            'MONTHLY' => $wochentage === 0 ? Serie::MONATLICH_TAG : ($einWochentag && $instanz !== null ? Serie::MONATLICH_WOCHENTAG : null),
            'YEARLY' => $wochentage === 0 ? Serie::JAEHRLICH_TAG : ($einWochentag && $instanz !== null ? Serie::JAEHRLICH_WOCHENTAG : null),
            default => null,
        };
        if ($muster === null) {
            return [null, 'Regel '.$regel];
        }
        $felder['serienmuster'] = $muster;
        $felder['serie_wochentage'] = $wochentage === 0 ? ($muster === Serie::WOECHENTLICH ? Serie::bit($beginn) : null) : $wochentage;
        $felder['serie_instanz'] = $instanz;
        $felder['serie_tag'] = $monatstag !== null ? (int) $monatstag : null;
        $felder['serie_monat'] = $monat !== null ? (int) $monat : null;
        if (isset($teile['COUNT'])) {
            $felder['serie_anzahl'] = max(1, (int) $teile['COUNT']);
        } elseif (isset($teile['UNTIL'])) {
            try {
                $bis = CarbonImmutable::parse($teile['UNTIL']);
                $felder['serie_ende'] = (strlen($teile['UNTIL']) > 8 && $zone !== null ? $bis->setTimezone($zone) : $bis)->toDateString();
            } catch (Throwable) {
                return [null, 'Ende '.$teile['UNTIL']];
            }
        }

        return [$felder, null];
    }

    /** E-Mail-Adresse (klein) => IDs der Personen, denen sie gehört @return array<string, list<int>> */
    private static function mailadressen(): array
    {
        $liste = [];
        foreach (DB::table('emailadresse_inhaber')->join('emailadressen', 'emailadressen.id', '=', 'emailadresse_inhaber.emailadresse_id')
            ->join('personen', 'personen.id', '=', 'emailadresse_inhaber.inhaber_id')
            ->where('emailadresse_inhaber.inhaber_typ', 'person')->where('emailadresse_inhaber.inhaber_id', '>', 0)
            ->whereNull('personen.geloescht_am')
            ->get(['emailadressen.adresse', 'emailadresse_inhaber.inhaber_id']) as $z) {
            $mail = mb_strtolower(trim((string) $z->adresse));
            if (! in_array((int) $z->inhaber_id, $liste[$mail] ?? [], true)) {
                $liste[$mail][] = (int) $z->inhaber_id;
            }
        }

        return $liste;
    }

    private static function wert(mixed $wert): ?string
    {
        if ($wert instanceof DateTimeInterface) {
            return $wert->format('Y-m-d');
        }
        if (is_float($wert) && floor($wert) === $wert) {
            $wert = (int) $wert;
        }
        $text = is_scalar($wert) ? trim((string) $wert) : '';

        return $text === '' ? null : $text;
    }
}

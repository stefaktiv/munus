<?php

namespace App\Online;

use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\OnlineAbgleich;
use App\Models\Onlineanmeldung;
use Illuminate\Support\Carbon;
use Illuminate\Support\Str;
use SimpleXMLElement;
use Throwable;

/**
 * Abholen aus der Onlinekomponente (Stufen A3 und A4, Munus 1: Datenimport_Anmeldungen und
 * Datenimport_Rückmeldungen_Anmeldebestätigungen). Jede abgeholte Anmeldung kommt in den
 * Eingangskorb und wird danach online gelöscht; ebenso die Rückmeldungen zu Bestätigungslinks.
 */
class Abholen
{
    /** So viele Anmeldungen liefert die Onlinekomponente je Aufruf. */
    public const STAPEL = 15;

    /** Höchstens so viele Aufrufe nacheinander */
    private const AUFRUFE_MAX = 100;

    /** Vermerk im Protokoll, dass das Abholen automatisch lief */
    public bool $automatisch = false;

    public function __construct(private Verbindung $verbindung = new Verbindung) {}

    /**
     * Alles abholen: Anmeldungen, Bestätigungslinks, Listenanforderungen, Newsletterabos und
     * -sperren sowie Rückmeldungen der Gemeindemitarbeiter.
     *
     * @return array{anmeldungen: int, rueckmeldungen: int, listen: array{anzahl: int, versendet: int, probleme: list<string>}|null,
     *     abos: array{anzahl: int, hinweise: list<string>}, sperren: array{anzahl: int, unbekannt: int, hinweise: list<string>},
     *     mitarbeiter: array{anzahl: int, aktuell: int, geaendert: int, inaktuell: int, ohne: int, unbekannt: int}}
     */
    public function alles(?Benutzer $benutzer = null, bool $ohneBenutzer = false): array
    {
        $benutzer = $ohneBenutzer ? null : ($benutzer ?? auth()->user());

        return ['anmeldungen' => $this->anmeldungen(), 'rueckmeldungen' => $this->rueckmeldungen(),
            'listen' => $benutzer instanceof Benutzer ? $this->listenanforderungen($benutzer) : null,
            'abos' => $this->newsletterabos(), 'sperren' => $this->newslettersperren(),
            'mitarbeiter' => (new Mitarbeiteraktualisierung($this->verbindung))->abholen($benutzer instanceof Benutzer ? $benutzer : null)];
    }

    /** @return array{anzahl: int, hinweise: list<string>} */
    public function newsletterabos(): array
    {
        $ergebnis = null;
        $this->protokollieren('newsletterabos', function () use (&$ergebnis): int {
            $ergebnis = (new Newsletterabgleich($this->verbindung))->abos();

            return $ergebnis['anzahl'];
        });

        return $ergebnis;
    }

    /** @return array{anzahl: int, unbekannt: int, hinweise: list<string>} */
    public function newslettersperren(): array
    {
        $ergebnis = null;
        $this->protokollieren('newslettersperren', function () use (&$ergebnis): int {
            $ergebnis = (new Newsletterabgleich($this->verbindung))->sperren();

            return $ergebnis['anzahl'];
        });

        return $ergebnis;
    }

    /**
     * Listenanforderungen abholen und die Listen an die Freizeitleiter senden (Liste 74).
     *
     * @return array{anzahl: int, versendet: int, probleme: list<string>}
     */
    public function listenanforderungen(Benutzer $benutzer): array
    {
        $ergebnis = null;
        $this->protokollieren('listenanforderungen', function () use ($benutzer, &$ergebnis): int {
            $ergebnis = (new Listenanforderungen($this->verbindung))->abholen($benutzer);

            return $ergebnis['anzahl'];
        });

        return $ergebnis;
    }

    /** Neue Anmeldungen in den Eingangskorb holen; liefert ihre Anzahl. */
    public function anmeldungen(): int
    {
        return $this->protokollieren('anmeldungen', function (): int {
            $neu = 0;
            for ($aufruf = 0; $aufruf < self::AUFRUFE_MAX; $aufruf++) {
                $xml = $this->xml($this->verbindung->holen('anmeldung_select.php'), 'Anmeldungen abholen');
                $anzahl = 0;
                foreach ($xml->Anmeldung as $knoten) {
                    $anzahl++;
                    $daten = self::anmeldung($knoten);
                    $vorhanden = Onlineanmeldung::query()->where('online_id', $daten['online_id'])
                        ->where('online_code', $daten['online_code'])->exists();
                    if (! $vorhanden) {
                        Onlineanmeldung::query()->create($daten);
                        $neu++;
                    }
                    $this->verbindung->sendenOderFehler('anmeldung_delete.php',
                        ['ID' => $daten['online_id'], 'ZC' => (string) $daten['online_code']], 'Anmeldung '.$daten['online_id'].' online löschen');
                }
                if ($anzahl < self::STAPEL) {
                    break;
                }
            }

            return $neu;
        });
    }

    /** Klicks auf Bestätigungslinks an den Anmeldungen vermerken; liefert ihre Anzahl. */
    public function rueckmeldungen(): int
    {
        return $this->protokollieren('rueckmeldungen', function (): int {
            $xml = $this->xml($this->verbindung->holen('anmeldebestaetigung_select.php'), 'Rückmeldungen abholen');
            $anzahl = 0;
            foreach ($xml->Bestaetigung as $knoten) {
                $id = (int) $knoten->PersFZ_ID;
                $code = trim((string) $knoten->AB_ZC);
                $anmeldung = Anmeldung::query()->find($id);
                if ($anmeldung !== null && $code !== '' && hash_equals((string) $anmeldung->bestaetigungscode, $code)) {
                    $zeitpunkt = self::zeitpunkt((string) $knoten->AB_bestaetigt_Datum, (string) $knoten->AB_bestaetigt_Zeit) ?? now();
                    if ($anmeldung->empfang_bestaetigt_am === null || $zeitpunkt->gt($anmeldung->empfang_bestaetigt_am)) {
                        $anmeldung->update(['empfang_bestaetigt_am' => $zeitpunkt]);
                        $anzahl++;
                    }
                }
                $this->verbindung->sendenOderFehler('anmeldebestaetigung_delete.php', ['PersFZ_ID' => $id], 'Rückmeldung '.$id.' online löschen');
            }

            return $anzahl;
        });
    }

    /**
     * Felder einer Onlineanmeldung aus dem XML der Onlinekomponente.
     *
     * @return array<string, mixed>
     */
    public static function anmeldung(SimpleXMLElement $a): array
    {
        $text = fn (string $feld, int $laenge): ?string => ($w = trim((string) $a->{$feld})) === '' ? null : Str::limit($w, $laenge, '');
        $zahl = fn (string $feld): ?int => ($w = (int) $a->{$feld}) === 0 ? null : $w;
        $ja = fn (string $feld): bool => in_array(trim((string) $a->{$feld}), ['1', '-1', 'true', 'ja'], true);

        $daten = [
            'online_id' => (int) $a->Anmeldung_ID,
            'online_code' => $text('Anmeldung_ZC', 32),
            'online_freizeit_id' => $zahl('FZ_ID'),
            'freizeit_id' => ($fz = $zahl('FZ_ID')) !== null && Freizeit::query()->whereKey($fz)->exists() ? $fz : null,
            'status' => $zahl('Anmeldung_Status_Person') ?? Anmeldung::STATUS_TEILNEHMER,
            'nachname' => $text('Pers_Nachname', 100) ?? '(ohne Namen)',
            'vorname' => $text('Pers_Vorname', 50),
            'geburtsdatum' => self::datum((string) $a->Pers_Geburtsdatum),
            'geschlecht' => $zahl('Pers_Geschlecht'),
            'religion' => $zahl('Pers_Religion') === null ? null : (string) $zahl('Pers_Religion'),
            'strasse' => $text('Adr_Strasse', 100),
            'hausnummer_von' => $zahl('Adr_Nr_von'),
            'hausnummer_bis' => $zahl('Adr_Nr_bis'),
            'hausnummer_zusatz' => $text('Adr_Buchstabe', 10),
            'adresszusatz' => $text('Adr_Zusatz', 150),
            'plz' => $text('Adr_PLZ', 12),
            'ort' => $text('Adr_Ort', 50),
            'emailadresse' => ($m = $text('Email_Adresse', 255)) === null ? null : mb_strtolower($m),
            'hinweis' => $text('Anmeldung_Zusatz', 255),
            'aufmerksam' => $zahl('Anmeldung_Info_von'),
            'quelle' => $text('Anmeldung_Quellinfo', 255),
            'gruppe' => $text('XML_Gruppe', 100),
            'gruppe_online_id' => $zahl('XML_Gruppe_ID'),
            'gruppe_ressource_id' => $zahl('Gruppe_Res_ID'),
            'gruppe_code' => $text('Gruppe_Zugangscode', 50) ?? $text('XML_Gruppenleiter_Code', 50),
            'gruppenleiter' => $ja('XML_Gruppenleiter'),
            'gruppenleiter_online_id' => $zahl('XML_Gruppenleiter_ID'),
            'geschwisterrabatt' => $ja('XML_Geschwisterrabatt'),
            'angemeldet_am' => self::zeitpunkt((string) $a->Anmeldung_Datum, (string) $a->Anmeldung_Zeit),
        ];
        foreach (['telefon' => 'Tel', 'handy' => 'Handy', 'fax' => 'Fax'] as $art => $feld) {
            $rufnummer = $text($feld.'_Rufnummer', 20);
            $daten[$art.'_rufnummer'] = $rufnummer;
            $daten[$art.'_vorwahl'] = $rufnummer === null ? null : $text($feld.'_Vorwahl', 10);
            $daten[$art.'_landesvorwahl'] = $rufnummer === null ? null : $text($feld.'_Landesvorwahl', 10);
        }
        $felder = [];
        foreach ([1, 2, 3] as $n) {
            $beschreibung = $text('XML_Optionsfeld_'.$n.'_Beschr', 100);
            $wert = $text('XML_Optionsfeld_'.$n, 255);
            if ($beschreibung !== null && $wert !== null) {
                $felder[] = ['beschreibung' => $beschreibung, 'wert' => $wert];
            }
        }
        $daten['optionsfelder'] = $felder === [] ? null : $felder;
        $optionen = [];
        foreach ($a->Optionen->Option ?? [] as $o) {
            $optionen[] = ['option_id' => (int) $o->FZO_ID, 'option' => trim((string) $o->FZO_Titel),
                'ressource_id' => (int) $o->Res_ID, 'ressource' => trim((string) $o->Res_Titel)];
        }
        $daten['optionen'] = $optionen === [] ? null : $optionen;

        return $daten;
    }

    private static function datum(string $wert): ?Carbon
    {
        $wert = trim($wert);
        if ($wert === '' || str_starts_with($wert, '0000')) {
            return null;
        }
        try {
            return Carbon::parse($wert)->startOfDay();
        } catch (Throwable) {
            return null;
        }
    }

    private static function zeitpunkt(string $datum, string $zeit): ?Carbon
    {
        $tag = self::datum($datum);
        if ($tag === null) {
            return null;
        }
        if (preg_match('/^(\d{1,2}):(\d{2})(?::(\d{2}))?$/', trim($zeit), $t)) {
            $tag->setTime((int) $t[1], (int) $t[2], (int) ($t[3] ?? 0));
        }

        return $tag;
    }

    private function xml(Antwort $antwort, string $was): SimpleXMLElement
    {
        $this->verbindung->pruefen($antwort, $was);
        $vorher = libxml_use_internal_errors(true);
        $xml = simplexml_load_string(trim($antwort->roh), options: LIBXML_NONET | LIBXML_NOCDATA);
        libxml_clear_errors();
        libxml_use_internal_errors($vorher);
        if ($xml === false) {
            throw new OnlineFehler("$was: Die Antwort der Onlinekomponente ist kein gültiges XML.");
        }

        return $xml;
    }

    /** @param  callable(): int  $aufgabe */
    private function protokollieren(string $art, callable $aufgabe): int
    {
        try {
            $anzahl = $aufgabe();
        } catch (Throwable $e) {
            OnlineAbgleich::query()->create(['art' => $art, 'erfolgreich' => false, 'anzahl' => 0,
                'meldung' => Str::limit(($this->automatisch ? 'Automatisch: ' : '').($e instanceof OnlineFehler ? $e->getMessage() : 'Interner Fehler: '.$e->getMessage()), 2000),
                'angelegt_von' => auth()->id()]);
            throw $e instanceof OnlineFehler ? $e : new OnlineFehler('Beim Abholen ist ein Fehler aufgetreten: '.$e->getMessage(), previous: $e);
        }
        if ($this->automatisch && $anzahl === 0) {
            // Automatische Läufe ohne Ergebnis füllen das Protokoll nicht: nur der Zeitpunkt des
            // letzten Abholens der Anmeldungen wird fortgeschrieben.
            if ($art === 'anmeldungen') {
                $letzter = OnlineAbgleich::query()->where('art', $art)->latest('id')->first();
                $letzter !== null && $letzter->erfolgreich && $letzter->anzahl === 0 && $letzter->meldung === 'Automatisch'
                    ? $letzter->forceFill(['angelegt_am' => now(), 'geaendert_am' => now()])->save()
                    : OnlineAbgleich::query()->create(['art' => $art, 'erfolgreich' => true, 'anzahl' => 0, 'meldung' => 'Automatisch', 'angelegt_von' => auth()->id()]);
            }

            return $anzahl;
        }
        OnlineAbgleich::query()->create(['art' => $art, 'erfolgreich' => true, 'anzahl' => $anzahl,
            'meldung' => $this->automatisch ? 'Automatisch' : null, 'angelegt_von' => auth()->id()]);

        return $anzahl;
    }
}

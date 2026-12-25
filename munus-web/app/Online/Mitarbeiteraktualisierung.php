<?php

namespace App\Online;

use App\Models\Adresse;
use App\Models\Benutzer;
use App\Models\Emailadresse;
use App\Models\Katalogwert;
use App\Models\Mailversand;
use App\Models\Mitarbeiterrueckmeldung;
use App\Models\OnlineAbgleich;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;
use App\Models\Rufnummer;
use App\Versand\Empfaengerauswahl;
use App\Versand\Serienmail;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\MorphToMany;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use SimpleXMLElement;
use Throwable;

/**
 * Rückmeldungen der Gemeindemitarbeiter (Stufe A5c, Munus 1: Online_Hash_eintragen,
 * Funktion_Gemeindeverknüpfung_online, Gemeindemitarbeiter_via_Email und
 * Funktion_XML_Datenimport_Rückmeldungen_PersGmd_Aktualisierung).
 *
 * 1. Anfragen: Munus lädt Person, Kontaktdaten und Aufgaben einer Gemeindezuordnung mit einem
 *    neuen Zugangscode hoch (persgmdeintragen, pgmaeintragen) und schickt der Person eine Mail
 *    mit drei Links: aktuell, ändern, arbeitet nicht mehr mit. E-Mail-Adressen mit der Sperre
 *    „Keine Mitarbeiteraktualisierung“ werden übergangen.
 * 2. Abholen (persgmdexport, persgmdimportiert): „aktuell“ vermerkt das Datum, „arbeitet nicht
 *    mehr mit“ beendet die Zuordnung und ihre Aufgaben (wie Munus 1), ohne Rückmeldung nach vier
 *    Wochen wird nur vermerkt. Gemeldete Änderungen bleiben offen.
 * 3. Prüfen: Die Seite „Mitarbeiterrückmeldungen“ stellt alt und neu gegenüber; übernommen
 *    werden die ausgewählten Bereiche. Geänderte Kontaktdaten kommen als neues Kontaktdatum
 *    hinzu, das bisherige gilt für die Person als nicht mehr aktuell (andere Inhaber behalten es).
 */
class Mitarbeiteraktualisierung
{
    public const QUELLE = 'Rückmeldung als Gemeindemitarbeiter';

    /** Rückmeldelinks: rm-Wert => Platzhalter */
    public const LINKS = [1 => 'Link_aktuell', 2 => 'Link_aendern', 3 => 'Link_nicht_mehr_aktuell'];

    public const BETREFF = 'Deine Mitarbeit in der Gemeinde {Gemeinde}';

    public const TEXT = "{Anrede}\n\nwir möchten unsere Angaben zu Deiner Mitarbeit in der Gemeinde {Gemeinde} aktuell halten. "
        ."Bei uns ist gespeichert: {Aufgaben}\n\nBitte klicke auf einen der Links:\n\n"
        ."Meine Angaben sind aktuell:\n{Link_aktuell}\n\nIch möchte meine Angaben ändern oder ergänzen:\n{Link_aendern}\n\n"
        ."Ich arbeite in der Gemeinde nicht mehr mit:\n{Link_nicht_mehr_aktuell}\n\nVielen Dank für Deine Mithilfe!";

    /** Bereiche einer Änderung => Bezeichnung */
    public const BEREICHE = ['person' => 'Persönliche Angaben', 'adresse' => 'Anschrift', 'email' => 'E-Mail-Adresse',
        'telefon' => 'Telefon', 'handy' => 'Handy', 'aufgaben' => 'Aufgaben'];

    private const PERSONENFELDER = ['geburtsname' => 'Geburtsname', 'weitere_vornamen' => 'Weitere Vornamen',
        'geburtsdatum' => 'Geburtsdatum', 'geburtsort' => 'Geburtsort'];

    private const AUFRUFE_MAX = 100;

    public function __construct(private Verbindung $verbindung = new Verbindung) {}

    /** Warum keine Anfrage möglich ist, oder null */
    public static function hinderungsgrund(PersonGemeinde $zuordnung): ?string
    {
        if (! Verbindung::eingerichtet()) {
            return 'Die Onlinekomponente ist nicht eingerichtet.';
        }
        if ($zuordnung->inaktuell) {
            return 'Die Zuordnung zur Gemeinde ist nicht mehr aktuell.';
        }
        $person = $zuordnung->person;
        if ($person === null || $person->trashed() || $person->anonymisiert) {
            return 'Die Person ist gelöscht oder anonymisiert.';
        }
        $mail = self::mailadresse($person);
        if ($mail === null) {
            return 'Die Person hat keine aktuelle E-Mail-Adresse.';
        }
        if ($mail->sperre_mitarbeiteraktualisierung) {
            return 'Die E-Mail-Adresse ist für die Mitarbeiteraktualisierung gesperrt.';
        }

        return null;
    }

    /**
     * Lädt die Angaben hoch und schickt die Mails. Zuordnungen, für die das nicht geht, werden
     * mit Grund übergangen.
     *
     * @param  Collection<int, PersonGemeinde>  $zuordnungen
     * @return array{versand: Mailversand|null, angefragt: int, uebergangen: list<string>}
     */
    public function anfragen(Collection $zuordnungen, Benutzer $benutzer, string $betreff = self::BETREFF, string $text = self::TEXT): array
    {
        Serienmail::pruefen($betreff, $text, []);
        $empfaenger = collect();
        $werte = [];
        $uebergangen = [];
        $fehler = null;
        try {
            foreach ($zuordnungen as $zuordnung) {
                $grund = self::hinderungsgrund($zuordnung);
                $name = $zuordnung->person?->name().' ('.$zuordnung->gemeinde?->bezeichnung().')';
                if ($grund !== null) {
                    $uebergangen[] = $name.': '.$grund;

                    continue;
                }
                $e = Empfaengerauswahl::person($zuordnung->person, false, $zuordnung->gemeinde?->bezeichnung());
                if (isset($werte[$e->schluessel()])) {
                    $uebergangen[] = $name.': Die Person bekommt schon eine Anfrage zu einer anderen Gemeinde; bitte später anfragen.';

                    continue;
                }
                $links = $this->hochladen($zuordnung, $benutzer);
                $empfaenger->push($e);
                $werte[$e->schluessel()] = ['Gemeinde' => (string) $zuordnung->gemeinde?->bezeichnung(),
                    'Aufgaben' => self::aufgabentext($zuordnung), ...$links];
            }
        } catch (OnlineFehler $f) {
            $fehler = $f;
        }
        $this->protokollieren('mitarbeiteraktualisierung', count($werte), $fehler);
        if ($fehler !== null && $werte === []) {
            throw $fehler;
        }
        if ($fehler !== null) {
            $uebergangen[] = 'Abgebrochen: '.$fehler->getMessage();
        }
        if ($werte === []) {
            return ['versand' => null, 'angefragt' => 0, 'uebergangen' => $uebergangen];
        }

        $kreis = 'Aktualisierung Gemeindemitarbeiter: '.($empfaenger->count() === 1 ? $empfaenger->first()->name : $empfaenger->count().' Personen');
        $versand = Serienmail::versandAnlegen($empfaenger, $betreff, $text, [], $benutzer, $kreis, Mailversand::MITARBEITER, zusatzwerte: $werte);
        foreach ($versand->empfaenger as $zeile) {
            $link = $werte[$zeile->empfaenger_typ.':'.$zeile->empfaenger_id]['Link_aendern'] ?? null;
            if ($link !== null) {
                $zeile->update(['link' => $link]);
            }
        }
        while (Serienmail::paket($versand) > 0) {
            // alle Mails senden
        }

        return ['versand' => $versand, 'angefragt' => count($werte), 'uebergangen' => $uebergangen];
    }

    /**
     * Lädt eine Zuordnung mit neuem Zugangscode hoch; eine frühere, noch nicht abgeholte Abfrage
     * wird dabei ersetzt. Liefert die drei Links.
     *
     * @return array<string, string>
     */
    public function hochladen(PersonGemeinde $zuordnung, Benutzer $benutzer): array
    {
        $person = $zuordnung->person;
        $gemeinde = $zuordnung->gemeinde;
        $code = Str::random(40);
        $adresse = Adresse::query()->find(self::kontakt($person->adressen(), 'adressen')?->id);
        $mail = self::mailadresse($person);
        $nummern = self::rufnummern($person);
        $nummer = fn (string $art, string $feld): string => (string) ($nummern[$art]?->{$feld} ?? '');

        $this->verbindung->sendenOderFehler('persgmdeintragen.php', [
            'Pers_ID' => $person->id, 'Pers_Nachname' => $person->nachname, 'Pers_Geburtsname' => (string) $person->geburtsname,
            'Pers_Vorname' => (string) ($person->rufname ?: $person->vorname), 'Pers_Vorname_Weitere' => (string) $person->weitere_vornamen,
            'Pers_Geburtsdatum' => $person->geburtsdatum?->format('Y-m-d') ?? '', 'Pers_Geburtsort' => (string) $person->geburtsort,
            'Pers_Geschlecht' => (int) $person->geschlecht,
            // Die Religion bleibt wie alle besonders schutzwürdigen Angaben in Munus.
            'Pers_Religion' => 0,
            'Adr_ID' => (int) $adresse?->id, 'Adr_Strasse' => (string) $adresse?->strasse, 'Adr_Nr_von' => (int) $adresse?->hausnummer_von,
            'Adr_Buchstabe' => (string) $adresse?->hausnummer_zusatz, 'Adr_PLZ' => (string) $adresse?->plz, 'Adr_Ort' => (string) $adresse?->ort,
            'Adr_Zusatz' => (string) $adresse?->zusatz,
            'Email_ID' => (int) $mail?->id, 'Email_Adresse' => (string) $mail?->adresse,
            ...collect(['Tel' => 'telefon', 'Handy' => 'handy'])->flatMap(fn (string $art, string $kurz): array => [
                $kurz.'_ID' => (int) ($nummern[$art]?->id), $kurz.'_Landesvorwahl' => $nummer($art, 'landesvorwahl'),
                $kurz.'_Vorwahl' => $nummer($art, 'vorwahl'),
                $kurz.'_Rufnummer' => $nummer($art, 'rufnummer').(filled($nummern[$art]?->durchwahl) ? '-'.$nummern[$art]->durchwahl : ''),
            ])->all(),
            'Gmd_ID' => $gemeinde->id, 'Gmd_Name' => (string) $gemeinde->name, 'Gmd_Ort' => (string) $gemeinde->ort,
            'Gmd_Konfession' => (int) $gemeinde->konfession, 'PersGmd_ID' => $zuordnung->id, 'PersGmd_Link_ZC' => $code,
            'PersGmd_Link_letzte_Abfrage_durch_Vorname' => (string) $benutzer->vorname,
            'PersGmd_Link_letzte_Abfrage_durch_Nachname' => (string) $benutzer->nachname,
        ], 'Gemeindemitarbeit '.$zuordnung->id.' hochladen');

        foreach ($zuordnung->aufgaben()->where('inaktuell', false)->orderBy('id')->get() as $aufgabe) {
            $this->verbindung->sendenOderFehler('pgmaeintragen.php', [
                'PGMA_ID' => $aufgabe->id, 'PersGmd_ID' => $zuordnung->id, 'PGMA_Art' => $aufgabe->art, 'PGMA_Funktion' => $aufgabe->funktion,
                'PGMA_Funktion_Freitext' => (string) $aufgabe->funktion_freitext, 'PGMA_Beginn' => $aufgabe->beginn?->format('Y-m-d') ?? '',
                'PGMA_Ende' => $aufgabe->ende?->format('Y-m-d') ?? '', 'PGMA_inaktuell' => 0,
                'PGMA_Anlagedatum' => $aufgabe->angelegt_am?->format('Y-m-d H:i:s') ?? '', 'Benutzername' => $benutzer->name(),
            ], 'Aufgabe '.$aufgabe->id.' hochladen');
        }
        $zuordnung->forceFill(['rueckmeldecode' => $code, 'aktualisierung_angefragt_am' => now()])->save();

        return collect(self::LINKS)->mapWithKeys(fn (string $platzhalter, int $rm): array => [$platzhalter => self::link($zuordnung, $code, $rm)])->all();
    }

    public static function link(PersonGemeinde $zuordnung, string $code, int $rm): string
    {
        return Verbindung::adresse().'/persgmdrueckmeldung.php?'.http_build_query(['ha' => $code, 'pgid' => $zuordnung->id,
            'pid' => $zuordnung->person_id, 'gid' => $zuordnung->gemeinde_id, 'rm' => $rm], '', '&', PHP_QUERY_RFC3986);
    }

    /**
     * Holt die Rückmeldungen ab und markiert sie online als übernommen.
     *
     * @return array{anzahl: int, aktuell: int, geaendert: int, inaktuell: int, ohne: int, unbekannt: int}
     */
    public function abholen(?Benutzer $benutzer = null): array
    {
        $benutzer ??= auth()->user();
        $ergebnis = ['anzahl' => 0, 'aktuell' => 0, 'geaendert' => 0, 'inaktuell' => 0, 'ohne' => 0, 'unbekannt' => 0];
        try {
            for ($aufruf = 0; $aufruf < self::AUFRUFE_MAX; $aufruf++) {
                $antwort = $this->verbindung->pruefen($this->verbindung->holen('persgmdexport.php'), 'Rückmeldungen der Gemeindemitarbeiter abholen');
                $xml = self::xml($antwort->roh);
                $anzahl = 0;
                foreach ($xml->Gemeindemitarbeiter as $knoten) {
                    $anzahl++;
                    $art = $this->verarbeiten($knoten, $benutzer instanceof Benutzer ? $benutzer : null);
                    $ergebnis[$art]++;
                    $ergebnis['anzahl']++;
                    $this->verbindung->pruefen($this->verbindung->holen('persgmdimportiert.php', ['ID' => (int) $knoten->GM_ID,
                        'V' => $benutzer?->vorname ?? 'Munus', 'N' => $benutzer?->nachname ?? '']), 'Rückmeldung '.(int) $knoten->GM_ID.' als übernommen markieren');
                }
                if ($anzahl < Abholen::STAPEL) {
                    break;
                }
            }
        } catch (Throwable $e) {
            $this->protokollieren('mitarbeiterrueckmeldungen', 0, $e);
            throw $e instanceof OnlineFehler ? $e : new OnlineFehler('Beim Abholen ist ein Fehler aufgetreten: '.$e->getMessage(), previous: $e);
        }
        $this->protokollieren('mitarbeiterrueckmeldungen', $ergebnis['anzahl'], null);

        return $ergebnis;
    }

    /** @return 'aktuell'|'geaendert'|'inaktuell'|'ohne'|'unbekannt' */
    private function verarbeiten(SimpleXMLElement $k, ?Benutzer $benutzer): string
    {
        $zuordnung = PersonGemeinde::query()->find((int) $k->PersGmd_ID);
        $code = trim((string) $k->GM_Link_ZC);
        if ($zuordnung === null || $code === '' || blank($zuordnung->rueckmeldecode) || ! hash_equals((string) $zuordnung->rueckmeldecode, $code)) {
            return 'unbekannt';
        }
        $status = (int) $k->GM_Status;
        $datum = self::datum((string) $k->GM_Link_bestaetigt_am) ?? today();

        return DB::transaction(function () use ($zuordnung, $status, $datum, $k, $benutzer): string {
            $rueckmeldung = new Mitarbeiterrueckmeldung(['person_gemeinde_id' => $zuordnung->id, 'online_id' => (int) $k->GM_ID,
                'status' => $status, 'rueckgemeldet_am' => $status === Mitarbeiterrueckmeldung::OHNE_ANTWORT ? null : $datum]);
            $erledigt = ['stand' => Mitarbeiterrueckmeldung::ERLEDIGT, 'erledigt_am' => now(), 'erledigt_von' => $benutzer?->id];
            $zuordnung->forceFill(['rueckmeldecode' => null]);
            $art = match ($status) {
                Mitarbeiterrueckmeldung::AKTUELL => 'aktuell',
                Mitarbeiterrueckmeldung::GEAENDERT => 'geaendert',
                Mitarbeiterrueckmeldung::INAKTUELL => 'inaktuell',
                default => 'ohne',
            };
            if ($art === 'aktuell') {
                $zuordnung->aktualisierung_bestaetigt_am = $datum;
                $rueckmeldung->fill([...$erledigt, 'ergebnis' => 'Angaben bestätigt.']);
            } elseif ($art === 'inaktuell') {
                $rueckmeldung->fill([...$erledigt, 'ergebnis' => self::beenden($zuordnung, $datum)]);
            } elseif ($art === 'geaendert') {
                $rueckmeldung->fill(['stand' => Mitarbeiterrueckmeldung::OFFEN, 'daten' => self::daten($k)]);
            } else {
                $rueckmeldung->fill([...$erledigt, 'ergebnis' => 'Keine Antwort innerhalb von vier Wochen.']);
            }
            $zuordnung->save();
            $rueckmeldung->save();

            return $art;
        });
    }

    /** Zuordnung und ihre Aufgaben beenden (Munus 1: Prod_Update_PersGmd_XML, Aktion 3) */
    private static function beenden(PersonGemeinde $zuordnung, Carbon $datum): string
    {
        $aufgaben = $zuordnung->aufgaben()->where('inaktuell', false)->get();
        foreach ($aufgaben as $aufgabe) {
            $aufgabe->update(['inaktuell' => true, 'ende' => $aufgabe->ende ?? $datum]);
        }
        $zuordnung->fill(['inaktuell' => true, 'inaktuell_seit' => $datum, 'aktualisierung_bestaetigt_am' => $datum]);

        return 'Mitarbeit beendet'.($aufgaben->isEmpty() ? '.' : ', '.$aufgaben->count().' Aufgabe(n) beendet.');
    }

    /** @return array<string, mixed> gemeldete Angaben */
    private static function daten(SimpleXMLElement $k): array
    {
        $t = fn (string $feld): string => trim((string) $k->{$feld});
        $aufgaben = [];
        foreach ($k->Aufgaben->Aufgabe ?? [] as $a) {
            $aufgaben[] = ['id' => (int) $a->PGMA_ID, 'art' => (int) $a->PGMA_Art, 'funktion' => (int) $a->PGMA_Funktion,
                'freitext' => trim((string) $a->PGMA_Funktion_Freitext) ?: null, 'beginn' => self::datum((string) $a->PGMA_Beginn)?->toDateString(),
                'ende' => self::datum((string) $a->PGMA_Ende)?->toDateString(), 'beendet' => (int) $a->PGMA_inaktuell !== 0];
        }

        return [
            'person' => ['geburtsname' => $t('Pers_Geburtsname'), 'weitere_vornamen' => $t('Pers_Vorname_Weitere'),
                'geburtsdatum' => self::datum($t('Pers_Geburtsdatum'))?->toDateString(), 'geburtsort' => $t('Pers_Geburtsort'),
                'religion' => (int) $k->Pers_Religion],
            'adresse' => ['id' => (int) $k->Adr_ID, 'strasse' => $t('Adr_Strasse'), 'hausnummer_von' => (int) $k->Adr_Nr_von ?: null,
                'hausnummer_zusatz' => $t('Adr_Buchstabe'), 'plz' => $t('Adr_PLZ'), 'ort' => $t('Adr_Ort'), 'zusatz' => $t('Adr_Zusatz')],
            'email' => ['id' => (int) $k->Email_ID, 'adresse' => $t('Email_Adresse')],
            ...collect(['telefon' => 'Tel', 'handy' => 'Handy'])->map(fn (string $kurz): array => [
                'id' => (int) $k->{$kurz.'_ID'}, 'landesvorwahl' => $t($kurz.'_Landesvorwahl'), 'vorwahl' => $t($kurz.'_Vorwahl'),
                'rufnummer' => $t($kurz.'_Rufnummer')])->all(),
            'aufgaben' => $aufgaben,
        ];
    }

    /**
     * Gegenüberstellung je Bereich: Zeilen mit Feld, bisher und neu; nur Bereiche mit Änderungen.
     *
     * @return array<string, list<array{feld: string, alt: string, neu: string}>>
     */
    public static function vergleich(Mitarbeiterrueckmeldung $r): array
    {
        $d = $r->daten ?? [];
        $zuordnung = $r->personGemeinde;
        $person = $zuordnung?->person;
        if ($person === null || $d === []) {
            return [];
        }
        $bereiche = [];
        foreach (self::PERSONENFELDER as $feld => $bezeichnung) {
            $alt = $feld === 'geburtsdatum' ? $person->geburtsdatum?->format('d.m.Y') : $person->{$feld};
            $neu = $feld === 'geburtsdatum' ? (filled($d['person'][$feld] ?? null) ? Carbon::parse($d['person'][$feld])->format('d.m.Y') : '') : ($d['person'][$feld] ?? '');
            if (filled($neu) && (string) $alt !== (string) $neu) {
                $bereiche['person'][] = ['feld' => $bezeichnung, 'alt' => (string) $alt, 'neu' => (string) $neu];
            }
        }
        if (($d['person']['religion'] ?? 0) > 0 && (int) $person->religion !== (int) $d['person']['religion']) {
            $sichtbar = (bool) auth()->user()?->darf('personen.religion');
            $bereiche['person'][] = ['feld' => 'Religion', 'alt' => $sichtbar ? (string) Katalogwert::klartext(Person::KATALOG_RELIGION, (int) $person->religion) : 'nicht sichtbar',
                'neu' => $sichtbar ? (string) Katalogwert::klartext(Person::KATALOG_RELIGION, (int) $d['person']['religion']) : 'angegeben (sichtbar nur mit dem Recht „Religion“)'];
        }
        $adresse = Adresse::query()->find(self::kontakt($person->adressen(), 'adressen')?->id);
        $alt = self::adresstext($adresse?->only(['strasse', 'hausnummer_von', 'hausnummer_zusatz', 'plz', 'ort', 'zusatz']) ?? []);
        $neu = self::adresstext($d['adresse'] ?? []);
        if ($neu !== '' && $alt !== $neu) {
            $bereiche['adresse'][] = ['feld' => 'Anschrift', 'alt' => $alt, 'neu' => $neu];
        }
        $alt = (string) self::mailadresse($person)?->adresse;
        $neu = (string) ($d['email']['adresse'] ?? '');
        if ($neu !== '' && mb_strtolower($alt) !== mb_strtolower($neu)) {
            $bereiche['email'][] = ['feld' => 'E-Mail-Adresse', 'alt' => $alt, 'neu' => $neu];
        }
        $nummern = self::rufnummern($person);
        foreach (['telefon' => 'Telefon', 'handy' => 'Handy'] as $art => $bezeichnung) {
            $alt = $nummern[$art] ? self::nummerntext($nummern[$art]->only(['landesvorwahl', 'vorwahl', 'rufnummer', 'durchwahl'])) : '';
            $neu = self::nummerntext($d[$art] ?? []);
            if ($alt !== $neu && ($neu !== '' || ($d[$art]['id'] ?? 0) > 0)) {
                $bereiche[$art][] = ['feld' => $bezeichnung, 'alt' => $alt, 'neu' => $neu === '' ? '(gelöscht)' : $neu];
            }
        }
        foreach ($d['aufgaben'] ?? [] as $a) {
            $aufgabe = (new PersonGemeindeAufgabe)->forceFill(['art' => $a['art'], 'funktion' => $a['funktion'], 'funktion_freitext' => $a['freitext']]);
            if ($a['id'] === 0 && ! $a['beendet']) {
                $bereiche['aufgaben'][] = ['feld' => 'Neue Aufgabe', 'alt' => '', 'neu' => $aufgabe->bezeichnung()];
            } elseif ($a['id'] > 0 && $a['beendet'] && $zuordnung->aufgaben()->whereKey($a['id'])->where('inaktuell', false)->exists()) {
                $bereiche['aufgaben'][] = ['feld' => 'Aufgabe beendet', 'alt' => $aufgabe->bezeichnung(), 'neu' => 'beendet'];
            }
        }

        return $bereiche;
    }

    /**
     * Übernimmt die gewählten Bereiche einer gemeldeten Änderung.
     *
     * @param  list<string>  $bereiche
     */
    public static function uebernehmen(Mitarbeiterrueckmeldung $r, array $bereiche, ?Benutzer $benutzer = null): string
    {
        if ($r->stand !== Mitarbeiterrueckmeldung::OFFEN) {
            throw ValidationException::withMessages(['stand' => 'Die Rückmeldung ist schon erledigt.']);
        }
        $zuordnung = $r->personGemeinde;
        $person = $zuordnung?->person;
        if ($person === null) {
            throw ValidationException::withMessages(['person' => 'Die Person oder ihre Zuordnung zur Gemeinde gibt es nicht mehr.']);
        }
        $vergleich = self::vergleich($r);
        $d = $r->daten ?? [];

        return DB::transaction(function () use ($r, $bereiche, $benutzer, $zuordnung, $person, $vergleich, $d): string {
            $erledigt = [];
            foreach (array_intersect(array_keys($vergleich), $bereiche) as $bereich) {
                match ($bereich) {
                    'person' => self::personAendern($person, $d['person']),
                    'adresse' => self::adresseAendern($person, $d['adresse']),
                    'email' => self::kontaktErsetzen($person->emailadressen(), self::mailadresse($person),
                        Emailadresse::query()->where('aktuell', true)->where('adresse', $d['email']['adresse']),
                        fn () => Emailadresse::query()->create(['adresse' => $d['email']['adresse'], 'privat' => true])),
                    'aufgaben' => self::aufgabenAendern($zuordnung, $d['aufgaben'], $r->rueckgemeldet_am ?? today()),
                    default => self::rufnummerAendern($person, $bereich, $d[$bereich]),
                };
                $erledigt[] = self::BEREICHE[$bereich];
            }
            $ergebnis = $erledigt === [] ? 'Keine Änderung übernommen.' : 'Übernommen: '.implode(', ', $erledigt).'.';
            $zuordnung->update(['aktualisierung_bestaetigt_am' => $r->rueckgemeldet_am ?? today()]);
            $r->update(['stand' => Mitarbeiterrueckmeldung::UEBERNOMMEN, 'daten' => null, 'ergebnis' => $ergebnis,
                'erledigt_am' => now(), 'erledigt_von' => ($benutzer ?? auth()->user())?->id]);

            return $ergebnis;
        });
    }

    public static function verwerfen(Mitarbeiterrueckmeldung $r, ?Benutzer $benutzer = null): void
    {
        $r->update(['stand' => Mitarbeiterrueckmeldung::VERWORFEN, 'daten' => null, 'ergebnis' => 'Änderungen verworfen.',
            'erledigt_am' => now(), 'erledigt_von' => ($benutzer ?? auth()->user())?->id]);
    }

    /** @param  array<string, mixed>  $neu */
    private static function personAendern(Person $person, array $neu): void
    {
        foreach (array_keys(self::PERSONENFELDER) as $feld) {
            // Ein gespeichertes Geburtsdatum ändert die Onlinekomponente nicht, sie ergänzt nur.
            if (filled($neu[$feld] ?? null) && ($feld !== 'geburtsdatum' || $person->geburtsdatum === null)) {
                $person->{$feld} = $neu[$feld];
            }
        }
        if (($neu['religion'] ?? 0) > 0 && auth()->user()?->darf('personen.religion')) {
            $person->religion = (string) $neu['religion'];
        }
        $person->save();
    }

    /** @param  array<string, mixed>  $neu */
    private static function adresseAendern(Person $person, array $neu): void
    {
        $werte = ['strasse' => $neu['strasse'], 'hausnummer_von' => $neu['hausnummer_von'], 'hausnummer_zusatz' => $neu['hausnummer_zusatz'] ?: null,
            'plz' => $neu['plz'], 'ort' => $neu['ort']];
        $suche = Adresse::query()->where('aktuell', true);
        foreach ($werte as $feld => $wert) {
            $wert === null ? $suche->where(fn (Builder $q) => $q->whereNull($feld)->orWhere($feld, $feld === 'hausnummer_von' ? 0 : ''))
                : $suche->where($feld, $wert);
        }
        self::kontaktErsetzen($person->adressen(), Adresse::query()->find(self::kontakt($person->adressen(), 'adressen')?->id), $suche,
            fn () => Adresse::query()->create([...$werte, 'zusatz' => $neu['zusatz'] ?: null, 'quelle' => self::QUELLE]));
    }

    /** @param  array<string, mixed>  $neu */
    private static function rufnummerAendern(Person $person, string $art, array $neu): void
    {
        $alt = self::rufnummern($person)[$art];
        if (blank($neu['rufnummer'] ?? null)) {
            if ($alt !== null) {
                $person->rufnummern()->updateExistingPivot($alt->id, ['inaktuell' => true]);
            }

            return;
        }
        $werte = ['landesvorwahl' => $neu['landesvorwahl'] ?: null, 'vorwahl' => $neu['vorwahl'] ?: null, 'rufnummer' => $neu['rufnummer']];
        $merkmale = ['telefon' => ['privat' => true], 'handy' => ['mobil' => true, 'privat' => true]][$art];
        $suche = Rufnummer::query()->where('aktuell', true)->where('rufnummer', $werte['rufnummer'])
            ->where(fn (Builder $q) => $werte['vorwahl'] === null ? $q->whereNull('vorwahl')->orWhere('vorwahl', '') : $q->where('vorwahl', $werte['vorwahl']));
        self::kontaktErsetzen($person->rufnummern(), $alt, $suche, fn () => Rufnummer::query()->create([...$werte, ...$merkmale]));
    }

    /**
     * Ordnet das neue Kontaktdatum zu (ein gleiches vorhandenes oder ein neues) und setzt das
     * bisherige für die Person auf „nicht mehr aktuell“.
     */
    private static function kontaktErsetzen(MorphToMany $beziehung, ?object $alt, Builder $suche, callable $anlegen): void
    {
        $tabelle = $suche->getModel()->getTable();
        $eigenes = (clone $suche)->whereIn($tabelle.'.id', $beziehung->pluck($tabelle.'.id')->all())->first();
        if ($eigenes !== null) {
            $beziehung->updateExistingPivot($eigenes->id, ['inaktuell' => false]);
            $neu = $eigenes;
        } else {
            $treffer = (clone $suche)->limit(2)->get();
            $neu = $treffer->count() === 1 ? $treffer->first() : $anlegen();
            $beziehung->attach($neu, ['zuordnung_quelle' => self::QUELLE]);
        }
        if ($alt !== null && $alt->id !== $neu->id) {
            $beziehung->updateExistingPivot($alt->id, ['inaktuell' => true]);
        }
    }

    /** @param  list<array<string, mixed>>  $aufgaben */
    private static function aufgabenAendern(PersonGemeinde $zuordnung, array $aufgaben, Carbon $datum): void
    {
        foreach ($aufgaben as $a) {
            if ($a['id'] === 0 && ! $a['beendet'] && $a['art'] > 0 && ($a['funktion'] > 0 || filled($a['freitext']))) {
                $zuordnung->aufgaben()->create(['art' => $a['art'], 'funktion' => $a['funktion'] ?: PersonGemeindeAufgabe::FUNKTION_FREITEXT,
                    'funktion_freitext' => $a['freitext'], 'beginn' => $a['beginn'] ?? $datum]);
            } elseif ($a['id'] > 0 && $a['beendet']) {
                $aufgabe = $zuordnung->aufgaben()->whereKey($a['id'])->where('inaktuell', false)->first();
                $aufgabe?->update(['inaktuell' => true, 'ende' => $a['ende'] ?? $datum]);
            }
        }
    }

    /** Aktuelle Anschrift der Person (dieselbe, die hochgeladen wird) */
    public static function adresse(Person $person): ?Adresse
    {
        $kontakt = self::kontakt($person->adressen(), 'adressen');

        return $kontakt === null ? null : Adresse::query()->find($kontakt->id);
    }

    /** Aktuelle E-Mail-Adresse der Person (dieselbe, an die Serienmails gehen) */
    public static function mailadresse(Person $person): ?Emailadresse
    {
        $kontakt = self::kontakt($person->emailadressen(), 'emailadressen');

        return $kontakt === null ? null : Emailadresse::query()->find($kontakt->id);
    }

    /** Zuletzt geändertes aktuelles Kontaktdatum, wie in Anschrift */
    private static function kontakt(MorphToMany $beziehung, string $tabelle): ?object
    {
        $zuordnung = $beziehung->getTable();

        return $beziehung->wherePivot('inaktuell', false)->where($tabelle.'.aktuell', true)
            ->reorder()->orderByDesc($zuordnung.'.geaendert_am')->orderByDesc($zuordnung.'.id')->first();
    }

    /** Aktuelle Telefon- und Handynummer (Faxnummern zählen nicht) @return array{telefon: Rufnummer|null, handy: Rufnummer|null} */
    public static function rufnummern(Person $person): array
    {
        $zuordnung = $person->rufnummern()->getTable();
        $alle = $person->rufnummern()->wherePivot('inaktuell', false)->where('rufnummern.aktuell', true)
            ->reorder()->orderByDesc($zuordnung.'.geaendert_am')->orderByDesc($zuordnung.'.id')->get();

        return ['telefon' => $alle->first(fn (Rufnummer $r) => ! $r->mobil && ! $r->fax),
            'handy' => $alle->first(fn (Rufnummer $r) => $r->mobil && ! $r->fax)];
    }

    /** z. B. „Jugendarbeit (ehrenamtlich), Musik (ehrenamtlich)“ */
    public static function aufgabentext(PersonGemeinde $zuordnung): string
    {
        $aufgaben = $zuordnung->aufgaben()->where('inaktuell', false)->orderBy('id')->get()->map->bezeichnung()->all();
        if (filled($zuordnung->sonstige_aufgabe)) {
            $aufgaben[] = $zuordnung->sonstige_aufgabe;
        }

        return $aufgaben === [] ? 'keine Aufgabe' : implode(', ', $aufgaben);
    }

    /** @param  array<string, mixed>  $a */
    private static function adresstext(array $a): string
    {
        $strasse = trim(($a['strasse'] ?? '').' '.(($a['hausnummer_von'] ?? null) ?: '').($a['hausnummer_zusatz'] ?? ''));
        $ort = trim(($a['plz'] ?? '').' '.($a['ort'] ?? ''));

        return implode(', ', array_filter([$a['zusatz'] ?? null, $strasse, $ort], fn ($t) => filled($t)));
    }

    /** @param  array<string, mixed>  $n */
    private static function nummerntext(array $n): string
    {
        $nummer = trim(($n['vorwahl'] ?? '').' '.($n['rufnummer'] ?? ''));
        if ($nummer === '') {
            return '';
        }
        if (filled($n['durchwahl'] ?? null)) {
            $nummer .= '-'.$n['durchwahl'];
        }

        return trim(($n['landesvorwahl'] ?? '').' '.$nummer);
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

    private static function xml(string $roh): SimpleXMLElement
    {
        $vorher = libxml_use_internal_errors(true);
        $xml = simplexml_load_string(trim($roh), options: LIBXML_NONET | LIBXML_NOCDATA);
        libxml_clear_errors();
        libxml_use_internal_errors($vorher);
        if ($xml === false) {
            throw new OnlineFehler('Rückmeldungen der Gemeindemitarbeiter: Die Antwort der Onlinekomponente ist kein gültiges XML.');
        }

        return $xml;
    }

    private function protokollieren(string $art, int $anzahl, ?Throwable $fehler): void
    {
        OnlineAbgleich::query()->create(['art' => $art, 'erfolgreich' => $fehler === null, 'anzahl' => $anzahl,
            'meldung' => $fehler === null ? null : Str::limit($fehler->getMessage(), 2000), 'angelegt_von' => auth()->id()]);
    }
}

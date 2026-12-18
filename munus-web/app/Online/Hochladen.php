<?php

namespace App\Online;

use App\Models\Einstellung;
use App\Models\Freizeit;
use App\Models\Freizeitdokument;
use App\Models\Freizeitoption;
use App\Models\Katalogwert;
use App\Models\Newsletter;
use App\Models\OnlineAbgleich;
use App\Models\Ressource;
use App\Models\Verband;
use App\Versand\Druck;
use App\Versand\Empfaengerauswahl;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Str;
use Throwable;

/**
 * Lädt Daten aus der Verwaltung in die Onlinekomponente: Katalogwerte, Freizeiten mit Optionen,
 * Gruppen, weiteren Veranstaltern und Dokumenten sowie die Verbandsliste der App. Jeder
 * Abgleich wird in online_abgleiche protokolliert (ohne Personendaten).
 *
 * Wie in Munus 1 ersetzt ein erneutes Hochladen die bisherigen Angaben: Erst wird gelöscht, was
 * aus der Verwaltung stammt, dann neu eingetragen. Online erfasste, noch nicht abgeholte Daten
 * (Anmeldungen, neue Gruppen) bleiben dabei erhalten.
 */
class Hochladen
{
    /** Kataloge, die nur die Verwaltung braucht (Rechte, Rollen) */
    public const NUR_INTERN = [47, 48];

    public function __construct(private Verbindung $verbindung = new Verbindung) {}

    /** Verband der Verwaltung (Absender aus den Einstellungen) */
    public static function verbandId(): int
    {
        return (int) Einstellung::wert(Druck::EINSTELLUNG_ABSENDER);
    }

    /** Anmeldeadresse einer Freizeit in der Onlinekomponente */
    public static function anmeldeadresse(Freizeit $freizeit): ?string
    {
        if (filled($freizeit->online_adresse_extern)) {
            return $freizeit->online_adresse_extern;
        }

        return Verbindung::eingerichtet() ? Verbindung::adresse().'/formular.php?fz='.$freizeit->id : null;
    }

    /**
     * Adresse für den QR-Code des Anmeldeformulars (Munus 1: „&qi=qr“ als Quelle der Anmeldung).
     * Die Gruppenanmeldung („&ga=1“) gibt es nur im Formular der Onlinekomponente.
     */
    public static function qrAdresse(Freizeit $freizeit, bool $gruppenanmeldung = false): ?string
    {
        if (filled($freizeit->online_adresse_extern)) {
            return $gruppenanmeldung ? null : $freizeit->online_adresse_extern;
        }
        $adresse = self::anmeldeadresse($freizeit);

        return $adresse === null ? null : $adresse.($gruppenanmeldung ? '&ga=1' : '').'&qi=qr';
    }

    /**
     * @return array{serverzeit: int|null, abweichung: int|null, freizeiten: int|null, katalogwerte: int|null, php: string|null}
     */
    public function verbindungstest(): array
    {
        return $this->protokollieren('verbindungstest', null, function (): array {
            $antwort = $this->verbindung->pruefen($this->verbindung->holen('verbindungstest.php'), 'Verbindungstest');
            $serverzeit = $antwort->wert('Serverzeit') !== null ? (int) $antwort->wert('Serverzeit') : null;
            $ergebnis = [
                'serverzeit' => $serverzeit,
                'abweichung' => $serverzeit !== null ? $serverzeit - now()->getTimestamp() : null,
                'freizeiten' => $antwort->wert('Freizeiten') !== null ? (int) $antwort->wert('Freizeiten') : null,
                'katalogwerte' => $antwort->wert('Katalogwerte') !== null ? (int) $antwort->wert('Katalogwerte') : null,
                'php' => $antwort->wert('PHP'),
            ];

            return [0, $ergebnis];
        });
    }

    /**
     * Ersetzt alle Katalogwerte der Onlinekomponente in einem Aufruf. Liefert die Anzahl.
     * Kennt eine ältere Onlinekomponente die Schnittstelle noch nicht, geht es wie früher Wert
     * für Wert (viele Aufrufe, bei manchen Webservern zu viele).
     */
    public function kataloge(): int
    {
        return $this->protokollieren('kataloge', null, function (): array {
            $werte = Katalogwert::query()->whereNotIn('katalog', self::NUR_INTERN)->orderBy('katalog')->orderBy('wert')->get()
                ->map(fn (Katalogwert $wert): array => [
                    'Kat_ID' => $wert->id,
                    'Kat_Schluessel' => $wert->katalog,
                    'Kat_Wert' => $wert->wert,
                    'Kat_Kuerzel' => Str::limit((string) $wert->kuerzel, 20, ''),
                    'Kat_Klartext' => (string) $wert->klartext,
                    'Kat_Beschreibung' => Str::limit((string) $wert->beschreibung, 255, ''),
                    // Wahrheitswerte wie in Access als -1 und 0
                    'Kat_nicht_loeschbar' => $wert->nicht_loeschbar ? -1 : 0,
                    'Kat_inaktuell' => $wert->inaktuell ? -1 : 0,
                ])->all();
            $anzahl = count($werte);

            try {
                $antwort = $this->verbindung->sendenOderFehler('katalogwerte_liste_insert.php', [
                    'Benutzer_ID' => (int) auth()->id(),
                    'VER_ID' => self::verbandId(),
                    'Anzahl' => $anzahl,
                    'Katalogwerte' => json_encode($werte, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR),
                ], 'Katalogwerte hochladen');
            } catch (SchnittstelleFehlt) {
                return $this->katalogeEinzeln($werte);
            }
            if ($antwort->rueckmeldung !== $anzahl) {
                throw new OnlineFehler("Katalogwerte hochladen: Die Onlinekomponente hat {$antwort->rueckmeldung} statt $anzahl Werte übernommen.");
            }

            return [$anzahl, $anzahl];
        });
    }

    /**
     * Für ältere Onlinekomponenten ohne katalogwerte_liste_insert.php.
     *
     * @param  list<array<string, int|string>>  $werte
     * @return array{int, int}
     */
    private function katalogeEinzeln(array $werte): array
    {
        $this->verbindung->sendenOderFehler('katalogwerte_delete.php', [], 'Alte Katalogwerte löschen');
        $anzahl = 0;
        foreach ($werte as $wert) {
            $this->verbindung->sendenOderFehler('katalogwerte_insert.php', [
                'VER_ID' => self::verbandId(),
                ...$wert,
                'Benutzer_ID' => (int) auth()->id(),
            ], "Katalogwert {$wert['Kat_Schluessel']}/{$wert['Kat_Wert']}");
            $anzahl++;
        }

        return [$anzahl, $anzahl];
    }

    /**
     * Was einer Onlineanmeldung im Weg steht. Leer = Freizeit kann hochgeladen werden.
     *
     * @return list<string>
     */
    public static function pruefen(Freizeit $freizeit): array
    {
        $fehler = [];
        if ($freizeit->trashed()) {
            $fehler[] = 'Die Freizeit ist gelöscht.';
        }
        // Pflichtangaben aus Munus 1 (Freizeit_Plausibilitäten), die erst online gebraucht werden
        $pflicht = ['beginn' => 'der Beginn', 'ende' => 'das Ende', 'art' => 'die Art', 'ort' => 'der Ort', 'land' => 'das Land',
            'alter_min' => 'das Mindestalter', 'alter_max' => 'das Höchstalter', 'teilnehmer_max' => 'die Höchstzahl der Teilnehmer'];
        $fehlend = array_values(array_filter($pflicht, fn (string $feld): bool => blank($freizeit->{$feld}), ARRAY_FILTER_USE_KEY));
        if ($fehlend !== []) {
            $fehler[] = 'Es fehlen noch '.self::aufzaehlung($fehlend).'.';
        }
        if (! $freizeit->online_einzelanmeldung && ! $freizeit->online_gruppenanmeldung && blank($freizeit->online_mitarbeitercode)) {
            $fehler[] = 'Es ist weder die Anmeldung durch die Teilnehmer noch durch Gruppenleiter oder Mitarbeiter möglich.';
        }
        if ($freizeit->online_gruppenanmeldung && ! $freizeit->online_gruppe) {
            $fehler[] = 'Für die Gruppenanmeldung muss das Feld „Gruppe“ im Formular eingeschaltet sein.';
        }
        if ($freizeit->online_gruppe && ! self::gruppen($freizeit)->count()) {
            $fehler[] = 'Das Feld „Gruppe“ ist eingeschaltet, aber die Freizeit hat keine Gruppe, die online angeboten wird.';
        }
        if (filled($freizeit->online_mitarbeitercode) && self::mitarbeitercode($freizeit->online_mitarbeitercode) === '') {
            $fehler[] = 'Der Mitarbeitercode muss 4 bis 16 Zeichen lang sein und darf nur Buchstaben A–Z und Ziffern enthalten.';
        }
        foreach (self::optionen($freizeit) as $option) {
            // Das Formular bietet je Option eine Auswahlliste; mit nur einem Eintrag gäbe es nichts zu wählen.
            if (self::auswahl($option)->count() < 2) {
                $fehler[] = "Die Option „{$option->titel}“ braucht mindestens zwei Auswahlmöglichkeiten, die online angeboten werden.";
            }
        }

        return $fehler;
    }

    /** „a, b und c“ */
    private static function aufzaehlung(array $teile): string
    {
        $letzter = array_pop($teile);

        return $teile === [] ? $letzter : implode(', ', $teile).' und '.$letzter;
    }

    /** Lädt eine Freizeit mit allem, was dazugehört, hoch. Liefert die Zahl der übertragenen Einträge. */
    public function freizeit(Freizeit $freizeit): int
    {
        return $this->protokollieren('freizeit', $freizeit, function () use ($freizeit): array {
            if ($fehler = self::pruefen($freizeit)) {
                throw new OnlineFehler('Die Freizeit kann nicht online gestellt werden: '.implode(' ', $fehler));
            }
            if (blank($freizeit->online_zugangscode)) {
                $freizeit->online_zugangscode = Str::random(16);
                $freizeit->saveQuietly();
            }

            $v = $this->verbindung;
            $fz = ['FZ_ID' => $freizeit->id];
            // Bisherige Angaben aus der Verwaltung entfernen (online erfasste bleiben)
            $v->sendenOderFehler('freizeitoptionen_delete.php', ['Aufrufart' => 1, ...$fz, 'FZO_ID' => 0], 'Optionen entfernen');
            foreach ([Ressource::KATEGORIE_AUSWAHL, Ressource::KATEGORIE_GRUPPE] as $kategorie) {
                $v->sendenOderFehler('ressourcen_delete.php', ['Aufrufart' => 1, ...$fz, 'FZO_ID' => 0, 'Res_ID' => 0, 'Res_Kategorie' => $kategorie], 'Ressourcen entfernen');
            }
            $v->sendenOderFehler('dokumentenspeicher_delete.php', ['Aufrufart' => 1, ...$fz, 'DS_ID' => 0], 'Dokumente entfernen');
            $v->sendenOderFehler('fzver_delete.php', [...$fz, 'VER_ID' => 0], 'Weitere Veranstalter entfernen');

            $anzahl = 0;
            foreach (self::optionen($freizeit) as $option) {
                $v->sendenOderFehler('freizeitoptionen_insert.php', [
                    'fzoid' => $option->id, 'fzid' => $freizeit->id, 'fzot' => $option->titel, 'fzob' => (string) $option->beschreibung,
                    'app' => $option->anzahl_pro_person, 'afo' => 1,
                    'oas' => $option->oberste_auswahl_standard, 'Ben' => $this->benutzername(),
                ], "Option „{$option->titel}“");
                $anzahl++;
                foreach (self::auswahl($option) as $ressource) {
                    $this->ressource($ressource, $freizeit, $option->id);
                    $anzahl++;
                }
            }
            if ($freizeit->online_gruppe) {
                foreach (self::gruppen($freizeit) as $gruppe) {
                    $this->ressource($gruppe, $freizeit, 0);
                    $anzahl++;
                }
            }
            foreach ($freizeit->weitereVeranstalter as $verband) {
                $v->sendenOderFehler('fzver_insert.php', [...$fz, 'VER_ID' => $verband->id, 'Benutzer_ID' => (int) auth()->id()], 'Weiterer Veranstalter');
                $anzahl++;
            }
            foreach ($freizeit->dokumente as $dokument) {
                $this->dokument($dokument, $freizeit);
                $anzahl++;
            }

            $v->sendenOderFehler('freizeiten_insert.php', $this->freizeitfelder($freizeit), 'Freizeit eintragen');
            $anzahl++;

            $freizeit->forceFill(['online' => true, 'online_am' => now(), 'online_von' => auth()->id()])->saveQuietly();

            return [$anzahl, $anzahl];
        });
    }

    /** Entfernt eine Freizeit aus der Onlinekomponente (mit Optionen, Gruppen und Dokumenten). */
    public function freizeitEntfernen(Freizeit $freizeit): void
    {
        $this->protokollieren('freizeit_entfernen', $freizeit, function () use ($freizeit): array {
            $this->verbindung->sendenOderFehler('freizeiten_delete.php', ['FZ_ID' => $freizeit->id], 'Freizeit entfernen');
            $freizeit->forceFill(['online' => false, 'online_am' => now(), 'online_von' => auth()->id()])->saveQuietly();

            return [1, null];
        });
    }

    /**
     * Ersetzt die Newsletter des Verbands in der Onlinekomponente durch die aktuellen (Munus 1:
     * Newsletter_online_stellen). Dort wählen Besucher ihre Abos aus. Liefert die Anzahl.
     */
    public function newsletter(): int
    {
        return $this->protokollieren('newsletter', null, function (): array {
            $verband = self::verbandId();
            $this->verbindung->sendenOderFehler('newsletter_insert.php', ['Aufrufart' => 2, 'VER_ID' => $verband], 'Newsletter entfernen');
            $anzahl = 0;
            foreach (Newsletter::query()->where('aktuell', true)->orderBy('titel')->get() as $newsletter) {
                $this->verbindung->sendenOderFehler('newsletter_insert.php', ['Aufrufart' => 1, 'NL_ID' => $newsletter->id, 'VER_ID' => $verband,
                    'NL_Titel' => $newsletter->titel, 'NL_Beschreibung' => (string) $newsletter->beschreibung,
                    'NL_Upload_durch' => $this->benutzername()], 'Newsletter „'.$newsletter->titel.'“ hochladen');
                $anzahl++;
            }

            return [$anzahl, $anzahl];
        });
    }

    /** Ersetzt die Verbandsliste der App (nur auf der zentralen Onlinekomponente). Liefert die Anzahl. */
    public function verbandsliste(): int
    {
        return $this->protokollieren('verbandsliste', null, function (): array {
            $felder = [];
            $anzahl = 0;
            $verbaende = Verband::query()->where('in_app_anzeigen', true)->whereNotNull('online_adresse')->orderBy('name')->get();
            foreach ($verbaende as $verband) {
                $adresse = self::adresseFuerApp($verband->online_adresse);
                if ($adresse === '') {
                    continue;
                }
                $anzahl++;
                $felder += [
                    'VER_ID_'.$anzahl => $verband->id,
                    'VER_Name_'.$anzahl => $verband->name,
                    'VER_Kuerzel_'.$anzahl => (string) $verband->kuerzel,
                    'VER_Art_'.$anzahl => (string) Katalogwert::klartext(42, $verband->art),
                    'VER_Webseite_'.$anzahl => self::adresseFuerApp($verband->homepage),
                    'VER_Online_URL_'.$anzahl => $adresse,
                ];
            }
            $antwort = $this->verbindung->senden('verbandsliste_insert.php', ['Benutzer_ID' => (int) auth()->id(), 'Anzahl' => $anzahl, ...$felder]);
            if ($antwort->status !== 200 || $antwort->knoten !== 'Verbandsliste' || $antwort->rueckmeldung < 0) {
                throw new OnlineFehler('Verbandsliste: '.($antwort->klartext ?: 'keine verwertbare Antwort').' Ist die Onlinekomponente als zentrale Verbandsliste eingerichtet ($VER_Verbandsliste_zentral)?');
            }

            return [$anzahl, $anzahl];
        });
    }

    /** Wie Munus 1: ohne Leerzeichen, mit https://, ohne „/“ am Ende */
    public static function adresseFuerApp(?string $adresse): string
    {
        $adresse = trim((string) $adresse);
        if ($adresse === '') {
            return '';
        }
        if (! str_contains($adresse, '://')) {
            $adresse = 'https://'.$adresse;
        }

        return rtrim($adresse, '/');
    }

    /** Wie in der Onlinekomponente: Großbuchstaben und Ziffern, 4 bis 16 Zeichen, sonst leer */
    public static function mitarbeitercode(?string $code): string
    {
        $code = strtoupper((string) preg_replace('/[\s\-_.]/u', '', (string) $code));

        return preg_match('/^[A-Z0-9]{4,16}$/', $code) ? $code : '';
    }

    /** @return Collection<int, Freizeitoption> */
    public static function optionen(Freizeit $freizeit)
    {
        return $freizeit->optionen()->where('aktuell', true)->where('online', true)->orderBy('id')->get();
    }

    /** @return Collection<int, Ressource> */
    public static function auswahl(Freizeitoption $option)
    {
        return $option->ressourcen()->where('aktuell', true)->where('online_gesperrt', false)->orderBy('sortierung')->orderBy('id')->get();
    }

    /** @return Collection<int, Ressource> */
    public static function gruppen(Freizeit $freizeit)
    {
        return $freizeit->ressourcen()->where('kategorie', Ressource::KATEGORIE_GRUPPE)->where('aktuell', true)
            ->where('online_gesperrt', false)->orderBy('sortierung')->orderBy('titel')->get();
    }

    private function ressource(Ressource $ressource, Freizeit $freizeit, int $optionId): void
    {
        $felder = [
            'Benutzer' => $this->benutzername(),
            'RES_ID' => $ressource->id,
            'FZO_ID' => $optionId,
            'FZ_ID' => $freizeit->id,
            'Pers_ID' => (int) $ressource->person_id,
            'Gmd_ID' => (int) $ressource->gemeinde_id,
            'XML_ID' => 0,
            'Res_Sortierung' => $ressource->sortierung,
            'Res_Zielgruppe' => $ressource->zielgruppe,
            'Res_Zugangscode' => (string) $ressource->zugangscode,
            'Res_nur_maennlich' => $ressource->nur_maennlich,
            'Res_nur_weiblich' => $ressource->nur_weiblich,
            'Res_Kategorie' => $ressource->kategorie,
            'Res_Titel' => $ressource->titel,
            'Res_Beschreibung' => (string) $ressource->beschreibung,
            'Res_Buchung' => (float) $ressource->aufpreis > 0,
            'Res_Buchung_Betrag' => number_format((float) $ressource->aufpreis, 2, '.', ''),
        ];
        // Mail des Gruppenleiters: Bei der Gruppenanmeldung benachrichtigt die Onlinekomponente ihn.
        if ($ressource->kategorie === Ressource::KATEGORIE_GRUPPE && $freizeit->online_gruppenanmeldung && $ressource->person !== null) {
            $felder['Pers_Emailadresse'] = (string) Empfaengerauswahl::person($ressource->person)->email;
        }
        $this->verbindung->sendenOderFehler('ressourcen_insert.php', $felder, "„{$ressource->titel}“");
    }

    private function dokument(Freizeitdokument $dokument, Freizeit $freizeit): void
    {
        $inhalt = $dokument->inhalt();
        if ($inhalt === null) {
            throw new OnlineFehler("Die Datei „{$dokument->dateiname}“ ist nicht mehr vorhanden.");
        }
        $antwort = $this->verbindung->hochladen('dokumentenspeicher_insert.php', [
            'DS_ID' => $dokument->id,
            'VER_ID' => self::verbandId(),
            'FZ_ID' => $freizeit->id,
            'DS_Versand' => false,
            'PersFZ_ID' => 0,
            'DS_Verwendungszweck' => $dokument->zweck,
            'DS_Zielgruppe' => 0,
            'DS_Dateiname' => pathinfo($dokument->dateiname, PATHINFO_FILENAME),
            'DS_Dateiendung' => $dokument->endung(),
            'DS_Copyright' => (string) $dokument->copyright,
            'DS_Copyright_Link' => (string) $dokument->copyright_link,
            'DS_Hashwert' => (string) $dokument->hashwert,
            'Benutzer' => $this->benutzername(),
        ], 'uploadfile', $inhalt, $dokument->dateiname);
        $this->verbindung->pruefen($antwort, "Datei „{$dokument->dateiname}“");
    }

    /** @return array<string, scalar|null> */
    private function freizeitfelder(Freizeit $f): array
    {
        $betrag = fn ($wert): string => number_format((float) $wert, 2, '.', '');
        $datum = fn ($wert): string => $wert?->format('Y-m-d') ?? '';

        $felder = [
            'Benutzername' => $this->benutzername(),
            'VER_ID' => self::verbandId() ?: (int) $f->verband_id,
            'FZ_ID' => $f->id,
            'FZ_Profil' => $f->veroeffentlichung ?? 20,
            'FZ_Art' => (int) $f->art,
            'FZ_Ort' => (string) $f->ort,
            'FZ_Land' => (string) Katalogwert::klartext(Freizeit::KATALOG_LAND, $f->land),
            'FZ_Alter_min' => (int) $f->alter_min,
            'FZ_Alter_max' => $f->alter_max === null ? '' : (string) $f->alter_max,
            'FZ_Beginn' => $datum($f->beginn),
            'FZ_Ende' => $datum($f->ende),
            'FZ_Preis' => $betrag($f->preis),
            'FZ_Anzahlung' => $betrag($f->anzahlung),
            'FZ_Mitarbeiterpreis' => $betrag($f->mitarbeiterpreis),
            'FZ_Fruehbucherrabatt' => (bool) $f->fruehbucherrabatt,
            'FZ_Fruehbucherrabatt_Datum' => $datum($f->fruehbucherrabatt_bis),
            'FZ_Fruehbucherrabatt_Preis' => $betrag($f->fruehbucherpreis),
            'FZ_TN_max' => (int) $f->teilnehmer_max,
            'FZ_TN_min' => (int) $f->teilnehmer_min,
            'FZ_TN_max_maennlich' => $f->geschlecht_egal ? 0 : (int) $f->teilnehmer_max_maennlich,
            'FZ_TN_max_weiblich' => $f->geschlecht_egal ? 0 : (int) $f->teilnehmer_max_weiblich,
            'FZ_online_Status_Person' => (bool) $f->online_begleitpersonen,
            'FZ_Titel' => $f->titel,
            'FZ_Titel_Geschlecht' => (string) $f->titel_geschlecht,
            'FZ_Leitung' => (string) $f->leitung,
            'FZ_Beschreibung' => (string) $f->beschreibung,
            'FZ_online_Mail_VER' => (bool) $f->online_mail_verband,
            'FZ_online_Mail_TN' => (bool) $f->online_mail_teilnehmer,
            'FZ_online_Gruppe' => (bool) $f->online_gruppe,
            'FZ_online_Einzelanmeldung' => (bool) $f->online_einzelanmeldung,
            'FZ_online_Gruppenanmeldung' => (bool) $f->online_gruppenanmeldung,
            'FZ_online_Geschwisterrabatt' => (bool) $f->online_geschwisterrabatt,
        ];
        foreach ([1, 2, 3] as $n) {
            $felder['FZ_online_Optionsfeld_'.$n] = filled($f->{'online_optionsfeld_'.$n});
            $felder['FZ_online_Optionsfeld_'.$n.'_Beschr'] = (string) $f->{'online_optionsfeld_'.$n};
        }
        $felder += [
            'FZ_online_Fahrgemeinschaften' => (bool) $f->online_fahrgemeinschaften,
            'FZ_online_MA_ZC' => (string) $f->online_zugangscode,
            'FZ_online_MA_Code' => self::mitarbeitercode($f->online_mitarbeitercode),
        ];
        foreach ([1, 2, 3, 4, 5, 6] as $n) {
            $felder['FZ_online_Zusatztext_'.$n] = (string) $f->{'online_hinweis_'.$n};
        }

        return $felder + [
            'QF_Art' => 0,
            'FZ_online_Pflichtfeldreduzierung' => (bool) $f->online_pflichtfelder_reduziert,
            'FZ_Status' => $f->status ?? 1,
            'FZ_Titel_Zusatz' => (string) $f->titel_zusatz,
            'FZ_Anreise' => (string) $f->anreise,
            'FZ_Leistungen' => (string) $f->leistungen,
            'FZ_Leistungen_extern' => (string) $f->leistungen_extern,
            'FZ_Logo' => (int) $f->logo,
            'FZ_Anmeldeschluss' => $datum($f->anmeldeschluss),
            'FZ_online_URL_extern' => (string) $f->online_adresse_extern,
            'FZ_weitere_Veranstalter' => $f->weitereVeranstalter()->exists(),
            'FZ_Preis_Info' => (string) $f->preis_hinweis,
            'FZ_separates_Konto' => false,
        ];
    }

    private function benutzername(): string
    {
        return auth()->user()?->name() ?? 'Munus';
    }

    /**
     * Führt einen Abgleich aus und protokolliert ihn. Die Aufgabe liefert [Anzahl, Ergebnis].
     *
     * @template T
     *
     * @param  callable(): array{0: int, 1: T}  $aufgabe
     * @return T
     */
    private function protokollieren(string $art, ?Freizeit $freizeit, callable $aufgabe): mixed
    {
        try {
            [$anzahl, $ergebnis] = $aufgabe();
        } catch (Throwable $e) {
            OnlineAbgleich::query()->create(['art' => $art, 'freizeit_id' => $freizeit?->id, 'erfolgreich' => false,
                'anzahl' => 0, 'meldung' => Str::limit($e instanceof OnlineFehler ? $e->getMessage() : 'Interner Fehler: '.$e->getMessage(), 2000),
                'angelegt_von' => auth()->id()]);
            throw $e instanceof OnlineFehler ? $e : new OnlineFehler('Beim Abgleich ist ein Fehler aufgetreten: '.$e->getMessage(), previous: $e);
        }
        OnlineAbgleich::query()->create(['art' => $art, 'freizeit_id' => $freizeit?->id, 'erfolgreich' => true,
            'anzahl' => $anzahl, 'angelegt_von' => auth()->id()]);

        return $ergebnis;
    }
}

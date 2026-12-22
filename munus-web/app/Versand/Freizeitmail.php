<?php

namespace App\Versand;

use App\Listen\Ausgabe;
use App\Listen\Buchhaltung\Finanzuebersicht;
use App\Listen\Freizeitliste;
use App\Listen\Freizeitstatistik;
use App\Listen\MitarbeiterlisteErweitert;
use App\Listen\TeilnehmerlisteEmail;
use App\Listen\TeilnehmerlisteGruppenanmeldung;
use App\Listen\Teilnehmerlistenanforderung;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Mailversand;
use Illuminate\Support\Collection;
use Illuminate\Validation\ValidationException;

/**
 * Listen einer Freizeit per Mail an die Freizeitleitung (Munus 1: Liste 50 „Infopaket für
 * Freizeitleiter“ und der Versand einzelner Freizeitlisten an den Freizeitleiter).
 *
 * Empfänger sind Mitarbeiter der Freizeit; vorausgewählt sind die mit der Aufgabe
 * „Freizeitleiter“. Die Listen gehen als PDF mit; leere Listen und Listen, die der Absender
 * nicht erstellen darf, fehlen. Die Teilnehmerlistenanforderung (Liste 74) fehlt, solange die
 * Freizeit nicht online steht.
 */
class Freizeitmail
{
    /** Listen des Infopakets (Munus 1: 2, 55, 71, 77, 74) */
    public const INFOPAKET = [
        TeilnehmerlisteEmail::class,
        MitarbeiterlisteErweitert::class,
        Finanzuebersicht::class,
        Freizeitstatistik::class,
        Teilnehmerlistenanforderung::class,
    ];

    /** Mitarbeiter der Freizeit (ohne Absage und Stornierung) @return Collection<int, Anmeldung> */
    public static function mitarbeiter(Freizeit $freizeit): Collection
    {
        return $freizeit->anmeldungen()->mitarbeiter()->gueltig()->with('person')->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null)
            ->sortBy(fn (Anmeldung $a): string => mb_strtolower($a->person->nachname.' '.$a->person->vorname))->values();
    }

    /** Auswahl der Empfänger: Anmeldung => „Name (Aufgaben) – E-Mail-Adresse“ @return array<int, string> */
    public static function empfaengerOptionen(Freizeit $freizeit): array
    {
        return self::mitarbeiter($freizeit)->mapWithKeys(function (Anmeldung $a): array {
            $e = Empfaengerauswahl::person($a->person);
            $aufgaben = $a->aufgabentexte();

            return [$a->id => $e->name.($aufgaben ? ' ('.implode(', ', $aufgaben).')' : '').' – '.($e->email ?? 'keine E-Mail-Adresse')];
        })->all();
    }

    /** Vorausgewählt: Mitarbeiter mit der Aufgabe „Freizeitleiter“ @return list<int> */
    public static function freizeitleiter(Freizeit $freizeit): array
    {
        return self::mitarbeiter($freizeit)
            ->filter(fn (Anmeldung $a): bool => in_array(Anmeldung::AUFGABE_FREIZEITLEITER, $a->aufgaben ?? [], true))
            ->pluck('id')->values()->all();
    }

    /** Listen, die der Benutzer anhängen darf (ohne Listen mit Pflichtangabe), nach Gruppen @return array<string, array<string, string>> */
    public static function listenOptionen(?Benutzer $benutzer): array
    {
        $auswahl = [];
        foreach (Freizeitliste::auswahl($benutzer) as $gruppe => $listen) {
            $listen = array_filter($listen, fn (string $schluessel): bool => ! (Freizeitliste::klasse($schluessel)::wertfeld()['pflicht'] ?? false), ARRAY_FILTER_USE_KEY);
            if ($listen !== []) {
                $auswahl[$gruppe] = $listen;
            }
        }

        return $auswahl;
    }

    /** Schlüssel der Listen des Infopakets, die der Benutzer erstellen darf @return list<string> */
    public static function infopaket(?Benutzer $benutzer): array
    {
        return array_values(array_map(fn (string $k): string => $k::schluessel(),
            array_filter(self::INFOPAKET, fn (string $k): bool => $k::erlaubt($benutzer))));
    }

    /** z. B. „Sommerfreizeit in Musterstadt (01.08.–14.08.2027)“ */
    public static function bezeichnung(Freizeit $freizeit): string
    {
        return $freizeit->bezeichnung().($freizeit->ort ? ' in '.$freizeit->ort : '').($freizeit->zeitraum() ? ' ('.$freizeit->zeitraum().')' : '');
    }

    public static function betreff(Freizeit $freizeit): string
    {
        return mb_substr('Aktuelle Listen für '.self::bezeichnung($freizeit), 0, 200);
    }

    /**
     * Vorschlag für den Text wie in Munus 1: Zahl der Teilnehmer und Mitarbeiter, bei Pflicht
     * zum Führungszeugnis auch, wie viele noch keines (gültig) vorgelegt haben.
     */
    public static function text(Freizeit $freizeit): string
    {
        $belegung = $freizeit->belegung();
        $teilnehmer = $belegung['teilnehmer'];
        $mitarbeiter = self::mitarbeiter($freizeit);
        $text = "{Anrede},\n\nim Anhang erhältst Du die aktuellen Listen für die Freizeit „".self::bezeichnung($freizeit)."“.\n\n"
            .'Derzeit '.($teilnehmer === 1 ? 'ist ein Teilnehmer' : "sind {$teilnehmer} Teilnehmer").' angemeldet und '
            .($mitarbeiter->count() === 1 ? 'ist ein Mitarbeiter' : "sind {$mitarbeiter->count()} Mitarbeiter").' eingetragen.';
        if ($freizeit->fuehrungszeugnis_erforderlich) {
            $offen = $mitarbeiter->filter(fn (Anmeldung $a): bool => ! in_array($a->setRelation('freizeit', $freizeit)->fuehrungszeugnisStand(), ['gueltig', 'laeuft_ab', 'befreit', null], true))->count();
            if ($offen > 0) {
                $text .= ' **'.($offen === 1 ? 'Davon hat einer' : "Davon haben {$offen}").' noch kein gültiges Führungszeugnis vorgelegt.** '
                    .'Wer noch fehlt, siehst Du in der Mitarbeiterliste.';
            }
        }

        return $text."\n\nViele Grüße";
    }

    /**
     * Erstellt die Listen als PDF; leere Listen fehlen.
     *
     * @param  list<string>  $schluessel
     * @return array{0: list<array{name: string, mime: string, daten: string}>, 1: list<string>} Dateien und Titel der leeren Listen
     */
    public static function anhaenge(Freizeit $freizeit, array $schluessel, ?Benutzer $benutzer): array
    {
        $dateien = [];
        $leer = [];
        foreach ($schluessel as $s) {
            $klasse = Freizeitliste::klasse($s);
            if ($klasse === null || ! $klasse::erlaubt($benutzer) || ($klasse::wertfeld()['pflicht'] ?? false)) {
                throw ValidationException::withMessages(['listen' => 'Diese Liste darf nicht verschickt werden.']);
            }
            $liste = new $klasse($freizeit);
            if ($liste->datensaetze() === []) {
                // Liste 74 ist leer, solange die Freizeit nicht online steht: kein Hinweis nötig
                if ($klasse !== Teilnehmerlistenanforderung::class) {
                    $leer[] = $klasse::titel();
                }

                continue;
            }
            [$inhalt, $name, $mime] = Ausgabe::erzeugen($liste, 'pdf');
            $dateien[] = ['name' => $name, 'mime' => $mime, 'daten' => $inhalt];
        }

        return [$dateien, $leer];
    }

    /**
     * Legt den Versand an. Gibt den Versand und die Titel der leeren (nicht angehängten) Listen
     * zurück.
     *
     * @param  list<int>  $anmeldungen
     * @param  list<string>  $listen
     * @return array{0: Mailversand, 1: list<string>}
     */
    public static function anlegen(Freizeit $freizeit, array $anmeldungen, array $listen, string $betreff, string $text, Benutzer $benutzer): array
    {
        Serienmail::pruefen($betreff, $text, []);
        if ($listen === []) {
            throw ValidationException::withMessages(['listen' => 'Bitte mindestens eine Liste auswählen.']);
        }
        $empfaenger = self::mitarbeiter($freizeit)->whereIn('id', $anmeldungen)
            ->map(fn (Anmeldung $a): Empfaenger => Empfaengerauswahl::person($a->person, false, $freizeit->bezeichnung()))->values();
        if ($empfaenger->isEmpty()) {
            throw ValidationException::withMessages(['empfaenger' => 'Bitte mindestens einen Empfänger auswählen.']);
        }
        [$dateien, $leer] = self::anhaenge($freizeit, $listen, $benutzer);
        if ($dateien === []) {
            throw ValidationException::withMessages(['listen' => 'Alle ausgewählten Listen sind leer.']);
        }
        Serienmail::pruefen($betreff, $text, $dateien);

        $versand = Serienmail::versandAnlegen($empfaenger, $betreff, $text, $dateien, $benutzer,
            'Freizeitleitung: '.$freizeit->bezeichnung(), Mailversand::FREIZEIT, $freizeit->id);

        return [$versand, $leer];
    }

    /** Vorschlag für den Text an die Gruppenleiter (Munus 1: Bericht 10 per Mail an jeden Gruppenleiter). */
    public static function gruppentext(Freizeit $freizeit): string
    {
        return "{Anrede},\n\nim Anhang erhältst Du die aktuelle Teilnehmerliste Deiner Gruppe für die Freizeit „"
            .self::bezeichnung($freizeit)."“.\n\nViele Grüße";
    }

    /** Gruppen mit Gruppenleiter: Gruppe => Name des Gruppenleiters @return array<int, string> */
    public static function gruppenMitLeiter(Freizeit $freizeit): array
    {
        return $freizeit->gruppenliste()->whereNotNull('person_id')->with('person')->get()
            ->filter(fn ($g): bool => $g->person !== null)
            ->mapWithKeys(fn ($g): array => [$g->id => $g->titel.' – '.$g->person->name()
                .(Empfaengerauswahl::person($g->person)->email === null ? ' (keine E-Mail-Adresse)' : '')])->all();
    }

    /**
     * Jeder Gruppenleiter erhält die Teilnehmerliste seiner Gruppe (bzw. seiner Gruppen) als PDF.
     * Gruppen ohne Mitglieder entfallen.
     *
     * @param  list<int>  $gruppen
     */
    public static function gruppenlisten(Freizeit $freizeit, array $gruppen, string $betreff, string $text, Benutzer $benutzer): Mailversand
    {
        Serienmail::pruefen($betreff, $text, []);
        $empfaenger = collect();
        $dateien = [];
        foreach ($freizeit->gruppenliste()->whereKey($gruppen)->whereNotNull('person_id')->with('person')->get() as $gruppe) {
            $liste = new TeilnehmerlisteGruppenanmeldung($freizeit, (string) $gruppe->id);
            if ($gruppe->person === null || $liste->datensaetze() === []) {
                continue;
            }
            $e = Empfaengerauswahl::person($gruppe->person, false, $freizeit->bezeichnung());
            [$inhalt, $name, $mime] = Ausgabe::erzeugen($liste, 'pdf');
            $dateien[$e->schluessel()][] = ['name' => $name, 'mime' => $mime, 'daten' => $inhalt];
            $empfaenger->put($e->schluessel(), $e);
        }
        if ($empfaenger->isEmpty()) {
            throw ValidationException::withMessages(['gruppen' => 'Keine der Gruppen hat einen Gruppenleiter und Mitglieder.']);
        }

        return Serienmail::versandAnlegen($empfaenger->values(), $betreff, $text, [], $benutzer,
            'Gruppenleiter: '.$freizeit->bezeichnung(), Mailversand::FREIZEIT, $freizeit->id, [], $dateien);
    }

    /** Vorschlag für den Sammelversand an die Freizeitleitungen; {Freizeit} wird je Empfänger ersetzt. */
    public static function sammeltext(): string
    {
        return "{Anrede},\n\nim Anhang erhältst Du die aktuellen Listen für die Freizeit „{Freizeit}“.\n\nViele Grüße";
    }

    /**
     * Munus 1: „Versand TN-Listen an Freizeiten von … bis …“ (Druckmenü). Die Freizeitleiter jeder
     * ausgewählten Freizeit erhalten deren Listen als PDF, alles in einem Versand. Liefert den
     * Versand und die Freizeiten, die übersprungen wurden (ohne Freizeitleiter oder nur leere Listen).
     *
     * @param  iterable<Freizeit>  $freizeiten
     * @param  list<string>  $listen
     * @return array{0: Mailversand, 1: list<string>}
     */
    public static function sammelversand(iterable $freizeiten, array $listen, string $betreff, string $text, Benutzer $benutzer): array
    {
        Serienmail::pruefen($betreff, $text, []);
        if ($listen === []) {
            throw ValidationException::withMessages(['listen' => 'Bitte mindestens eine Liste auswählen.']);
        }
        $empfaenger = collect();
        $dateien = [];
        $zusatz = [];
        $uebersprungen = [];
        foreach ($freizeiten as $freizeit) {
            $leiter = self::mitarbeiter($freizeit)->whereIn('id', self::freizeitleiter($freizeit));
            [$anhaenge] = $leiter->isEmpty() ? [[]] : self::anhaenge($freizeit, $listen, $benutzer);
            if ($leiter->isEmpty() || $anhaenge === []) {
                $uebersprungen[] = $freizeit->bezeichnung();

                continue;
            }
            foreach ($leiter as $anmeldung) {
                $e = Empfaengerauswahl::person($anmeldung->person, false, self::bezeichnung($freizeit));
                $schluessel = $e->schluessel();
                $dateien[$schluessel] = [...($dateien[$schluessel] ?? []), ...$anhaenge];
                $zusatz[$schluessel]['Freizeit'] = isset($zusatz[$schluessel]) ? $zusatz[$schluessel]['Freizeit'].' und '.self::bezeichnung($freizeit) : self::bezeichnung($freizeit);
                $empfaenger->put($schluessel, $e);
            }
        }
        if ($empfaenger->isEmpty()) {
            throw ValidationException::withMessages(['listen' => 'Keine der Freizeiten hat einen Freizeitleiter und eine nicht leere Liste.']);
        }
        $versand = Serienmail::versandAnlegen($empfaenger->values(), $betreff, $text, [], $benutzer,
            'Freizeitleitungen: '.count($empfaenger).' Empfänger', Mailversand::SERIENMAIL, null, $zusatz, $dateien);

        return [$versand, $uebersprungen];
    }
}

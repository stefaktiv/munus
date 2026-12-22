<?php

namespace App\Online;

use App\Listen\Ausgabe;
use App\Listen\Buchhaltung\Finanzuebersicht;
use App\Listen\Buchhaltung\TeilnehmerlisteBezahldaten;
use App\Listen\Freizeitliste;
use App\Listen\Freizeitstatistik;
use App\Listen\Gruppenleiterliste;
use App\Listen\Mitarbeiterliste;
use App\Listen\MitarbeiterlisteAlleAngaben;
use App\Listen\MitarbeiterlisteEmail;
use App\Listen\MitarbeiterlisteJugendring;
use App\Listen\MitarbeiterlisteZusatzoptionen;
use App\Listen\Teilnehmerliste;
use App\Listen\TeilnehmerlisteAlleAngaben;
use App\Listen\TeilnehmerlisteAnmeldedatum;
use App\Listen\TeilnehmerlisteEmail;
use App\Listen\TeilnehmerlisteGruppenanmeldung;
use App\Listen\TeilnehmerlisteJugendring;
use App\Listen\TeilnehmerlisteWohnortkreis;
use App\Listen\TeilnehmerlisteZusatzoptionen;
use App\Listen\Warteliste;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Freizeit;
use App\Models\Listenanforderung;
use App\Models\Mailversand;
use App\Models\MailversandEmpfaenger;
use App\Versand\Empfaengerauswahl;
use App\Versand\Freizeitmail;
use App\Versand\Serienmail;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;
use SimpleXMLElement;
use Throwable;

/**
 * Teilnehmerlistenanforderung (Munus 1: Datenimport_Teilnehmerlistenanforderung und
 * Funktion_neue_TLAs_abarbeiten). Die Freizeitleitung klickt einen Link aus Liste 74; die
 * Onlinekomponente vermerkt die Anforderung. Beim Abholen erstellt Munus die Liste und schickt
 * sie automatisch an die Freizeitleiter der Freizeit, nie an eine Adresse aus dem Netz.
 *
 * Geprüft wird der Zugangscode der Freizeit; Listen gibt es nur für Freizeiten, die online
 * stehen. Die Rechte des abholenden Benutzers spielen keine Rolle: Die Freizeitleitung darf
 * diese Listen ihrer Freizeit wie in Munus 1 bekommen.
 */
class Listenanforderungen
{
    /**
     * Kürzel aus Munus 1 => [Liste, Bereich in Liste 74]. Ohne Gegenstück in Munus 2 ist nur BC
     * (Teilnehmerliste mit Barcodes).
     *
     * @var array<string, array{0: class-string<Freizeitliste>, 1: string}>
     */
    public const LISTEN = [
        'TS' => [Teilnehmerliste::class, 'Teilnehmerlisten'],
        'TE' => [TeilnehmerlisteEmail::class, 'Teilnehmerlisten'],
        'TB' => [TeilnehmerlisteJugendring::class, 'Teilnehmerlisten'],
        'TK' => [TeilnehmerlisteWohnortkreis::class, 'Teilnehmerlisten'],
        'TA' => [TeilnehmerlisteAnmeldedatum::class, 'Teilnehmerlisten'],
        'AA' => [TeilnehmerlisteAlleAngaben::class, 'Teilnehmerlisten'],
        'FZO' => [TeilnehmerlisteZusatzoptionen::class, 'Teilnehmerlisten'],
        'BZ' => [TeilnehmerlisteBezahldaten::class, 'Teilnehmerlisten'],
        'WL' => [Warteliste::class, 'Teilnehmerlisten'],
        'GL' => [Gruppenleiterliste::class, 'Gruppenanmeldung'],
        'TG' => [TeilnehmerlisteGruppenanmeldung::class, 'Gruppenanmeldung'],
        'MS' => [Mitarbeiterliste::class, 'Mitarbeiter- und sonstige Listen'],
        'ME' => [MitarbeiterlisteEmail::class, 'Mitarbeiter- und sonstige Listen'],
        'MB' => [MitarbeiterlisteJugendring::class, 'Mitarbeiter- und sonstige Listen'],
        'MAA' => [MitarbeiterlisteAlleAngaben::class, 'Mitarbeiter- und sonstige Listen'],
        'MFZ' => [MitarbeiterlisteZusatzoptionen::class, 'Mitarbeiter- und sonstige Listen'],
        'FU' => [Finanzuebersicht::class, 'Mitarbeiter- und sonstige Listen'],
        'STA' => [Freizeitstatistik::class, 'Mitarbeiter- und sonstige Listen'],
    ];

    public function __construct(private Verbindung $verbindung = new Verbindung) {}

    /** Kann für die Freizeit eine Liste angefordert werden? */
    public static function moeglich(Freizeit $freizeit): bool
    {
        return Verbindung::eingerichtet() && $freizeit->online && filled($freizeit->online_zugangscode);
    }

    public static function link(Freizeit $freizeit, string $kuerzel): string
    {
        return Verbindung::adresse().'/tnlistenanforderung.php?'.http_build_query(
            ['FID' => $freizeit->id, 'LA' => $kuerzel, 'ZC' => (string) $freizeit->online_zugangscode], '', '&', PHP_QUERY_RFC3986);
    }

    /**
     * Neue Anforderungen abholen, online als importiert markieren und bearbeiten.
     *
     * @return array{anzahl: int, versendet: int, probleme: list<string>}
     */
    public function abholen(Benutzer $benutzer): array
    {
        $antwort = $this->verbindung->pruefen($this->verbindung->holen('teilnehmerlistenanforderung_select.php'), 'Listenanforderungen abholen');
        $xml = self::xml($antwort->roh);
        $ergebnis = ['anzahl' => 0, 'versendet' => 0, 'probleme' => []];
        foreach ($xml->Anforderung as $knoten) {
            $onlineId = (int) $knoten->TLA_ID;
            if ($onlineId <= 0) {
                continue;
            }
            $anforderung = Listenanforderung::query()->where('online_id', $onlineId)->first();
            if ($anforderung === null) {
                $anforderung = $this->bearbeiten($knoten, $benutzer);
                $ergebnis['anzahl']++;
                if (in_array($anforderung->stand, [Listenanforderung::VERSENDET, Listenanforderung::LEER], true)) {
                    $ergebnis['versendet']++;
                } else {
                    $ergebnis['probleme'][] = ($anforderung->freizeit?->bezeichnung() ?? 'Freizeit '.$anforderung->freizeit_id)
                        .', '.$anforderung->listenart.': '.$anforderung->meldung;
                }
            }
            $this->verbindung->sendenOderFehler('teilnehmerlistenanforderung_update.php', ['TLA_ID' => $onlineId],
                'Listenanforderung '.$onlineId.' als importiert markieren');
        }

        return $ergebnis;
    }

    private function bearbeiten(SimpleXMLElement $knoten, Benutzer $benutzer): Listenanforderung
    {
        $kuerzel = strtoupper(trim((string) $knoten->TLA_Listenart));
        $freizeit = Freizeit::query()->find((int) $knoten->FZ_ID);
        $anforderung = new Listenanforderung([
            'online_id' => (int) $knoten->TLA_ID,
            'freizeit_id' => $freizeit?->id,
            'listenart' => mb_substr($kuerzel, 0, 10),
            'angefordert_am' => self::zeitpunkt((string) $knoten->TLA_Datum, (string) $knoten->TLA_Zeit),
        ]);
        $code = trim((string) $knoten->FZ_online_MA_ZC);
        $stand = fn (string $stand, string $meldung): Listenanforderung => tap($anforderung->fill(['stand' => $stand, 'meldung' => $meldung]))->save();

        if ($freizeit === null || blank($freizeit->online_zugangscode) || ! hash_equals((string) $freizeit->online_zugangscode, $code)) {
            return $stand(Listenanforderung::ABGELEHNT, 'Freizeit unbekannt oder Zugangscode passt nicht.');
        }
        if (! isset(self::LISTEN[$kuerzel])) {
            return $stand(Listenanforderung::UNBEKANNT, 'Diese Liste gibt es in Munus 2 nicht.');
        }
        $empfaenger = Freizeitmail::mitarbeiter($freizeit)->whereIn('id', Freizeitmail::freizeitleiter($freizeit))
            ->map(fn (Anmeldung $a) => Empfaengerauswahl::person($a->person, false, $freizeit->bezeichnung()))->values();
        if (Serienmail::mitMailadresse($empfaenger)->isEmpty()) {
            return $stand(Listenanforderung::FEHLER, 'Die Freizeit hat keinen Freizeitleiter mit E-Mail-Adresse.');
        }

        try {
            $klasse = self::LISTEN[$kuerzel][0];
            $liste = new $klasse($freizeit);
            $leer = $liste->datensaetze() === [];
            $dateien = [];
            if (! $leer) {
                [$inhalt, $name, $mime] = Ausgabe::erzeugen($liste, 'pdf');
                $dateien[] = ['name' => $name, 'mime' => $mime, 'daten' => $inhalt];
            }
            $versand = Serienmail::versandAnlegen($empfaenger, mb_substr($klasse::titel().' für '.Freizeitmail::bezeichnung($freizeit), 0, 200),
                self::text($freizeit, $klasse::titel(), $anforderung->angefordert_am?->format('d.m.Y'), $leer), $dateien, $benutzer,
                'Listenanforderung: '.$freizeit->bezeichnung(), Mailversand::FREIZEIT, $freizeit->id);
            while (Serienmail::paket($versand) > 0) {
                // alle Empfänger senden (wenige Freizeitleiter)
            }
            $anforderung->mailversand_id = $versand->id;
            $fehler = $versand->empfaenger()->where('stand', MailversandEmpfaenger::FEHLER)->count();

            return $fehler > 0
                ? $stand(Listenanforderung::FEHLER, 'Die Mail konnte nicht an alle Freizeitleiter gesendet werden (siehe Versandprotokoll).')
                : $stand($leer ? Listenanforderung::LEER : Listenanforderung::VERSENDET, 'An '.$versand->empfaenger()->count().' Freizeitleiter gesendet.');
        } catch (ValidationException $v) {
            return $stand(Listenanforderung::FEHLER, mb_substr(implode(' ', $v->validator->errors()->all()), 0, 500));
        } catch (Throwable $t) {
            report($t);

            return $stand(Listenanforderung::FEHLER, mb_substr('Interner Fehler: '.$t->getMessage(), 0, 500));
        }
    }

    public static function text(Freizeit $freizeit, string $titel, ?string $datum, bool $leer): string
    {
        return "{Anrede},\n\n".($datum ? "am {$datum} wurde" : 'es wurde').' über die Onlinekomponente die Liste „'.$titel
            .'“ für die Freizeit „'.Freizeitmail::bezeichnung($freizeit).'“ angefordert. '
            .($leer ? 'Die Liste ist derzeit leer, deshalb ist nichts angehängt.' : 'Du findest sie im Anhang.')
            ."\n\nBitte gib die Liste nicht weiter und lösche sie, wenn Du sie nicht mehr brauchst.\n\nViele Grüße";
    }

    private static function xml(string $roh): SimpleXMLElement
    {
        $vorher = libxml_use_internal_errors(true);
        $xml = simplexml_load_string(trim($roh), options: LIBXML_NONET | LIBXML_NOCDATA);
        libxml_clear_errors();
        libxml_use_internal_errors($vorher);
        if ($xml === false) {
            throw new OnlineFehler('Listenanforderungen abholen: Die Antwort der Onlinekomponente ist kein gültiges XML.');
        }

        return $xml;
    }

    private static function zeitpunkt(string $datum, string $zeit): ?Carbon
    {
        if (! preg_match('/^(\d{4})-(\d{2})-(\d{2})/', trim($datum), $d)) {
            return null;
        }
        $zeitpunkt = Carbon::create((int) $d[1], (int) $d[2], (int) $d[3]);
        if (preg_match('/^(\d{1,2}):(\d{2})(?::(\d{2}))?$/', trim($zeit), $t)) {
            $zeitpunkt?->setTime((int) $t[1], (int) $t[2], (int) ($t[3] ?? 0));
        }

        return $zeitpunkt;
    }
}

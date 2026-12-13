<?php

namespace App\Buchhaltung;

use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Konto;
use App\Models\Person;
use App\Qr\GiroCode;
use App\Qr\QrCode;
use App\Rules\Iban;
use Carbon\CarbonInterface;
use DOMDocument;
use DOMElement;
use Dompdf\Dompdf;
use Dompdf\Options;
use Illuminate\Support\Collection;
use Illuminate\Support\Str;
use InvalidArgumentException;

/**
 * Ausgabe von Überweisungen: als SEPA-Datei (pain.001.001.09), die sich in jedes Onlinebanking
 * hochladen lässt, oder als PDF mit einem GiroCode je Überweisung, den die Banking-App scannt.
 * Munus 1 schrieb die Aufträge in die Datenbank von Hibiscus; das entfällt.
 */
class Ueberweisungen
{
    public const AUSGABEN = [
        'sepa' => 'SEPA-Datei für das Onlinebanking (XML)',
        'girocode' => 'GiroCodes zum Scannen mit der Banking-App (PDF)',
    ];

    public const NAMENSRAUM = 'urn:iso:std:iso:20022:tech:xsd:pain.001.001.09';

    public const VERWENDUNGSZWECK_RUECKZAHLUNG = 'Rückzahlung {Freizeit}, {Teilnehmer}';

    /**
     * SEPA-Überweisungsdatei; alle Überweisungen in einem Auftrag vom Konto $absender.
     *
     * @param  list<Ueberweisung>  $ueberweisungen
     *
     * @throws InvalidArgumentException ohne Überweisungen oder ohne gültige IBAN des Absenders
     */
    public static function sepa(Konto $absender, array $ueberweisungen, CarbonInterface $ausfuehrung, ?string $auftraggeber = null): string
    {
        if ($ueberweisungen === []) {
            throw new InvalidArgumentException('Es gibt keine Überweisung für die Datei.');
        }
        if (! Iban::gueltig($absender->iban)) {
            throw new InvalidArgumentException('Das Absenderkonto hat keine gültige IBAN.');
        }
        $auftraggeber = self::text((string) ($auftraggeber ?? $absender->empfaenger()), 70);
        $absenderUeberweisung = new Ueberweisung($auftraggeber !== '' ? $auftraggeber : 'Auftraggeber', (string) $absender->iban, $absender->bic, 1, '');
        $kennung = 'MUNUS-'.now()->format('YmdHis').'-'.Str::upper(Str::random(6));
        $summe = number_format(array_sum(array_map(fn (Ueberweisung $u): float => round($u->betrag, 2), $ueberweisungen)), 2, '.', '');

        $dom = new DOMDocument('1.0', 'UTF-8');
        $dom->formatOutput = true;
        $dokument = $dom->appendChild($dom->createElementNS(self::NAMENSRAUM, 'Document'));
        $auftrag = self::kind($dom, $dokument, 'CstmrCdtTrfInitn');

        $kopf = self::kind($dom, $auftrag, 'GrpHdr');
        self::kind($dom, $kopf, 'MsgId', $kennung);
        self::kind($dom, $kopf, 'CreDtTm', now()->format('Y-m-d\TH:i:s'));
        self::kind($dom, $kopf, 'NbOfTxs', (string) count($ueberweisungen));
        self::kind($dom, $kopf, 'CtrlSum', $summe);
        self::kind($dom, self::kind($dom, $kopf, 'InitgPty'), 'Nm', $absenderUeberweisung->empfaenger);

        $zahlung = self::kind($dom, $auftrag, 'PmtInf');
        self::kind($dom, $zahlung, 'PmtInfId', $kennung.'-1');
        self::kind($dom, $zahlung, 'PmtMtd', 'TRF');
        self::kind($dom, $zahlung, 'BtchBookg', 'true');
        self::kind($dom, $zahlung, 'NbOfTxs', (string) count($ueberweisungen));
        self::kind($dom, $zahlung, 'CtrlSum', $summe);
        self::kind($dom, self::kind($dom, self::kind($dom, $zahlung, 'PmtTpInf'), 'SvcLvl'), 'Cd', 'SEPA');
        self::kind($dom, self::kind($dom, $zahlung, 'ReqdExctnDt'), 'Dt', $ausfuehrung->format('Y-m-d'));
        self::kind($dom, self::kind($dom, $zahlung, 'Dbtr'), 'Nm', $absenderUeberweisung->empfaenger);
        self::kind($dom, self::kind($dom, self::kind($dom, $zahlung, 'DbtrAcct'), 'Id'), 'IBAN', $absenderUeberweisung->iban);
        self::institut($dom, self::kind($dom, $zahlung, 'DbtrAgt'), $absenderUeberweisung->bic, true);
        self::kind($dom, $zahlung, 'ChrgBr', 'SLEV');

        foreach (array_values($ueberweisungen) as $nr => $u) {
            $posten = self::kind($dom, $zahlung, 'CdtTrfTxInf');
            self::kind($dom, self::kind($dom, $posten, 'PmtId'), 'EndToEndId', 'NOTPROVIDED');
            self::kind($dom, self::kind($dom, $posten, 'Amt'), 'InstdAmt', number_format(round($u->betrag, 2), 2, '.', ''))
                ->setAttribute('Ccy', 'EUR');
            if ($u->bic !== null) {
                self::institut($dom, self::kind($dom, $posten, 'CdtrAgt'), $u->bic, false);
            }
            self::kind($dom, self::kind($dom, $posten, 'Cdtr'), 'Nm', self::text($u->empfaenger, 70));
            self::kind($dom, self::kind($dom, self::kind($dom, $posten, 'CdtrAcct'), 'Id'), 'IBAN', $u->iban);
            if (($zweck = self::text($u->verwendungszweck, 140)) !== '') {
                self::kind($dom, self::kind($dom, $posten, 'RmtInf'), 'Ustrd', $zweck);
            }
        }

        return (string) $dom->saveXML();
    }

    /**
     * PDF mit einem GiroCode je Überweisung; der Absender ist das Konto, mit dessen
     * Banking-App gescannt wird.
     *
     * @param  list<Ueberweisung>  $ueberweisungen
     */
    public static function pdf(array $ueberweisungen, ?string $titel = null): string
    {
        $optionen = new Options;
        $optionen->setDefaultFont('DejaVu Sans');
        $optionen->setIsRemoteEnabled(false);
        $optionen->setTempDir(sys_get_temp_dir());
        $pdf = new Dompdf($optionen);
        $pdf->loadHtml(view('versand.ueberweisungen', [
            'titel' => $titel ?? 'Überweisungen',
            'posten' => array_map(fn (Ueberweisung $u): array => [
                'u' => $u,
                'iban' => Konto::ibanFormatiert($u->iban),
                'betrag' => Buchung::euro($u->betrag),
                'qr' => QrCode::datenUrl(GiroCode::text($u->empfaenger, $u->iban, $u->bic, round($u->betrag, 2), $u->verwendungszweck)),
            ], $ueberweisungen),
            'summe' => Buchung::euro(array_sum(array_map(fn (Ueberweisung $u): float => round($u->betrag, 2), $ueberweisungen))),
            'erstellt' => now()->format('d.m.Y H:i'),
        ])->render());
        $pdf->setPaper('A4');
        $pdf->render();

        return (string) $pdf->output();
    }

    /**
     * Rückzahlungen für Anmeldungen mit Guthaben. Überwiesen wird auf das aktuelle Konto des
     * Teilnehmers; Anmeldungen ohne Guthaben oder ohne gültiges Konto werden übersprungen.
     *
     * @param  Collection<int, Anmeldung>  $anmeldungen
     * @return array{0: list<Ueberweisung>, 1: list<string>} Überweisungen und Hinweise zu übersprungenen Anmeldungen
     */
    public static function rueckzahlungen(Collection $anmeldungen, string $vorlage = self::VERWENDUNGSZWECK_RUECKZAHLUNG): array
    {
        $ueberweisungen = [];
        $hinweise = [];
        foreach ($anmeldungen as $anmeldung) {
            $person = $anmeldung->person;
            $name = $person?->name() ?? 'Anmeldung '.$anmeldung->id;
            $guthaben = -Teilnehmerkonto::offen($anmeldung);
            if ($guthaben < 0.01) {
                $hinweise[] = $name.': kein Guthaben';

                continue;
            }
            $konto = $person ? self::kontoVon($person) : null;
            if ($konto === null) {
                $hinweise[] = $name.': kein aktuelles Konto mit gültiger IBAN';

                continue;
            }
            $zweck = strtr($vorlage, [
                '{Freizeit}' => $anmeldung->freizeit?->bezeichnung() ?? '',
                '{Teilnehmer}' => trim($person->vorname.' '.$person->nachname),
            ]);
            $ueberweisungen[] = new Ueberweisung(self::kontoinhaber($konto, $person), (string) $konto->iban, self::bic($konto), round($guthaben, 2), $zweck);
        }

        return [$ueberweisungen, $hinweise];
    }

    /** Aktuelles Konto einer Person mit gültiger IBAN (das zuletzt zugeordnete zuerst) */
    public static function kontoVon(Person $person): ?Konto
    {
        return $person->konten()->wherePivot('inaktuell', false)->where('konten.aktuell', true)->where('konten.barkonto', false)
            ->whereNotNull('konten.iban')->orderByPivot('id', 'desc')->get()
            ->first(fn (Konto $k): bool => Iban::gueltig($k->iban));
    }

    /** Name für die Überweisung: Kontoinhaber, sonst Vor- und Nachname (wie Munus 1) */
    public static function kontoinhaber(Konto $konto, ?Person $person): string
    {
        return filled($konto->inhaber) ? (string) $konto->inhaber : trim(($person?->vorname ?? '').' '.($person?->nachname ?? ''));
    }

    /** BIC des Kontos, wenn sie gültig aussieht; im SEPA-Raum ist sie sonst entbehrlich. */
    public static function bic(Konto $konto): ?string
    {
        $bic = strtoupper(trim((string) $konto->bic));

        return preg_match('/^[A-Z]{6}[A-Z0-9]{2}([A-Z0-9]{3})?$/', $bic) ? $bic : null;
    }

    public static function dateiname(string $ausgabe, string $anlass = 'Überweisungen'): string
    {
        return Str::slug($anlass.' '.now()->format('Y-m-d'), '-', 'de').($ausgabe === 'sepa' ? '.xml' : '.pdf');
    }

    /**
     * Text im SEPA-Zeichensatz: Umlaute werden umschrieben, andere Zeichen durch Leerzeichen
     * ersetzt (erlaubt sind Buchstaben, Ziffern und / - ? : ( ) . , ' + und das Leerzeichen).
     */
    public static function text(string $text, int $laenge): string
    {
        $text = strtr($text, ['Ä' => 'Ae', 'Ö' => 'Oe', 'Ü' => 'Ue', 'ä' => 'ae', 'ö' => 'oe', 'ü' => 'ue', 'ß' => 'ss', '&' => '+', '„' => '', '“' => '', '"' => '']);
        $text = (string) preg_replace("/[^A-Za-z0-9\/\-?:().,'+ ]/", ' ', Str::ascii($text));

        return mb_substr(trim((string) preg_replace('/\s+/', ' ', $text)), 0, $laenge);
    }

    private static function kind(DOMDocument $dom, \DOMNode $eltern, string $name, ?string $wert = null): DOMElement
    {
        $element = $dom->createElementNS(self::NAMENSRAUM, $name);
        if ($wert !== null) {
            $element->appendChild($dom->createTextNode($wert));
        }
        $eltern->appendChild($element);

        return $element;
    }

    private static function institut(DOMDocument $dom, DOMElement $agent, ?string $bic, bool $pflicht): void
    {
        $institut = self::kind($dom, $agent, 'FinInstnId');
        if ($bic !== null) {
            self::kind($dom, $institut, 'BICFI', $bic);
        } elseif ($pflicht) {
            self::kind($dom, self::kind($dom, $institut, 'Othr'), 'Id', 'NOTPROVIDED');
        }
    }
}

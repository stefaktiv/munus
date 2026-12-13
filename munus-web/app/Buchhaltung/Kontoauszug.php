<?php

namespace App\Buchhaltung;

use App\Models\Konto;
use App\Models\Umsatz;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use RuntimeException;
use SimpleXMLElement;
use ZipArchive;

/**
 * Liest Kontoauszüge im Format CAMT.053 (ISO 20022, jede Version) ein, als XML-Datei oder als
 * ZIP mit mehreren XML-Dateien, wie die Banken sie im Onlinebanking anbieten.
 *
 * Das Konto wird über die IBAN des Auszugs gefunden; es muss in Munus als Bankverbindung mit
 * „Onlinebanking“ angelegt sein. Doppelte Umsätze (z. B. aus überlappenden Auszügen) erkennt
 * eine Prüfsumme aus Konto, Buchungstag, Betrag, Referenz der Bank, Gegenkonto und
 * Verwendungszweck; gleiche Umsätze innerhalb eines Auszugs werden mitgezählt.
 */
class Kontoauszug
{
    public int $eingelesen = 0;

    public int $doppelt = 0;

    /** Abgewiesene Umsätze, z. B. in einem abgeschlossenen Jahr */
    public int $uebergangen = 0;

    /** @var list<string> */
    public array $hinweise = [];

    /** Liest eine Datei (XML oder ZIP) ein. */
    public function datei(string $pfad, string $name = ''): self
    {
        if (str_ends_with(strtolower($name ?: $pfad), '.zip')) {
            $zip = new ZipArchive;
            if ($zip->open($pfad) !== true) {
                throw new RuntimeException('Die ZIP-Datei lässt sich nicht öffnen.');
            }
            for ($i = 0; $i < $zip->numFiles; $i++) {
                $eintrag = (string) $zip->getNameIndex($i);
                if (str_ends_with(strtolower($eintrag), '.xml')) {
                    $this->xml((string) $zip->getFromIndex($i), $eintrag);
                }
            }
            $zip->close();

            return $this;
        }

        return $this->xml((string) file_get_contents($pfad), $name);
    }

    /** Liest den Inhalt einer CAMT.053-Datei ein. */
    public function xml(string $inhalt, string $name = ''): self
    {
        $vorher = libxml_use_internal_errors(true);
        $xml = simplexml_load_string($inhalt, SimpleXMLElement::class, LIBXML_NONET);
        libxml_use_internal_errors($vorher);
        if ($xml === false) {
            throw new RuntimeException(trim("{$name} ist keine lesbare XML-Datei."));
        }
        $auszuege = $xml->xpath('//*[local-name()="BkToCstmrStmt"]/*[local-name()="Stmt"]') ?: [];
        if ($auszuege === []) {
            throw new RuntimeException(trim("{$name} ist kein Kontoauszug im Format CAMT.053."));
        }

        DB::transaction(function () use ($auszuege): void {
            foreach ($auszuege as $auszug) {
                $this->auszug($auszug);
            }
        });

        return $this;
    }

    private function auszug(SimpleXMLElement $auszug): void
    {
        $iban = strtoupper((string) preg_replace('/\s+/', '', $this->text($auszug, 'Acct/Id/IBAN') ?? ''));
        $konto = Konto::query()->where('onlinebanking', true)->get()
            ->first(fn (Konto $k): bool => strtoupper((string) preg_replace('/\s+/', '', (string) $k->iban)) === $iban);
        if ($konto === null) {
            $this->hinweise[] = 'Kein Finanzkonto mit der IBAN '.(Konto::ibanFormatiert($iban) ?? '?')
                .' gefunden. Bitte die Bankverbindung mit „Onlinebanking“ anlegen.';

            return;
        }

        $this->anfangsbestand($auszug, $konto);

        $gezaehlt = [];
        foreach ($this->kinder($auszug, 'Ntry') as $eintrag) {
            if (($this->text($eintrag, 'Sts/Cd') ?? $this->text($eintrag, 'Sts') ?? 'BOOK') !== 'BOOK') {
                continue;
            }
            foreach ($this->umsaetze($eintrag) as $daten) {
                $schluessel = implode('|', [$konto->id, $daten['buchungstag'], number_format($daten['betrag'], 2, '.', ''),
                    $daten['referenz'], $daten['gegenkonto_iban'], $daten['verwendungszweck']]);
                $gezaehlt[$schluessel] = ($gezaehlt[$schluessel] ?? 0) + 1;
                $pruefsumme = hash('sha256', $schluessel.'|'.$gezaehlt[$schluessel]);

                if (Umsatz::withTrashed()->where('konto_id', $konto->id)->where('pruefsumme', $pruefsumme)->exists()) {
                    $this->doppelt++;

                    continue;
                }
                $umsatz = new Umsatz(['konto_id' => $konto->id, ...$daten]);
                try {
                    $umsatz->alsImportiert($pruefsumme)->save();
                } catch (ValidationException $fehler) {
                    // z. B. abgeschlossenes Jahr: übergehen und melden, der Rest wird eingelesen
                    $this->uebergangen++;
                    $this->hinweise = array_values(array_unique([...$this->hinweise, ...$fehler->validator->errors()->all()]));

                    continue;
                }
                $this->eingelesen++;
            }
        }
    }

    /**
     * Hat das Konto noch keine Umsätze, wird der Anfangssaldo des Auszugs (OPBD, sonst PRCD)
     * als Anfangsbestand übernommen. So stimmt der Stand auch beim Start mit Munus.
     */
    private function anfangsbestand(SimpleXMLElement $auszug, Konto $konto): void
    {
        if (Umsatz::query()->where('konto_id', $konto->id)->exists()) {
            return;
        }
        $salden = [];
        foreach ($this->kinder($auszug, 'Bal') as $saldo) {
            $salden[$this->text($saldo, 'Tp/CdOrPrtry/Cd') ?? ''] = $saldo;
        }
        $saldo = $salden['OPBD'] ?? $salden['PRCD'] ?? null;
        $betrag = $saldo !== null ? $this->text($saldo, 'Amt') : null;
        $datum = $saldo !== null ? $this->datum($saldo, 'Dt') : null;
        if ($betrag === null || $datum === null) {
            return;
        }
        $betrag = round((float) $betrag * ($this->text($saldo, 'CdtDbtInd') === 'DBIT' ? -1 : 1), 2);
        try {
            Umsatz::anfangsbestandErfassen($konto->id, $datum, $betrag, hash('sha256', 'anfangsbestand|'.$konto->id.'|'.$datum));
        } catch (ValidationException $fehler) {
            $this->hinweise = array_values(array_unique([...$this->hinweise, ...$fehler->validator->errors()->all()]));

            return;
        }
        $this->hinweise[] = 'Anfangsbestand '.Umsatz::kontobezeichnung($konto).' am '.Carbon::parse($datum)->format('d.m.Y')
            .': '.number_format($betrag, 2, ',', '.').' € (aus dem Anfangssaldo des Auszugs).';
    }

    /**
     * Ein Eintrag kann mehrere Einzelumsätze enthalten (Sammelbuchung mit eigenen Beträgen).
     *
     * @return list<array<string, mixed>>
     */
    private function umsaetze(SimpleXMLElement $eintrag): array
    {
        $vorzeichen = $this->text($eintrag, 'CdtDbtInd') === 'DBIT' ? -1 : 1;
        $buchungstag = $this->datum($eintrag, 'BookgDt');
        $valuta = $this->datum($eintrag, 'ValDt');
        $referenz = $this->text($eintrag, 'AcctSvcrRef');
        $zusatz = $this->text($eintrag, 'AddtlNtryInf');

        $details = $this->kinder($eintrag, 'NtryDtls/TxDtls');
        $mitBetrag = count($details) > 1 && collect($details)->every(fn (SimpleXMLElement $d): bool => $this->text($d, 'Amt') !== null
            || $this->text($d, 'AmtDtls/TxAmt/Amt') !== null);
        $teile = $mitBetrag ? $details : [$details[0] ?? null];

        $umsaetze = [];
        foreach ($teile as $i => $teil) {
            $betrag = $mitBetrag ? (float) ($this->text($teil, 'Amt') ?? $this->text($teil, 'AmtDtls/TxAmt/Amt')) : (float) $this->text($eintrag, 'Amt');
            $einzelVorzeichen = $mitBetrag && ($cd = $this->text($teil, 'CdtDbtInd')) !== null ? ($cd === 'DBIT' ? -1 : 1) : $vorzeichen;
            // Gegenseite: bei Eingängen der Zahler, bei Ausgängen der Empfänger
            $seite = $einzelVorzeichen > 0 ? 'Dbtr' : 'Cdtr';
            $zweck = $teil ? implode(' ', array_map('trim', array_map('strval', $teil->xpath('./*[local-name()="RmtInf"]/*[local-name()="Ustrd"]') ?: []))) : '';

            $umsaetze[] = [
                'buchungstag' => $buchungstag ?? $valuta ?? today()->toDateString(),
                'valuta' => $valuta,
                'betrag' => round($einzelVorzeichen * $betrag, 2),
                'waehrung' => substr((string) ($this->attribut($eintrag, 'Amt', 'Ccy') ?? 'EUR'), 0, 3),
                'gegenkonto_name' => $this->kuerzen($teil ? ($this->text($teil, "RltdPties/{$seite}/Nm") ?? $this->text($teil, "RltdPties/{$seite}/Pty/Nm")) : null, 140),
                'gegenkonto_iban' => $teil ? ($this->text($teil, "RltdPties/{$seite}Acct/Id/IBAN") ?? null) : null,
                'gegenkonto_bic' => $teil ? ($this->text($teil, "RltdAgts/{$seite}Agt/FinInstnId/BICFI") ?? $this->text($teil, "RltdAgts/{$seite}Agt/FinInstnId/BIC")) : null,
                'verwendungszweck' => $this->kuerzen(trim($zweck) !== '' ? trim(preg_replace('/\s+/', ' ', $zweck)) : $zusatz, 500),
                'referenz' => $this->kuerzen($mitBetrag ? ($this->text($teil, 'Refs/AcctSvcrRef') ?? ($referenz ? $referenz.'/'.($i + 1) : null)) : $referenz, 100),
            ];
        }

        return $umsaetze;
    }

    /** @return list<SimpleXMLElement> */
    private function kinder(SimpleXMLElement $knoten, string $pfad): array
    {
        $ausdruck = './'.implode('/', array_map(fn (string $teil): string => '*[local-name()="'.$teil.'"]', explode('/', $pfad)));

        return $knoten->xpath($ausdruck) ?: [];
    }

    private function text(SimpleXMLElement $knoten, string $pfad): ?string
    {
        $treffer = $this->kinder($knoten, $pfad);
        $wert = $treffer === [] ? null : trim((string) $treffer[0]);

        return $wert === '' ? null : $wert;
    }

    private function attribut(SimpleXMLElement $knoten, string $pfad, string $name): ?string
    {
        $treffer = $this->kinder($knoten, $pfad);

        return $treffer === [] ? null : ((string) ($treffer[0]->attributes()[$name] ?? '') ?: null);
    }

    private function datum(SimpleXMLElement $knoten, string $pfad): ?string
    {
        $wert = $this->text($knoten, $pfad.'/Dt') ?? $this->text($knoten, $pfad.'/DtTm');

        return $wert === null ? null : Carbon::parse($wert)->toDateString();
    }

    private function kuerzen(?string $text, int $laenge): ?string
    {
        return $text === null || $text === '' ? null : mb_substr($text, 0, $laenge);
    }
}

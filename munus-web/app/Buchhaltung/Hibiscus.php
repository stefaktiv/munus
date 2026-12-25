<?php

namespace App\Buchhaltung;

use App\Models\Konto;
use App\Models\Umsatz;
use Illuminate\Database\ConnectionInterface;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use RuntimeException;
use Throwable;

/**
 * Holt Bankumsätze direkt aus der Datenbank von Hibiscus (Munus 1: Onlinebanking_Umsätze_abrufen).
 *
 * - Verbindung „hibiscus“ aus der .env (HIBISCUS_DB_*); Munus liest nur die Tabellen konto und umsatz.
 * - Das Konto wird über die IBAN gefunden; es muss in Munus als Bankverbindung mit
 *   „Onlinebanking“ angelegt sein.
 * - Je Konto werden die Umsätze mit einer Kennung über der höchsten schon übernommenen geholt
 *   (umsaetze.externe_id, Munus 1: Ums_ID_extern); Vormerkbuchungen (flags mit Bit 2) nicht.
 * - Hat ein Konto noch keine Umsätze, wird der Anfangsbestand aus dem ersten Umsatz errechnet
 *   (Saldo minus Betrag).
 * - Hat ein Konto schon Umsätze aus Kontoauszügen (CAMT), kommen aus Hibiscus nur Umsätze nach
 *   dem letzten Buchungstag dieser Auszüge, damit nichts doppelt erscheint.
 */
class Hibiscus
{
    public const VERBINDUNG = 'hibiscus';

    /** Hibiscus: Umsatz ist noch nicht gebucht (Vormerkbuchung) */
    private const FLAG_VORGEMERKT = 2;

    public int $eingelesen = 0;

    public int $doppelt = 0;

    public int $uebergangen = 0;

    /** @var list<string> */
    public array $hinweise = [];

    public static function eingerichtet(): bool
    {
        return filled(config('database.connections.'.self::VERBINDUNG.'.database'));
    }

    /** Prüft die Verbindung; liefert eine Meldung über die gefundenen Konten. */
    public static function pruefen(): string
    {
        if (! self::eingerichtet()) {
            throw new RuntimeException('Hibiscus ist nicht angebunden (HIBISCUS_DB_DATABASE in der .env ist leer).');
        }
        try {
            $konten = self::db()->table('konto')->get(['id', 'iban']);
            $umsaetze = self::db()->table('umsatz')->count();
        } catch (Throwable $fehler) {
            throw new RuntimeException('Keine Verbindung zu Hibiscus: '.$fehler->getMessage(), 0, $fehler);
        }
        $munus = self::kontenNachIban();
        $passend = $konten->filter(fn (object $k): bool => isset($munus[self::iban($k->iban)]))->count();

        return "Verbindung steht: {$konten->count()} Konten mit {$umsaetze} Umsätzen in Hibiscus, davon {$passend} Konten mit Onlinebanking in Munus.";
    }

    /** Holt alle neuen Umsätze. */
    public function abholen(): self
    {
        if (! self::eingerichtet()) {
            throw new RuntimeException('Hibiscus ist nicht angebunden (HIBISCUS_DB_DATABASE in der .env ist leer).');
        }
        try {
            $konten = self::db()->table('konto')->orderBy('id')->get(['id', 'iban']);
        } catch (Throwable $fehler) {
            throw new RuntimeException('Keine Verbindung zu Hibiscus: '.$fehler->getMessage(), 0, $fehler);
        }
        $munus = self::kontenNachIban();
        foreach ($konten as $hkonto) {
            $konto = $munus[self::iban($hkonto->iban)] ?? null;
            if ($konto === null) {
                if (self::db()->table('umsatz')->where('konto_id', $hkonto->id)->exists() && filled($hkonto->iban)) {
                    $this->hinweise[] = 'Kein Finanzkonto mit der IBAN '.(Konto::ibanFormatiert(self::iban($hkonto->iban)) ?? '?')
                        .' gefunden. Bitte die Bankverbindung mit „Onlinebanking“ anlegen.';
                }

                continue;
            }
            DB::transaction(fn () => $this->konto((int) $hkonto->id, $konto));
        }

        return $this;
    }

    private function konto(int $hibiscusId, Konto $konto): void
    {
        $bisher = (int) Umsatz::withTrashed()->where('konto_id', $konto->id)->max('externe_id');
        $zeilen = self::db()->table('umsatz')->where('konto_id', $hibiscusId)->where('id', '>', $bisher)
            ->where(fn ($q) => $q->whereNull('flags')->orWhereRaw('(flags & ?) = 0', [self::FLAG_VORGEMERKT]))
            ->orderBy('id')->get();
        if ($zeilen->isEmpty()) {
            return;
        }

        // nicht doppelt zu eingelesenen Kontoauszügen
        $auszugBis = Umsatz::query()->where('konto_id', $konto->id)->where('importiert', true)->where('anfangsbestand', false)
            ->whereNull('externe_id')->max('buchungstag');
        if ($auszugBis !== null) {
            $vorher = $zeilen->count();
            $zeilen = $zeilen->filter(fn (object $z): bool => self::datum($z->datum ?? $z->valuta) > Carbon::parse($auszugBis)->toDateString())->values();
            if ($vorher > $zeilen->count()) {
                $this->doppelt += $vorher - $zeilen->count();
                $this->hinweise[] = Umsatz::kontobezeichnung($konto).': Umsätze bis '.Carbon::parse($auszugBis)->format('d.m.Y')
                    .' stammen aus Kontoauszügen; aus Hibiscus kommen nur spätere.';
            }
        }

        if (! Umsatz::query()->where('konto_id', $konto->id)->exists() && ($erster = $zeilen->first()) !== null && $erster->saldo !== null) {
            $datum = self::datum($erster->datum ?? $erster->valuta);
            $betrag = round((float) $erster->saldo - (float) $erster->betrag, 2);
            try {
                Umsatz::anfangsbestandErfassen($konto->id, $datum, $betrag, hash('sha256', 'anfangsbestand|'.$konto->id.'|'.$datum));
                $this->hinweise[] = 'Anfangsbestand '.Umsatz::kontobezeichnung($konto).' am '.Carbon::parse($datum)->format('d.m.Y')
                    .': '.number_format($betrag, 2, ',', '.').' € (aus dem ersten Umsatz in Hibiscus).';
            } catch (ValidationException $fehler) {
                $this->hinweise = array_values(array_unique([...$this->hinweise, ...$fehler->validator->errors()->all()]));
            }
        }

        foreach ($zeilen as $zeile) {
            if (Umsatz::withTrashed()->where('konto_id', $konto->id)->where('externe_id', $zeile->id)->exists()) {
                $this->doppelt++;

                continue;
            }
            $umsatz = new Umsatz(['konto_id' => $konto->id, ...self::daten($zeile)]);
            $umsatz->externe_id = (int) $zeile->id;
            try {
                $umsatz->alsImportiert(hash('sha256', 'hibiscus|'.$konto->id.'|'.$zeile->id))->save();
            } catch (ValidationException $fehler) {
                $this->uebergangen++;
                $this->hinweise = array_values(array_unique([...$this->hinweise, ...$fehler->validator->errors()->all()]));

                continue;
            }
            $this->eingelesen++;
        }
    }

    /**
     * Felder eines Umsatzes aus einer Zeile der Hibiscus-Tabelle umsatz.
     *
     * @return array<string, mixed>
     */
    public static function daten(object $zeile): array
    {
        $konto = strtoupper((string) preg_replace('/\s+/', '', (string) ($zeile->empfaenger_konto ?? '')));
        $bank = strtoupper(trim((string) ($zeile->empfaenger_blz ?? '')));
        $zweck = implode('', array_map(fn ($t): string => (string) $t, [$zeile->zweck ?? '', $zeile->zweck2 ?? '', $zeile->zweck3 ?? '']));
        $name = trim(((string) ($zeile->empfaenger_name ?? '')).' '.((string) ($zeile->empfaenger_name2 ?? '')));

        return [
            'buchungstag' => self::datum($zeile->datum ?? $zeile->valuta),
            'valuta' => $zeile->valuta ? self::datum($zeile->valuta) : null,
            'betrag' => round((float) $zeile->betrag, 2),
            'waehrung' => 'EUR',
            'gegenkonto_name' => $name !== '' ? mb_substr($name, 0, 140) : null,
            'gegenkonto_iban' => preg_match('/^[A-Z]{2}\d{2}[A-Z0-9]{10,30}$/', $konto) ? $konto : null,
            'gegenkonto_bic' => preg_match('/^[A-Z]{6}[A-Z0-9]{2}([A-Z0-9]{3})?$/', $bank) ? $bank : null,
            'verwendungszweck' => ($v = self::zweckBereinigen($zweck)) !== '' ? mb_substr($v, 0, 500) : null,
            'kontostand' => $zeile->saldo !== null ? round((float) $zeile->saldo, 2) : null,
            'referenz' => filled($zeile->endtoendid ?? null) && ($zeile->endtoendid ?? '') !== 'NOTPROVIDED' ? mb_substr((string) $zeile->endtoendid, 0, 100) : null,
        ];
    }

    /**
     * Verwendungszweck ohne Zeilenumbrüche und ohne die SEPA-Kennungen davor und dahinter
     * (Munus 1: Verwendungszweck_bereinigen): Text nach „SVWZ+“, abgeschnitten vor „ABWA+“,
     * „IBAN:“, „BIC:“, „EREF:“ und „TAN1:“.
     */
    public static function zweckBereinigen(string $zweck): string
    {
        $text = str_replace(["\r\n", "\r", "\n"], '', $zweck);
        if (str_contains($text, 'SVWZ+')) {
            $text = explode('SVWZ+', $text, 2)[1];
        }
        foreach (['ABWA+', 'IBAN:', 'BIC:', 'EREF:', 'TAN1:'] as $kennung) {
            $teile = explode($kennung, $text, 2);
            if (count($teile) > 1 && trim($teile[0]) !== '') {
                $text = $teile[0];
            }
        }

        return trim((string) preg_replace('/\s+/', ' ', $text));
    }

    private static function db(): ConnectionInterface
    {
        return DB::connection(self::VERBINDUNG);
    }

    /** @return array<string, Konto> */
    private static function kontenNachIban(): array
    {
        return Konto::query()->where('onlinebanking', true)->get()
            ->filter(fn (Konto $k): bool => filled($k->iban))
            ->keyBy(fn (Konto $k): string => self::iban($k->iban))->all();
    }

    private static function iban(?string $iban): string
    {
        return strtoupper((string) preg_replace('/\s+/', '', (string) $iban));
    }

    private static function datum(mixed $wert): string
    {
        return Carbon::parse((string) $wert)->toDateString();
    }
}

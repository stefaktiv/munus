<?php

namespace App\Online;

use App\Models\Emailadresse;
use App\Models\Newsletter;
use App\Models\Newsletterabo;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use SimpleXMLElement;

/**
 * Newsletterabos und -sperren aus der Onlinekomponente (Munus 1: Datenimport_Newsletterabos mit
 * Prod_Insert_NLA_XML_Abarbeitung und Datenimport_Newslettersperren).
 *
 * Abos: Wer in der Onlinekomponente Newsletter auswählt und die Auswahl per Mail bestätigt,
 * schickt immer die ganze Auswahl. Sie ersetzt die bisherigen Abos dieser Adresse: neue Abos
 * kommen hinzu, beendete leben wieder auf, nicht mehr gewählte enden; „alle Abos löschen“
 * (Newsletter 0) beendet alle. Fehlt die Adresse in Munus, wird sie ohne Inhaber angelegt.
 *
 * Sperren gelten für alle Newsletter und alle gleichen Adressen. Ist eine Adresse mehrfach
 * gespeichert, wird jede gesperrt und ein Hinweis zum Zusammenführen ausgegeben (anders als
 * Munus 1, das dann abbrach). Unbekannte Adressen meldet die Onlinekomponente dem Absender.
 */
class Newsletterabgleich
{
    public function __construct(private Verbindung $verbindung = new Verbindung) {}

    /** @return array{anzahl: int, hinweise: list<string>} */
    public function abos(): array
    {
        $xml = $this->xml('newsletterabos_select.php', 'Newsletterabos abholen');
        $auswahlen = [];
        foreach ($xml->Newsletterabo as $knoten) {
            $adresse = self::adresse((string) $knoten->Email_Adresse);
            $code = trim((string) $knoten->NLA_ZC);
            if ($adresse === null) {
                $this->importiert((int) $knoten->NLA_ID);

                continue;
            }
            $schluessel = mb_strtolower($adresse).'|'.$code;
            $auswahlen[$schluessel] ??= ['adresse' => $adresse, 'ids' => [], 'newsletter' => [],
                'datum' => self::datum((string) $knoten->NLA_Datum) ?? today()];
            $auswahlen[$schluessel]['ids'][] = (int) $knoten->NLA_ID;
            $auswahlen[$schluessel]['newsletter'][] = (int) $knoten->NL_ID;
        }
        uasort($auswahlen, fn (array $a, array $b): int => min($a['ids']) <=> min($b['ids']));

        $hinweise = [];
        foreach ($auswahlen as $auswahl) {
            $hinweise = [...$hinweise, ...self::auswahlUebernehmen($auswahl['adresse'], $auswahl['newsletter'], $auswahl['datum'])];
            foreach ($auswahl['ids'] as $id) {
                $this->importiert($id);
            }
        }

        return ['anzahl' => count($auswahlen), 'hinweise' => array_values(array_unique($hinweise))];
    }

    /**
     * Übernimmt die Auswahl einer Adresse. Newsletter 0 heißt „alle Abos beenden“; unbekannte
     * Newsletter werden übergangen.
     *
     * @param  list<int>  $newsletterIds
     * @return list<string> Hinweise
     */
    public static function auswahlUebernehmen(string $adresse, array $newsletterIds, Carbon $datum): array
    {
        $gewaehlt = Newsletter::query()->whereIn('id', array_filter($newsletterIds))->pluck('id')->all();

        return DB::transaction(function () use ($adresse, $gewaehlt, $datum): array {
            $mails = self::gleicheAdressen($adresse);
            if ($mails->isEmpty()) {
                $mails = collect([Emailadresse::query()->create(['adresse' => $adresse, 'privat' => true,
                    'hinweistext' => 'Automatisch angelegt durch Anmeldung zum Newsletter'])]);
            }
            foreach ($mails as $mail) {
                /** @var Emailadresse $mail */
                $mail->newsletterabos()->whereNull('ende')->whereNotIn('newsletter_id', $gewaehlt)->get()
                    ->each(fn (Newsletterabo $abo) => $abo->update(['ende' => $datum]));
                foreach ($gewaehlt as $id) {
                    $abo = $mail->newsletterabos()->firstOrNew(['newsletter_id' => $id]);
                    if (! $abo->exists || $abo->ende !== null) {
                        $abo->fill(['beginn' => $datum, 'ende' => null, 'quelle' => Newsletterabo::ONLINE])->save();
                    }
                }
            }

            return $mails->count() > 1 ? [self::mehrfachHinweis($adresse, $mails->count())] : [];
        });
    }

    /** @return array{anzahl: int, unbekannt: int, hinweise: list<string>} */
    public function sperren(): array
    {
        $xml = $this->xml('newslettersperre_select.php', 'Newslettersperren abholen');
        $ergebnis = ['anzahl' => 0, 'unbekannt' => 0, 'hinweise' => []];
        foreach ($xml->Sperrungen as $knoten) {
            $id = (int) $knoten->NLS_ID;
            $adresse = self::adresse((string) $knoten->NLS_Email_Adresse);
            $gesperrt = $adresse === null ? 0 : self::adresseSperren($adresse);
            if ($gesperrt === 0) {
                // Unbekannte Adresse: Die Onlinekomponente schreibt dem Absender, dass nichts gesperrt wurde.
                $this->verbindung->sendenOderFehler('nlsfehlerhafteemail.php', ['NLS_ID' => $id], 'Hinweis zur Newslettersperre '.$id);
                $ergebnis['unbekannt']++;
            } else {
                $ergebnis['anzahl']++;
                if ($gesperrt > 1) {
                    $ergebnis['hinweise'][] = self::mehrfachHinweis((string) $adresse, $gesperrt);
                }
            }
            $this->verbindung->sendenOderFehler('newslettersperre_update.php', ['NLS_ID' => $id], 'Newslettersperre '.$id.' als importiert markieren');
        }

        return $ergebnis;
    }

    /** Sperrt alle gleichen Adressen; liefert ihre Anzahl (0 = unbekannt). */
    public static function adresseSperren(string $adresse): int
    {
        $mails = self::gleicheAdressen($adresse);
        foreach ($mails as $mail) {
            /** @var Emailadresse $mail */
            if (! $mail->newslettersperre) {
                $mail->update(['newslettersperre' => true]);
            }
        }

        return $mails->count();
    }

    /** @return Collection<int, Emailadresse> */
    public static function gleicheAdressen(string $adresse): Collection
    {
        return Emailadresse::query()->whereRaw('LOWER(TRIM(adresse)) = ?', [mb_strtolower(trim($adresse))])->orderBy('id')->get();
    }

    public static function mehrfachHinweis(string $adresse, int $anzahl): string
    {
        return "Die E-Mail-Adresse {$adresse} ist {$anzahl}-mal gespeichert. Bitte unter „Verwaltung → Dubletten“ im Reiter "
            .'„Kontaktdaten“ zusammenführen.';
    }

    private static function adresse(string $wert): ?string
    {
        $wert = trim($wert);

        return filter_var($wert, FILTER_VALIDATE_EMAIL) ? mb_substr($wert, 0, 255) : null;
    }

    private static function datum(string $wert): ?Carbon
    {
        return preg_match('/^\d{4}-\d{2}-\d{2}/', trim($wert)) ? Carbon::parse(substr(trim($wert), 0, 10))->startOfDay() : null;
    }

    private function importiert(int $id): void
    {
        if ($id > 0) {
            $this->verbindung->sendenOderFehler('newsletterabos_update.php', ['NLA_ID' => $id], 'Newsletterabo '.$id.' als importiert markieren');
        }
    }

    private function xml(string $skript, string $was): SimpleXMLElement
    {
        $antwort = $this->verbindung->pruefen($this->verbindung->holen($skript), $was);
        $vorher = libxml_use_internal_errors(true);
        $xml = simplexml_load_string(trim($antwort->roh), options: LIBXML_NONET | LIBXML_NOCDATA);
        libxml_clear_errors();
        libxml_use_internal_errors($vorher);
        if ($xml === false) {
            throw new OnlineFehler("$was: Die Antwort der Onlinekomponente ist kein gültiges XML.");
        }

        return $xml;
    }
}

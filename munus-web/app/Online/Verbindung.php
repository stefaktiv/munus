<?php

namespace App\Online;

use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\PendingRequest;
use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Http;

/**
 * Signierte Aufrufe der Onlinekomponente. Die Verbindung baut immer die Verwaltung auf; die
 * Onlinekomponente prüft Signatur, Zeit (± 5 Minuten) und Einmalwert (zugang.inc.php).
 * Adresse und Schlüssel stehen in config/munus.php (online).
 */
class Verbindung
{
    public static function eingerichtet(): bool
    {
        return filled(config('munus.online.adresse')) && strlen((string) config('munus.online.schluessel')) >= 32;
    }

    public static function adresse(): string
    {
        return rtrim((string) config('munus.online.adresse'), '/');
    }

    /** @param  array<string, scalar|null>  $parameter */
    public function holen(string $skript, array $parameter = []): Antwort
    {
        $abfrage = http_build_query($this->texte($parameter), '', '&', PHP_QUERY_RFC3986);

        return $this->aufrufen('GET', $skript, $abfrage, '', fn (PendingRequest $anfrage, string $url): Response => $anfrage->get($url));
    }

    /** @param  array<string, scalar|null>  $felder */
    public function senden(string $skript, array $felder): Antwort
    {
        $inhalt = http_build_query($this->texte($felder), '', '&', PHP_QUERY_RFC3986);

        return $this->aufrufen('POST', $skript, '', $inhalt,
            fn (PendingRequest $anfrage, string $url): Response => $anfrage->withBody($inhalt, 'application/x-www-form-urlencoded')->post($url));
    }

    /** @param  array<string, scalar|null>  $felder */
    public function hochladen(string $skript, array $felder, string $dateifeld, string $inhalt, string $dateiname): Antwort
    {
        $felder = $this->texte($felder);
        $kontrolltext = Signatur::kontrolltext($felder, [$dateifeld => $inhalt]);

        return $this->aufrufen('POST', $skript, '', $kontrolltext,
            fn (PendingRequest $anfrage, string $url): Response => $anfrage->attach($dateifeld, $inhalt, $dateiname)->post($url, $felder));
    }

    /**
     * Wie senden(), wirft aber einen Fehler, wenn die Onlinekomponente nicht mit Erfolg antwortet.
     *
     * @param  array<string, scalar|null>  $felder
     */
    public function sendenOderFehler(string $skript, array $felder, string $was): Antwort
    {
        try {
            $antwort = $this->senden($skript, $felder);
        } catch (OnlineFehler $e) {
            // Den Schritt nennen, damit klar ist, bei welchem Aufruf es hakt
            $klasse = $e::class;
            throw new $klasse("$was: ".$e->getMessage(), previous: $e);
        }

        return $this->pruefen($antwort, $was);
    }

    public function pruefen(Antwort $antwort, string $was): Antwort
    {
        if (! $antwort->erfolgreich()) {
            $grund = $antwort->klartext !== '' ? $antwort->klartext : 'keine verwertbare Antwort';
            throw new OnlineFehler("$was: $grund (Rückmeldung {$antwort->rueckmeldung}).");
        }

        return $antwort;
    }

    /**
     * @param  callable(PendingRequest, string): Response  $absenden
     */
    private function aufrufen(string $methode, string $skript, string $abfrage, string $signierterInhalt, callable $absenden): Antwort
    {
        if (! self::eingerichtet()) {
            throw new OnlineFehler('Die Onlinekomponente ist nicht eingerichtet: Adresse und Schlüssel fehlen in den Einstellungen des Servers (MUNUS_ONLINE_ADRESSE, MUNUS_ONLINE_SCHLUESSEL).');
        }
        $basis = self::adresse();
        if (config('munus.online.nur_https') && ! str_starts_with(strtolower($basis), 'https://')) {
            throw new OnlineFehler('Die Adresse der Onlinekomponente muss mit https:// beginnen.');
        }

        $zeit = now()->getTimestamp();
        $nonce = Signatur::nonce();
        $text = Signatur::text($methode, $skript, $abfrage, $zeit, $nonce, hash('sha256', $signierterInhalt));

        $anfrage = Http::timeout(max(5, (int) config('munus.online.zeitlimit')))
            ->withHeaders([
                'X-Munus-Zeit' => (string) $zeit,
                'X-Munus-Nonce' => $nonce,
                'X-Munus-Signatur' => Signatur::berechnen((string) config('munus.online.schluessel'), $text),
                'User-Agent' => 'Munus',
            ]);
        if (filled(config('munus.online.zugang_benutzer'))) {
            $anfrage = $anfrage->withBasicAuth((string) config('munus.online.zugang_benutzer'), (string) config('munus.online.zugang_kennwort'));
        }

        $url = $basis.'/'.$skript.($abfrage !== '' ? '?'.$abfrage : '');
        try {
            $antwort = $absenden($anfrage, $url);
        } catch (ConnectionException $e) {
            throw new OnlineFehler('Die Onlinekomponente ist nicht erreichbar ('.$basis.'). Bitte Adresse und Internetverbindung prüfen.', previous: $e);
        }

        return match (true) {
            $antwort->status() === 401 => throw new OnlineFehler('Die Onlinekomponente verlangt einen Testzugang (Benutzer und Kennwort), der fehlt oder nicht stimmt.'),
            $antwort->status() === 403 => throw new OnlineFehler('Die Onlinekomponente hat den Zugang abgelehnt. Mögliche Ursachen: Der Schlüssel stimmt nicht mit dem der Onlinekomponente überein, die Uhrzeit des Servers weicht um mehr als 5 Minuten ab, oder die Verbindung läuft nicht über HTTPS.'),
            $antwort->status() === 404 => throw new SchnittstelleFehlt("Die Onlinekomponente kennt die Schnittstelle $skript nicht. Ist die Adresse richtig und die Onlinekomponente vollständig?"),
            $antwort->status() >= 400 => throw new OnlineFehler('Die Onlinekomponente meldet einen Fehler (HTTP '.$antwort->status().'). Die Ursache steht im Fehlerprotokoll des Webservers.'),
            default => Antwort::ausXml($antwort->status(), $antwort->body()),
        };
    }

    /**
     * Werte als Text, wie die Onlinekomponente sie erwartet: Wahrheitswerte wie in Access als
     * -1 und 0 (die Onlinekomponente prüft teils auf == -1), leere Werte als leerer Text.
     *
     * @param  array<string, scalar|null>  $werte
     * @return array<string, string>
     */
    private function texte(array $werte): array
    {
        return array_map(fn ($wert): string => match (true) {
            $wert === null => '',
            is_bool($wert) => $wert ? '-1' : '0',
            default => (string) $wert,
        }, $werte);
    }
}

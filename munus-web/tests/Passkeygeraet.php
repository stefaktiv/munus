<?php

namespace Tests;

/**
 * Nachgebildetes Passkey-Gerät für Tests: erzeugt einen ES256-Schlüssel, beantwortet die Optionen
 * von App\Sicherheit\Passkeys wie ein Browser mit Windows Hello oder Fingerabdruck und zählt die
 * Signaturen mit.
 */
class Passkeygeraet
{
    public string $kennung;

    public int $zaehler = 0;

    public ?string $benutzerkennung = null;

    private \OpenSSLAsymmetricKey $schluessel;

    public function __construct(public ?string $herkunft = null)
    {
        // wie der Browser: Herkunft ist die aufgerufene Adresse
        $this->herkunft ??= request()->getSchemeAndHttpHost();
        $this->kennung = random_bytes(16);
        $this->schluessel = openssl_pkey_new(['private_key_type' => OPENSSL_KEYTYPE_EC, 'curve_name' => 'prime256v1']);
    }

    /** Antwort auf die Registrierungsoptionen (JSON wie aus dem Browser) */
    public function registrieren(string $optionenJson, ?string $herkunft = null): string
    {
        $optionen = json_decode($optionenJson, true);
        $this->benutzerkennung = self::dekodieren($optionen['user']['id']);
        $client = $this->clientdaten('webauthn.create', $optionen['challenge'], $herkunft);
        $ec = openssl_pkey_get_details($this->schluessel)['ec'];
        // OpenSSL lässt führende Nullbytes weg; COSE verlangt je 32 Bytes
        $koordinate = fn (string $wert): string => str_pad($wert, 32, "\0", STR_PAD_LEFT);
        $coseSchluessel = self::cbor([1 => 2, 3 => -7, -1 => 1, -2 => ['bytes' => $koordinate($ec['x'])], -3 => ['bytes' => $koordinate($ec['y'])]]);
        $authData = hash('sha256', $optionen['rp']['id'], true).chr(0x45).pack('N', $this->zaehler)
            .str_repeat("\0", 16).pack('n', strlen($this->kennung)).$this->kennung.$coseSchluessel;
        $objekt = self::cbor(['fmt' => 'none', 'attStmt' => [], 'authData' => ['bytes' => $authData]]);

        return json_encode(['id' => self::kodieren($this->kennung), 'rawId' => self::kodieren($this->kennung), 'type' => 'public-key',
            'response' => ['clientDataJSON' => self::kodieren($client), 'attestationObject' => self::kodieren($objekt), 'transports' => ['internal']]]);
    }

    /** Antwort auf die Anmeldeoptionen */
    public function anmelden(string $optionenJson, ?string $herkunft = null, ?string $rpId = null): string
    {
        $optionen = json_decode($optionenJson, true);
        $this->zaehler++;
        $client = $this->clientdaten('webauthn.get', $optionen['challenge'], $herkunft);
        $authData = hash('sha256', $rpId ?? $optionen['rpId'], true).chr(0x05).pack('N', $this->zaehler);
        openssl_sign($authData.hash('sha256', $client, true), $signatur, $this->schluessel, OPENSSL_ALGO_SHA256);

        return json_encode(['id' => self::kodieren($this->kennung), 'rawId' => self::kodieren($this->kennung), 'type' => 'public-key',
            'response' => ['clientDataJSON' => self::kodieren($client), 'authenticatorData' => self::kodieren($authData),
                'signature' => self::kodieren($signatur), 'userHandle' => self::kodieren((string) $this->benutzerkennung)]]);
    }

    private function clientdaten(string $typ, string $challenge, ?string $herkunft): string
    {
        return json_encode(['type' => $typ, 'challenge' => $challenge, 'origin' => $herkunft ?? $this->herkunft, 'crossOrigin' => false],
            JSON_UNESCAPED_SLASHES);
    }

    public static function kodieren(string $daten): string
    {
        return rtrim(strtr(base64_encode($daten), '+/', '-_'), '=');
    }

    public static function dekodieren(string $text): string
    {
        return base64_decode(strtr($text, '-_', '+/'));
    }

    /** Kleiner CBOR-Kodierer: Zahlen, Texte, Bytes (['bytes' => …]) und Tabellen */
    private static function cbor(mixed $wert): string
    {
        $kopf = function (int $art, int $laenge): string {
            return match (true) {
                $laenge < 24 => chr(($art << 5) | $laenge),
                $laenge < 256 => chr(($art << 5) | 24).chr($laenge),
                default => chr(($art << 5) | 25).pack('n', $laenge),
            };
        };

        return match (true) {
            is_int($wert) => $wert >= 0 ? $kopf(0, $wert) : $kopf(1, -1 - $wert),
            is_string($wert) => $kopf(3, strlen($wert)).$wert,
            is_array($wert) && array_keys($wert) === ['bytes'] => $kopf(2, strlen($wert['bytes'])).$wert['bytes'],
            is_array($wert) => $kopf(5, count($wert)).implode('', array_map(
                fn ($k, $v): string => self::cbor($k).self::cbor($v), array_keys($wert), $wert)),
        };
    }
}

<?php

namespace App\Online;

/**
 * Antwort der Onlinekomponente. Die Schnittstellen antworten mit XML:
 * <Knoten><Rueckmeldung>1</Rueckmeldung><Rueckmeldung_Klartext>…</Rueckmeldung_Klartext>…</Knoten>.
 * Positive Rückmeldungen bedeuten Erfolg, negative einen Fehler.
 */
class Antwort
{
    /** @param  array<string, string>  $werte  weitere Knoten unterhalb der Wurzel */
    public function __construct(
        public readonly int $status,
        public readonly string $knoten,
        public readonly int $rueckmeldung,
        public readonly string $klartext,
        public readonly array $werte = [],
        public readonly string $roh = '',
    ) {}

    public static function ausXml(int $status, string $inhalt): self
    {
        $vorher = libxml_use_internal_errors(true);
        $xml = simplexml_load_string(trim($inhalt), options: LIBXML_NONET | LIBXML_NOCDATA);
        libxml_clear_errors();
        libxml_use_internal_errors($vorher);

        if ($xml === false) {
            return new self($status, '', 0, '', [], $inhalt);
        }

        $werte = [];
        foreach ($xml->children() as $name => $kind) {
            if ($kind->count() === 0) {
                $werte[(string) $name] = trim((string) $kind);
            }
        }

        return new self($status, $xml->getName(), (int) ($werte['Rueckmeldung'] ?? 0),
            (string) ($werte['Rueckmeldung_Klartext'] ?? ''), $werte, $inhalt);
    }

    public function erfolgreich(): bool
    {
        return $this->status === 200 && $this->rueckmeldung > 0;
    }

    public function wert(string $name): ?string
    {
        return $this->werte[$name] ?? null;
    }
}

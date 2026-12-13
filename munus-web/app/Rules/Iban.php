<?php

namespace App\Rules;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

/** IBAN mit Prüfziffer (ISO 13616, Modulo 97); Leerzeichen und Kleinschreibung sind erlaubt. */
class Iban implements ValidationRule
{
    public static function gueltig(?string $iban): bool
    {
        $iban = strtoupper((string) preg_replace('/\s+/', '', (string) $iban));
        if (! preg_match('/^[A-Z]{2}[0-9]{2}[A-Z0-9]{11,30}$/', $iban)) {
            return false;
        }
        if (str_starts_with($iban, 'DE') && strlen($iban) !== 22) {
            return false;
        }
        $ziffern = '';
        foreach (str_split(substr($iban, 4).substr($iban, 0, 4)) as $zeichen) {
            $ziffern .= ctype_digit($zeichen) ? $zeichen : (string) (ord($zeichen) - 55);
        }
        $rest = 0;
        foreach (str_split($ziffern, 7) as $teil) {
            $rest = (int) ($rest.$teil) % 97;
        }

        return $rest === 1;
    }

    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if ($value !== null && trim((string) $value) !== '' && ! self::gueltig((string) $value)) {
            $fail('Die IBAN ist ungültig. Bitte Länge und Prüfziffer kontrollieren, z. B. DE02 1203 0000 0000 2020 51.');
        }
    }
}

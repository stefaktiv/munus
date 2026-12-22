<?php

namespace App\Rules;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

/**
 * E-Mail-Adresse wie in Munus 1 (Emailadresse_prüfen): keine Leerzeichen, Kommas, Semikolons,
 * Umlaute, „&“ oder „*“, genau ein „@“ und ein Punkt im Teil nach dem „@“. Dazu die Prüfung von
 * PHP, damit nur Adressen gespeichert werden, an die sich auch senden lässt.
 */
class Mailadresse implements ValidationRule
{
    public static function gueltig(?string $adresse): bool
    {
        $adresse = trim((string) $adresse);
        if ($adresse === '' || preg_match('/[\s,;&*äöüÄÖÜß]/u', $adresse) || substr_count($adresse, '@') !== 1) {
            return false;
        }
        [, $domain] = explode('@', $adresse);
        if (! str_contains($domain, '.') || str_ends_with($domain, '.') || str_starts_with($domain, '.')) {
            return false;
        }

        return filter_var($adresse, FILTER_VALIDATE_EMAIL) !== false;
    }

    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if ($value !== null && $value !== '' && ! self::gueltig((string) $value)) {
            $fail('Bitte eine gültige E-Mail-Adresse eingeben, z. B. max.mustermann@example.org (ohne Leerzeichen, Kommas und Umlaute).');
        }
    }
}

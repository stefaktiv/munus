<?php

namespace App\Versand;

/**
 * Druckformate für Etiketten und Umschläge. Maße in Millimetern.
 * - Brother QL-720NW mit 62-mm-Endlosrolle (DK-22205): je Etikett eine Seite 100 × 62 mm
 *   (Querformat); der Druckertreiber schneidet nach jeder Seite.
 * - A4-Etikettenbögen: die zwei gebräuchlichsten Adressformate.
 * - Briefumschläge DL und C5 ohne Fenster.
 */
final class Druckformat
{
    public const FORMATE = [
        'rolle_adresse' => 'Etikettendrucker 62 mm: Adressetikett (100 mm)',
        'rolle_erweitert' => 'Etikettendrucker 62 mm: Adressetikett erweitert (100 mm)',
        'rolle_namensschild' => 'Etikettendrucker 62 mm: Namensschild (100 mm)',
        'a4_70x36' => 'A4-Bogen 70 × 36 mm, 24 Etiketten (z. B. Zweckform 3475)',
        'a4_99x38' => 'A4-Bogen 99,1 × 38,1 mm, 14 Etiketten (z. B. L7163)',
        'umschlag_dl' => 'Briefumschlag DL (220 × 110 mm)',
        'umschlag_c5' => 'Briefumschlag C5 (229 × 162 mm)',
    ];

    /** Bogen: Etikettenbreite, -höhe, Spalten, Zeilen, Rand links, Rand oben, Abstand waagerecht, Abstand senkrecht */
    public const BOEGEN = [
        'a4_70x36' => [70, 36, 3, 8, 0, 4.5, 0, 0],
        'a4_99x38' => [99.1, 38.1, 2, 7, 4.65, 15.15, 2.5, 0],
    ];

    public const ROLLE = [100, 62];

    /** Umschlag: Breite, Höhe, Anschrift links, Anschrift oben */
    public const UMSCHLAEGE = [
        'umschlag_dl' => [220, 110, 110, 50],
        'umschlag_c5' => [229, 162, 120, 80],
    ];

    public static function istBogen(string $format): bool
    {
        return isset(self::BOEGEN[$format]);
    }

    public static function istNamensschild(string $format): bool
    {
        return $format === 'rolle_namensschild';
    }

    /** Etiketten je Bogen, sonst 1 */
    public static function jeSeite(string $format): int
    {
        return self::istBogen($format) ? self::BOEGEN[$format][2] * self::BOEGEN[$format][3] : 1;
    }

    /** Seitengröße in mm: [Breite, Höhe] */
    public static function seite(string $format): array
    {
        return match (true) {
            self::istBogen($format) => [210, 297],
            isset(self::UMSCHLAEGE[$format]) => [self::UMSCHLAEGE[$format][0], self::UMSCHLAEGE[$format][1]],
            default => self::ROLLE,
        };
    }
}

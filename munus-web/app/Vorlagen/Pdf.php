<?php

namespace App\Vorlagen;

use Dompdf\Dompdf;
use Dompdf\Options;

/** PDF aus einer Blade-Vorlage (DejaVu Sans, keine externen Inhalte). */
class Pdf
{
    /**
     * @param  array<string, mixed>  $daten
     * @param  string|array{0: float, 1: float, 2: float, 3: float}  $papier  „A4“ oder Maße in Punkt
     */
    public static function aus(string $ansicht, array $daten, string|array $papier = 'A4', string $ausrichtung = 'portrait'): string
    {
        $optionen = new Options;
        $optionen->setDefaultFont('DejaVu Sans');
        $optionen->setIsRemoteEnabled(false);
        $optionen->setTempDir(sys_get_temp_dir());
        $pdf = new Dompdf($optionen);
        $pdf->loadHtml(view($ansicht, $daten)->render());
        $pdf->setPaper($papier, $ausrichtung);
        $pdf->render();

        return (string) $pdf->output();
    }

    /** Millimeter in Punkt (für eigene Papiergrößen) */
    public static function mm(float $mm): float
    {
        return $mm * 72 / 25.4;
    }
}

<?php

namespace App\Versand;

use App\Models\Einstellung;
use App\Models\Verband;
use Dompdf\Dompdf;
use Dompdf\Options;
use Illuminate\Support\Collection;

/** Erzeugt Etiketten, Namensschilder und Umschläge als PDF. */
class Druck
{
    /** Einstellung: Verband, dessen Name und Anschrift als Absender gedruckt werden */
    public const EINSTELLUNG_ABSENDER = 'versand.absender_verband_id';

    public static function absender(): ?string
    {
        $verband = Verband::query()->find(Einstellung::wert(self::EINSTELLUNG_ABSENDER));

        return $verband ? Anschrift::einzeilig($verband->name, $verband) : null;
    }

    /**
     * @param  Collection<int, Empfaenger>  $empfaenger
     * @param  int  $start  bei Bögen: erstes freies Etikett (1 = oben links)
     */
    public static function pdf(Collection $empfaenger, string $format, bool $mitAbsender = true, int $start = 1): string
    {
        abort_unless(isset(Druckformat::FORMATE[$format]), 422);
        $liste = Druckformat::istNamensschild($format) ? $empfaenger->values() : $empfaenger->filter(fn (Empfaenger $e) => $e->anschrift !== null)->values();
        $jeSeite = Druckformat::jeSeite($format);
        $start = max(1, min($start, $jeSeite));
        $plaetze = [...array_fill(0, $start - 1, null), ...$liste->all()];

        $optionen = new Options;
        $optionen->setDefaultFont('DejaVu Sans');
        $optionen->setIsRemoteEnabled(false);
        $optionen->setTempDir(sys_get_temp_dir());
        $pdf = new Dompdf($optionen);
        [$breite, $hoehe] = Druckformat::seite($format);
        $pdf->loadHtml(view('versand.druck', [
            'format' => $format, 'seiten' => array_chunk($plaetze, $jeSeite), 'breite' => $breite, 'hoehe' => $hoehe,
            'bogen' => Druckformat::BOEGEN[$format] ?? null, 'umschlag' => Druckformat::UMSCHLAEGE[$format] ?? null,
            'absender' => $mitAbsender ? self::absender() : null,
        ])->render());
        $mm = 72 / 25.4;
        $pdf->setPaper([0, 0, $breite * $mm, $hoehe * $mm]);
        $pdf->render();

        return (string) $pdf->output();
    }
}

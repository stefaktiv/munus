<?php

namespace App\Versand;

use App\Models\Anmeldung;
use App\Models\Freizeit;
use App\Models\Katalogwert;
use Dompdf\Dompdf;
use Dompdf\Options;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Str;

/**
 * Zertifikat über die Teilnahme an einer Freizeit oder Schulung (Munus 1: Berichte 500 und 501).
 * Munus 1 hatte für eine bestimmte Schulung einen festen Inhaltstext; hier sind Überschrift,
 * Text und Inhalte frei und nur vorbelegt.
 */
class Teilnahmezertifikat
{
    /** Katalog 3: Referent */
    public const STATUS_REFERENT = 310;

    /** Platzhalter im Text => Bedeutung */
    public const PLATZHALTER = [
        '{Name}' => 'Vor- und Nachname',
        '{Geburtsdatum}' => 'Geburtsdatum (leer, wenn unbekannt)',
        '{Titel}' => 'Titel der Freizeit',
        '{Zeitraum}' => 'Zeitraum der Freizeit',
        '{Ort}' => 'Ort der Freizeit',
    ];

    /** Vorbelegung des Formulars. @return array<string, string|null> */
    public static function vorbelegung(Freizeit $freizeit): array
    {
        $art = Katalogwert::klartext(Freizeit::KATALOG_ART, $freizeit->art);
        [$name, $funktion] = self::unterzeichner($freizeit);
        $begonnen = $freizeit->beginn !== null && $freizeit->beginn->lte(now());
        $verband = $freizeit->verband;
        $verbandOrt = $verband && ($zeilen = Anschrift::zeilen($verband)) ? preg_replace('/^\d+\s+/', '', (string) end($zeilen)) : null;

        return [
            'ueberschrift' => 'Zertifikat',
            'untertitel' => 'über die Teilnahme an'.($art ? ' der Veranstaltung' : '').' „'.$freizeit->bezeichnung().'“',
            'text' => 'Hiermit wird bescheinigt, dass {Name}{Geburtsdatum} {Zeitraum} in {Ort} an der Veranstaltung „{Titel}“ teilgenommen hat.',
            'inhalte' => null,
            // Vor Beginn ausgestellte Zertifikate tragen Ort und letzten Tag der Freizeit
            'ort' => $begonnen ? ($verbandOrt ?? $freizeit->ort) : $freizeit->ort,
            'datum' => ($begonnen ? today() : ($freizeit->ende ?? $freizeit->beginn))?->toDateString(),
            'unterzeichner' => $name,
            'funktion' => $funktion,
        ];
    }

    /** Referent der Freizeit, sonst der Freizeitleiter: [Name, Funktion]. @return array{0: string|null, 1: string|null} */
    public static function unterzeichner(Freizeit $freizeit): array
    {
        $mitarbeiter = $freizeit->anmeldungen()->mitarbeiter()->angemeldet()->with('person')->orderBy('id')->get();
        $referent = $mitarbeiter->first(fn (Anmeldung $a): bool => $a->status === self::STATUS_REFERENT && $a->person !== null);
        if ($referent) {
            return [trim($referent->person->vorname.' '.$referent->person->nachname), 'Referent'];
        }
        $leiter = $mitarbeiter->first(fn (Anmeldung $a): bool => in_array(Anmeldung::AUFGABE_FREIZEITLEITER, $a->aufgaben ?? [], true) && $a->person !== null);

        return $leiter ? [trim($leiter->person->vorname.' '.$leiter->person->nachname), 'Freizeitleitung'] : [$freizeit->leitung, $freizeit->leitung ? 'Freizeitleitung' : null];
    }

    public static function text(string $vorlage, Anmeldung $anmeldung): string
    {
        $person = $anmeldung->person;
        $freizeit = $anmeldung->freizeit;
        $zeitraum = $freizeit->beginn && $freizeit->ende && ! $freizeit->beginn->isSameDay($freizeit->ende)
            ? 'vom '.$freizeit->beginn->format('d.m.Y').' bis '.$freizeit->ende->format('d.m.Y')
            : ($freizeit->beginn ? 'am '.$freizeit->beginn->format('d.m.Y') : '');

        return trim((string) preg_replace('/ {2,}/', ' ', strtr($vorlage, [
            '{Name}' => trim(($person?->vorname ?? '').' '.($person?->nachname ?? '')),
            '{Geburtsdatum}' => $person?->geburtsdatum ? ', geboren am '.$person->geburtsdatum->format('d.m.Y').',' : '',
            '{Titel}' => $freizeit->bezeichnung(),
            '{Zeitraum}' => $zeitraum,
            '{Ort}' => (string) $freizeit->ort,
        ])));
    }

    /**
     * Ein Blatt je Anmeldung.
     *
     * @param  Collection<int, Anmeldung>  $anmeldungen
     * @param  array<string, mixed>  $angaben  wie vorbelegung()
     */
    public static function pdf(Collection $anmeldungen, array $angaben): string
    {
        $anmeldungen = $anmeldungen->filter(fn (Anmeldung $a): bool => $a->person !== null)->values();
        $verband = $anmeldungen->first()?->freizeit?->verband;
        $optionen = new Options;
        $optionen->setDefaultFont('DejaVu Sans');
        $optionen->setIsRemoteEnabled(false);
        $optionen->setTempDir(sys_get_temp_dir());
        $pdf = new Dompdf($optionen);
        $pdf->loadHtml(view('versand.zertifikat', [
            'blaetter' => $anmeldungen->map(fn (Anmeldung $a): string => self::text((string) $angaben['text'], $a))->all(),
            'angaben' => $angaben, 'verband' => $verband?->name ?? config('app.name'),
            'datum' => filled($angaben['datum'] ?? null) ? Carbon::parse($angaben['datum'])->format('d.m.Y') : null,
        ])->render());
        $pdf->setPaper('A4');
        $pdf->render();

        return (string) $pdf->output();
    }

    public static function dateiname(Freizeit $freizeit): string
    {
        return Str::slug('Zertifikate '.$freizeit->bezeichnung(), '-', 'de').'.pdf';
    }
}

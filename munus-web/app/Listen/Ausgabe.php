<?php

namespace App\Listen;

use App\Models\Protokolleintrag;
use Dompdf\Dompdf;
use Dompdf\Options;
use Illuminate\Support\Facades\Auth;
use OpenSpout\Common\Entity\Row;
use OpenSpout\Common\Entity\Style\Style;
use OpenSpout\Writer\XLSX\Writer;
use PhpOffice\PhpWord\IOFactory;
use PhpOffice\PhpWord\PhpWord;
use PhpOffice\PhpWord\SimpleType\Jc;
use Symfony\Component\HttpFoundation\Response;

/**
 * Ausgabe einer Liste wie in Munus 1: PDF, Excel im Aufbau der Liste, Excel mit
 * Rohdaten (alle Angaben) und Word. Eine Vorschau wie in Access gibt es nicht; das PDF öffnet
 * der Browser ohnehin selbst.
 */
class Ausgabe
{
    public const FORMATE = [
        'pdf' => 'PDF',
        'xlsx' => 'Excel',
        'rohdaten' => 'Excel (Rohdaten)',
        'docx' => 'Word',
    ];

    private const ENDUNGEN = ['pdf' => 'pdf', 'xlsx' => 'xlsx', 'rohdaten' => 'xlsx', 'docx' => 'docx'];

    private const MIME = [
        'pdf' => 'application/pdf',
        'xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    ];

    /** Nutzbare Breite einer Seite in Twips (Ränder je 1 cm). */
    private const SEITENBREITE = ['A4' => [10772, 15704], 'A3' => [15704, 22677]];

    // ------------------------------------------------------------ Inhalt

    /**
     * Zeilen der Liste in der Reihenfolge der Spalten, mit laufender Nummer und Abschnitten.
     *
     * @return list<array{abschnitt: string}|array{zellen: list<string>, farbe: string|null, fett: bool}>
     */
    public static function zeilen(Liste $liste): array
    {
        $zeilen = [];
        $abschnitt = $liste->abschnitt();
        $aktuell = null;
        $nummer = 0;
        foreach ($liste->datensaetze() as $datensatz) {
            if ($abschnitt !== null && ($datensatz[$abschnitt] ?? null) !== $aktuell) {
                $aktuell = $datensatz[$abschnitt] ?? null;
                $zeilen[] = ['abschnitt' => (string) $aktuell];
                $nummer = 0;
            }
            $nummeriert = $liste->nummeriert($datensatz);
            $nummer += $nummeriert ? 1 : 0;
            $zeilen[] = ['zellen' => array_map(
                fn (Spalte $s): string => $s->feld === Spalte::NUMMER ? ($nummeriert ? (string) $nummer : '') : (string) ($datensatz[$s->feld] ?? ''),
                $liste->spalten(),
            ), 'farbe' => $liste->farbe($datensatz), 'fett' => $liste->fett($datensatz)];
        }

        return $zeilen;
    }

    /** Angaben für den Kopf. @return array<string, mixed> */
    public static function kopf(Liste $liste): array
    {
        return $liste->kopfdaten();
    }

    /** Faktor, um die Spalten auf die Seitenbreite zu bringen (nie vergrößern). */
    private static function faktor(Liste $liste): float
    {
        $summe = array_sum(array_map(fn (Spalte $s): int => $s->breite, $liste->spalten())) ?: 1;
        $verfuegbar = self::SEITENBREITE[$liste->papier()][$liste->querformat() ? 1 : 0];

        return min(1.0, $verfuegbar / $summe);
    }

    // ------------------------------------------------------------ Formate

    public static function pdf(Liste $liste): string
    {
        $optionen = new Options;
        $optionen->setDefaultFont('DejaVu Sans');
        $optionen->setIsRemoteEnabled(false);
        $optionen->setTempDir(sys_get_temp_dir());

        $faktor = self::faktor($liste);
        $pdf = new Dompdf($optionen);
        $pdf->loadHtml(view('listen.pdf', [
            'liste' => $liste, 'kopf' => self::kopf($liste), 'zeilen' => self::zeilen($liste),
            'faktor' => $faktor, 'schrift' => round(8 * max($faktor, 0.7), 1),
        ])->render());
        $pdf->setPaper($liste->papier(), $liste->querformat() ? 'landscape' : 'portrait');
        $pdf->render();

        $seite = $pdf->getCanvas();
        $schrift = $pdf->getFontMetrics()->getFont('DejaVu Sans');
        $seite->page_text($seite->get_width() - 120, $seite->get_height() - 24, 'SEITE {PAGE_NUM} VON {PAGE_COUNT}', $schrift, 7, [0.3, 0.3, 0.3]);

        return (string) $pdf->output();
    }

    /** Excel im Aufbau der Liste: Kopfzeilen, Spaltenüberschriften, Zeilen. */
    public static function excel(Liste $liste): string
    {
        $kopf = self::kopf($liste);
        $fett = (new Style)->setFontBold();

        return self::tabelle($liste, function (Writer $writer, string $datei) use ($liste, $kopf, $fett): void {
            foreach ($liste->spalten() as $i => $spalte) {
                $writer->getOptions()->setColumnWidth(max(4, $spalte->breite / 110), $i + 1);
            }
            $writer->openToFile($datei);
            $writer->addRow(Row::fromValues([$kopf['ueberschrift']], (new Style)->setFontBold()->setFontSize(14)));
            $writer->addRow(Row::fromValues([$kopf['freizeit']], $fett));
            if (($kopf['id'] ?? null) !== null) {
                $writer->addRow(Row::fromValues(['Freizeit-ID: '.$kopf['id']]));
            }
            foreach ($liste->eckdaten() as $bezeichnung => $wert) {
                $writer->addRow(Row::fromValues([$bezeichnung.':', $wert]));
            }
            foreach ($liste->vortabellen() as $tabelle) {
                $writer->addRow(Row::fromValues([]));
                $writer->addRow(Row::fromValues([$tabelle['titel']], $fett));
                foreach ($tabelle['zeilen'] as $zeile) {
                    $writer->addRow(Row::fromValues($zeile));
                }
            }
            $writer->addRow(Row::fromValues([]));
            $writer->addRow(Row::fromValues(array_map(fn (Spalte $s): string => str_replace("\n", ' ', $s->titel), $liste->spalten()), $fett));
            foreach (self::zeilen($liste) as $zeile) {
                $writer->addRow(match (true) {
                    isset($zeile['abschnitt']) => Row::fromValues([$zeile['abschnitt']], $fett),
                    $zeile['farbe'] !== null || $zeile['fett'] => Row::fromValues($zeile['zellen'],
                        tap(new Style, fn (Style $stil) => $zeile['fett'] ? $stil->setFontBold() : null)->setFontColor($zeile['farbe'] ?? '000000')),
                    default => Row::fromValues($zeile['zellen']),
                });
            }
            if ($liste->fussnote()) {
                $writer->addRow(Row::fromValues([]));
                $writer->addRow(Row::fromValues([$liste->fussnote()]));
            }
        });
    }

    /** Excel mit allen Angaben der Datensätze, zum Filtern und Weiterverarbeiten. */
    public static function rohdaten(Liste $liste): string
    {
        $datensaetze = $liste->datensaetze();
        $felder = [];
        foreach ($datensaetze as $d) {
            $felder += array_fill_keys(array_keys($d), true);
        }
        // Interne Felder (mit Unterstrich) gehören nicht in die Rohdaten
        $felder = array_values(array_filter(array_keys($felder), fn (string $f): bool => ! str_starts_with($f, '_')));

        return self::tabelle($liste, function (Writer $writer, string $datei) use ($datensaetze, $felder): void {
            $writer->openToFile($datei);
            $writer->addRow(Row::fromValues($felder, (new Style)->setFontBold()));
            foreach ($datensaetze as $d) {
                $writer->addRow(Row::fromValues(array_map(fn (string $f): mixed => $d[$f] ?? null, $felder)));
            }
        });
    }

    private static function tabelle(Liste $liste, \Closure $schreiben): string
    {
        $datei = tempnam(sys_get_temp_dir(), 'munus');
        $writer = new Writer;
        $schreiben($writer, $datei);
        $writer->getCurrentSheet()->setName(mb_substr(str_replace(['/', '\\', '?', '*', ':', '[', ']'], ' ', $liste->ueberschrift()), 0, 31));
        $writer->close();
        $inhalt = (string) file_get_contents($datei);
        unlink($datei);

        return $inhalt;
    }

    public static function word(Liste $liste): string
    {
        $kopf = self::kopf($liste);
        $faktor = self::faktor($liste);
        $schrift = round(8 * max($faktor, 0.7), 1);
        $zeilen = self::zeilen($liste);

        $word = new PhpWord;
        $word->setDefaultFontName('Calibri');
        $word->setDefaultFontSize(9);
        $abschnitt = $word->addSection([
            // Erst das Papierformat, dann die Ausrichtung: PHPWord setzt mit dem Papierformat die Maße neu.
            'paperSize' => $liste->papier(),
            'orientation' => $liste->querformat() ? 'landscape' : 'portrait',
            'marginLeft' => 567, 'marginRight' => 567, 'marginTop' => 567, 'marginBottom' => 567,
        ]);

        $fuss = $abschnitt->addFooter()->addTable(['width' => 100 * 50, 'unit' => 'pct']);
        $fuss->addRow();
        $fuss->addCell(7000)->addText($kopf['erstellt'], ['size' => 7, 'color' => '555555']);
        $fuss->addCell(3000)->addPreserveText('SEITE {PAGE} VON {NUMPAGES}', ['size' => 7, 'color' => '555555'], ['alignment' => Jc::END]);

        foreach (self::kopfzeilen($liste, $kopf) as [$text, $stil]) {
            $abschnitt->addText(htmlspecialchars($text), $stil, ['spaceAfter' => 40]);
        }
        foreach ($liste->vortabellen() as $vortabelle) {
            $abschnitt->addTextBreak();
            $abschnitt->addText(htmlspecialchars($vortabelle['titel']), ['bold' => true, 'size' => 10], ['spaceAfter' => 40]);
            $klein = $abschnitt->addTable(['cellMargin' => 40, 'layout' => 'fixed']);
            foreach ($vortabelle['zeilen'] as $zeile) {
                $klein->addRow();
                foreach ($zeile as $wert) {
                    // Bezeichnungen breit, Zahlen schmal, damit auch die 15 Wochen auf eine Seite passen
                    $klein->addCell(is_numeric($wert) || $wert === '' || $wert === null ? 600 : 2300)->addText(htmlspecialchars((string) $wert), ['size' => 9, 'bold' => is_string($wert) && str_ends_with($wert, ':')], ['spaceAfter' => 0]);
                }
            }
        }
        $abschnitt->addTextBreak();

        $tabelle = $abschnitt->addTable(['borderBottomSize' => 4, 'borderBottomColor' => '999999', 'cellMargin' => 40, 'layout' => 'fixed']);
        $tabelle->addRow(null, ['tblHeader' => true]);
        foreach ($liste->spalten() as $spalte) {
            $zelle = $tabelle->addCell((int) ($spalte->breite * $faktor), ['bgColor' => 'EFE7DA', 'borderBottomSize' => 8, 'borderBottomColor' => 'A07A3C']);
            foreach (explode("\n", $spalte->titel) as $teil) {
                $zelle->addText(htmlspecialchars($teil), ['bold' => true, 'size' => $schrift], ['spaceAfter' => 0]);
            }
        }
        foreach ($zeilen as $zeile) {
            $tabelle->addRow(null, ['cantSplit' => true]);
            if (isset($zeile['abschnitt'])) {
                $tabelle->addCell((int) (array_sum(array_map(fn (Spalte $s): int => $s->breite, $liste->spalten())) * $faktor), ['gridSpan' => count($liste->spalten())])
                    ->addText(htmlspecialchars($zeile['abschnitt']), ['bold' => true, 'size' => $schrift + 1]);

                continue;
            }
            foreach ($liste->spalten() as $i => $spalte) {
                $zelle = $tabelle->addCell((int) ($spalte->breite * $faktor), ['borderBottomSize' => 2, 'borderBottomColor' => 'CCCCCC']);
                foreach (explode("\n", $zeile['zellen'][$i]) as $teil) {
                    $zelle->addText(htmlspecialchars($teil), ['size' => $schrift, 'bold' => $zeile['fett'], 'color' => $zeile['farbe'] ?? '000000'], ['spaceAfter' => 0, 'alignment' => $spalte->ausrichtung === 'rechts' ? Jc::END : Jc::START]);
                }
            }
        }
        if ($zeilen === []) {
            $abschnitt->addText('Keine Einträge.');
        }
        if ($liste->fussnote()) {
            $abschnitt->addTextBreak();
            $abschnitt->addText(htmlspecialchars($liste->fussnote()), ['size' => 7, 'color' => '555555']);
        }

        $datei = tempnam(sys_get_temp_dir(), 'munus');
        IOFactory::createWriter($word, 'Word2007')->save($datei);
        $inhalt = (string) file_get_contents($datei);
        unlink($datei);

        return $inhalt;
    }

    /** Kopfzeilen für Word: [Text, Schrift]. @return list<array{string, array<string, mixed>}> */
    private static function kopfzeilen(Liste $liste, array $kopf): array
    {
        if ($liste->kopf() === Liste::KOPF_ALLGEMEIN) {
            return [
                [$kopf['verband'], ['size' => 11]],
                [$kopf['ueberschrift'], ['bold' => true, 'size' => 18]],
                ...(($kopf['freizeit'] ?? '') !== '' ? [[$kopf['freizeit'], ['bold' => true, 'size' => 11]]] : []),
                ...array_map(fn (string $b, string|int $w): array => [$b.': '.$w, ['size' => 10]], array_keys($liste->eckdaten()), $liste->eckdaten()),
            ];
        }
        if ($liste->kopf() === Liste::KOPF_JUGENDRING) {
            return [
                ['Teilnehmerliste', ['bold' => true, 'size' => 11]],
                [$kopf['ueberschrift'], ['bold' => true, 'size' => 14]],
                ['Bezeichnung der Maßnahme: '.$kopf['titel'], ['size' => 10]],
                ['Ort der Maßnahme: '.($kopf['ort'] ?? ''), ['size' => 10]],
                ['Antragsteller: '.$kopf['verband'], ['size' => 10]],
                ['Beginnt am: '.($kopf['beginn'] ?? '').'    Endet am: '.($kopf['ende'] ?? ''), ['size' => 10]],
            ];
        }
        $zeilen = [
            [$kopf['verband'], ['size' => 11]],
            [$kopf['ueberschrift'], ['bold' => true, 'size' => 18]],
            [$kopf['freizeit'], ['bold' => true, 'size' => 11]],
            ['Freizeit-ID: '.$kopf['id'].($liste->kopf() === Liste::KOPF_BREIT
                ? '    Teilnehmerzahl: '.$kopf['teilnehmerzahl'].' (min: '.($kopf['teilnehmer_min'] ?? '').' / max: '.($kopf['teilnehmer_max'] ?? '').')' : ''), ['bold' => true, 'size' => 10]],
        ];
        foreach ($liste->eckdaten() as $bezeichnung => $wert) {
            $zeilen[] = [$bezeichnung.': '.$wert, ['size' => 10]];
        }

        return $zeilen;
    }

    // ------------------------------------------------------------ Antwort

    /** Inhalt und Dateiname; vertrauliche Listen werden im Protokoll vermerkt. @return array{string, string, string} */
    public static function erzeugen(Liste $liste, string $format): array
    {
        $format = array_key_exists($format, self::FORMATE) ? $format : 'pdf';
        $endung = self::ENDUNGEN[$format];
        $inhalt = match ($format) {
            'xlsx' => self::excel($liste),
            'rohdaten' => self::rohdaten($liste),
            'docx' => self::word($liste),
            default => self::pdf($liste),
        };

        if (($eintrag = $liste->protokolleintrag(self::FORMATE[$format])) !== null) {
            Protokolleintrag::query()->create([
                'zeitpunkt' => now(),
                'benutzer_id' => Auth::id(),
                'aktion' => Protokolleintrag::AUSGEGEBEN,
                'tabelle' => $eintrag['tabelle'],
                'datensatz_id' => $eintrag['datensatz_id'],
                'aenderungen' => ['liste' => $liste::titel(), 'format' => self::FORMATE[$format]],
                'hinweis' => $eintrag['hinweis'],
            ]);
        }

        $dateiname = $format === 'rohdaten' ? str_replace('.xlsx', '-rohdaten.xlsx', $liste->dateiname($endung)) : $liste->dateiname($endung);

        return [$inhalt, $dateiname, self::MIME[$endung]];
    }

    public static function antwort(Liste $liste, string $format): Response
    {
        [$inhalt, $dateiname, $mime] = self::erzeugen($liste, $format);

        return response($inhalt, 200, [
            'Content-Type' => $mime,
            'Content-Disposition' => 'attachment; filename="'.$dateiname.'"',
            'Cache-Control' => 'private, no-store',
        ]);
    }
}

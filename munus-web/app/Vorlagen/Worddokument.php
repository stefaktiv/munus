<?php

namespace App\Vorlagen;

use App\Models\Wordvorlage;
use Illuminate\Support\Str;
use InvalidArgumentException;
use PhpOffice\PhpWord\TemplateProcessor;
use ZipArchive;

/**
 * Füllt eine Wordvorlage aus: Platzhalter ${Name} werden durch ihre Werte ersetzt, Zeilenumbrüche
 * bleiben erhalten. Unbekannte Platzhalter bleiben leer. Ergebnis ist ein DOCX-Dokument, das sich
 * in Word weiterbearbeiten und als PDF speichern lässt.
 */
class Worddokument
{
    /** @param  array<string, string>  $werte */
    public static function fuellen(Wordvorlage $vorlage, array $werte): string
    {
        $inhalt = $vorlage->inhalt();
        if ($inhalt === null || $inhalt === '') {
            throw new InvalidArgumentException('Die Datei der Wordvorlage „'.$vorlage->bezeichnung.'“ fehlt.');
        }

        return self::aus($inhalt, $werte);
    }

    /** @param  array<string, string>  $werte */
    public static function aus(string $docx, array $werte): string
    {
        $quelle = tempnam(sys_get_temp_dir(), 'munus-vorlage-');
        $ziel = tempnam(sys_get_temp_dir(), 'munus-dokument-');
        try {
            file_put_contents($quelle, $docx);
            try {
                $prozessor = new TemplateProcessor($quelle);
            } catch (\Throwable) {
                throw new InvalidArgumentException('Die Wordvorlage ist keine gültige DOCX-Datei.');
            }
            foreach ($prozessor->getVariables() as $name) {
                $wert = $werte[$name] ?? $werte[trim($name)] ?? '';
                $prozessor->setValue($name, htmlspecialchars(str_replace("\r", '', $wert), ENT_XML1 | ENT_QUOTES, 'UTF-8'));
            }
            $prozessor->saveAs($ziel);

            return (string) file_get_contents($ziel);
        } finally {
            @unlink($quelle);
            @unlink($ziel);
        }
    }

    /** Platzhalter einer Vorlage, z. B. zur Prüfung beim Hochladen @return list<string> */
    public static function platzhalter(string $docx): array
    {
        $quelle = tempnam(sys_get_temp_dir(), 'munus-vorlage-');
        try {
            file_put_contents($quelle, $docx);

            return array_values(array_unique((new TemplateProcessor($quelle))->getVariables()));
        } catch (\Throwable) {
            throw new InvalidArgumentException('Die Datei ist keine gültige DOCX-Datei.');
        } finally {
            @unlink($quelle);
        }
    }

    /**
     * Mehrere Dokumente als ZIP; die Namen werden bei Bedarf durchnummeriert.
     *
     * @param  array<string, string>  $dokumente  Dateiname => Inhalt
     */
    public static function zip(array $dokumente): string
    {
        $datei = tempnam(sys_get_temp_dir(), 'munus-zip-');
        try {
            $zip = new ZipArchive;
            $zip->open($datei, ZipArchive::OVERWRITE);
            foreach ($dokumente as $name => $inhalt) {
                $zip->addFromString((string) $name, $inhalt);
            }
            $zip->close();

            return (string) file_get_contents($datei);
        } finally {
            @unlink($datei);
        }
    }

    public static function dateiname(string $vorlage, string $zusatz): string
    {
        return Str::slug($vorlage.' '.$zusatz, '-', 'de').'.docx';
    }
}

<?php

namespace App\Qr;

use chillerlan\QRCode\Common\EccLevel;
use chillerlan\QRCode\Output\QROutputInterface;
use chillerlan\QRCode\QRCode as Erzeuger;
use chillerlan\QRCode\QROptions;

/**
 * Erzeugt QR-Codes als SVG oder PNG (Bibliothek chillerlan/php-qrcode, MIT). Fehlerkorrektur M,
 * wie es der GiroCode verlangt; ein Rand von vier Modulen hält Abstand zu Text und Rahmen.
 */
class QrCode
{
    public const FORMATE = ['png' => 'PNG (Bild)', 'svg' => 'SVG (beliebig vergrößerbar)'];

    /** PNG braucht die PHP-Erweiterung GD; ohne sie gibt es nur SVG. */
    public static function pngMoeglich(): bool
    {
        return extension_loaded('gd');
    }

    public static function svg(string $text): string
    {
        return self::erzeugen($text, QROutputInterface::MARKUP_SVG);
    }

    /** PNG als Binärdaten; $groesse ist die Kantenlänge eines Moduls in Pixeln */
    public static function png(string $text, int $groesse = 10): string
    {
        return self::erzeugen($text, QROutputInterface::GDIMAGE_PNG, $groesse);
    }

    /** Als Daten-URL zum Einbetten in HTML und PDF (PNG, wenn möglich, sonst SVG) */
    public static function datenUrl(string $text): string
    {
        return self::pngMoeglich()
            ? 'data:image/png;base64,'.base64_encode(self::png($text))
            : 'data:image/svg+xml;base64,'.base64_encode(self::svg($text));
    }

    private static function erzeugen(string $text, string $ausgabe, int $groesse = 10): string
    {
        $optionen = new QROptions([
            'outputType' => $ausgabe,
            'outputBase64' => false,
            'eccLevel' => EccLevel::M,
            'addQuietzone' => true,
            'quietzoneSize' => 4,
            'scale' => $groesse,
            'svgAddXmlHeader' => true,
            'drawLightModules' => false,
        ]);

        return (new Erzeuger($optionen))->render($text);
    }
}

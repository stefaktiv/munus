<?php
/*****************************************************************************
 * Gemeinsamer Start für alle Seiten und Schnittstellen der Onlinekomponente
 *
 * Bindet Konfiguration, Datenbank, Hilfsfunktionen, Mailversand und
 * Zugangsprüfung ein und stellt die Grundeinstellungen her (UTF-8, keine
 * Fehlerdetails im Browser).
 *****************************************************************************/

// Fehler nie mit Details im Browser zeigen, sondern ins Server-Log schreiben
ini_set("display_errors", "0");
ini_set("log_errors", "1");
error_reporting(E_ALL);

// Zeichensatz: durchgängig UTF-8
ini_set("default_charset", "UTF-8");
mb_internal_encoding("UTF-8");
date_default_timezone_set("Europe/Berlin");

if (!is_file(__DIR__ . "/config/verbandinfo.php") || !is_file(__DIR__ . "/config/DBConnect.inc.php")) {
    http_response_code(500);
    exit("Die Onlinekomponente ist noch nicht eingerichtet (config/verbandinfo.php und config/DBConnect.inc.php fehlen, siehe docs/installation.md).");
}
require_once __DIR__ . "/config/verbandinfo.php";

// Vorgaben für Einstellungen, die in älteren config/verbandinfo.php noch fehlen
$VER_Reisebedingungen           = $VER_Reisebedingungen ?? $VER_Webseite ?? "";
$VER_Pauschalreise_Veranstalter = $VER_Pauschalreise_Veranstalter ?? "";
$VER_Pauschalreise_Absicherung  = $VER_Pauschalreise_Absicherung ?? $VER_Pauschalreise_Veranstalter;
$VER_Email_DNS_Pruefung         = $VER_Email_DNS_Pruefung ?? true;
$VER_HMAC_nur_HTTPS             = $VER_HMAC_nur_HTTPS ?? true;
$VER_Kat_PGMA_Art               = (int)($VER_Kat_PGMA_Art ?? 0);
$VER_Kat_PGMA_Funktion          = (int)($VER_Kat_PGMA_Funktion ?? 0);
$VER_Verbandsliste_zentral      = ($VER_Verbandsliste_zentral ?? false) === true;
$VER_App_Zusatzangaben_Arten    = array_map("intval", (array)($VER_App_Zusatzangaben_Arten ?? array(1000)));
$VER_Impressum                  = (string)($VER_Impressum ?? "");
$VER_Datenschutzerklaerung      = (string)($VER_Datenschutzerklaerung ?? "");
if ($VER_Datenschutzerklaerung === "") {
    // ohne eigene Datenschutzerklärung: das Muster dieser Onlinekomponente
    $VER_Datenschutzerklaerung = rtrim((string)($VER_Webseite_Anmeldung ?? ""), "/") . "/datenschutz.php";
}
$VER_Quelltext                  = (string)($VER_Quelltext ?? "https://github.com/stefaktiv/munus");
$VER_Vertreter                  = (string)($VER_Vertreter ?? "");
$VER_Datenschutzbeauftragter    = (string)($VER_Datenschutzbeauftragter ?? "");
$VER_Aufsichtsbehoerde          = (string)($VER_Aufsichtsbehoerde ?? "");
$VER_Datenschutz_Zusatz         = (string)($VER_Datenschutz_Zusatz ?? "");
$VER_Datenschutz_Stand          = (string)($VER_Datenschutz_Stand ?? "");
$VER_Telefon                    = (string)($VER_Telefon ?? "");
$VER_NLS_Link                   = (string)($VER_NLS_Link ?? "");
require_once __DIR__ . "/db.inc.php";
require_once __DIR__ . "/funktionen.inc.php";
require_once __DIR__ . "/mail.inc.php";
require_once __DIR__ . "/zugang.inc.php";

// Fußzeile mit Impressum, Datenschutz und Quelltext in jede HTML-Seite einfügen
// (Seitenfuss_einfuegen in funktionen.inc.php)
ob_start("Seitenfuss_einfuegen");


/** Text für die HTML-Ausgabe maskieren (Schutz gegen eingeschleusten Code) */
function h($wert): string
{
    if (is_array($wert) || is_object($wert)) {
        return "";   // Listen werden nie als Text ausgegeben (z.B. manipulierte Formularfelder name[]=...)
    }
    return htmlspecialchars((string)$wert, ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
}

/** Einfache Fehlerseite ausgeben und abbrechen */
function Fehlerseite(string $text, int $status = 500): void
{
    if (!headers_sent()) {
        http_response_code($status);
        header("Content-Type: text/html; charset=UTF-8");
    }
    echo "<!DOCTYPE html>\n<html lang='de'><head><meta charset='UTF-8'><title>Fehler</title></head><body><p>" . h($text) . "</p></body></html>";
    exit;
}

// Unerwartete Fehler: Details ins Log, dem Besucher nur eine allgemeine Meldung
set_exception_handler(function (Throwable $e) {
    error_log("munus: " . get_class($e) . ": " . $e->getMessage() . " in " . $e->getFile() . ":" . $e->getLine());
    Fehlerseite("Es ist ein interner Fehler aufgetreten - die Anfrage konnte nicht verarbeitet werden.", 500);
});


/**
 * Eingaben, die kein gültiges UTF-8 sind (z.B. Latin-1/Windows-1252 aus älteren
 * Fassungen der Access-Datenbank), nach UTF-8 umwandeln.
 */
function Eingaben_nach_UTF8(array $werte): array
{
    foreach ($werte as $schluessel => $wert) {
        if (is_array($wert)) {
            $werte[$schluessel] = Eingaben_nach_UTF8($wert);
        } elseif (is_string($wert) && !mb_check_encoding($wert, "UTF-8")) {
            $werte[$schluessel] = mb_convert_encoding($wert, "UTF-8", "Windows-1252");
        }
    }
    return $werte;
}

// Unveränderte POST-Daten für die Signaturprüfung von Datei-Uploads aufheben
$MUNUS_POST_ROH = $_POST;
$_GET     = Eingaben_nach_UTF8($_GET);
$_POST    = Eingaben_nach_UTF8($_POST);
$_REQUEST = Eingaben_nach_UTF8($_REQUEST);
$_COOKIE  = Eingaben_nach_UTF8($_COOKIE);

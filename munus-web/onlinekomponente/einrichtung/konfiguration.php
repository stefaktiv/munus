<?php
/*****************************************************************************
 * Schreibt die Konfiguration der Onlinekomponente (config/DBConnect.inc.php und
 * config/verbandinfo.php) aus Umgebungsvariablen. Genutzt von der Musterumgebung
 * (bereitstellung/strato/online_aktivieren.sh) und den automatischen Tests.
 *
 * Aufruf: php konfiguration.php ZIELORDNER
 *
 * Umgebungsvariablen:
 *   ONLINE_DB_HOST, ONLINE_DB_NAME, ONLINE_DB_BENUTZER, ONLINE_DB_KENNWORT
 *   ONLINE_ADRESSE          Adresse der Onlinekomponente, ohne "/" am Ende
 *   ONLINE_HMAC_SCHLUESSEL  gemeinsamer Schlüssel mit der Verwaltung (mind. 32 Zeichen)
 *   ONLINE_SHA_SALT         zweiter Zufallswert (mind. 32 Zeichen)
 *   ONLINE_NUR_HTTPS        "nein" nur für lokale Tests ohne HTTPS (Vorgabe: ja)
 *   ONLINE_QUELLTEXT        Adresse des Quelltexts (AGPL-3.0)
 *
 * Organisation, Adressen und Datenschutzangaben sind Musterwerte. Ein SMTP-Server
 * ist nicht eingetragen, der Mailversand ist damit abgeschaltet.
 *****************************************************************************/

if (PHP_SAPI !== 'cli') {
    exit(1);
}

$ziel = rtrim((string) ($argv[1] ?? ''), '/');
if ($ziel === '' || ! is_dir($ziel)) {
    fwrite(STDERR, "Zielordner fehlt oder ist nicht vorhanden.\n");
    exit(1);
}

$wert = function (string $name, bool $pflicht = true): string {
    $inhalt = getenv($name);
    if (($inhalt === false || $inhalt === '') && $pflicht) {
        fwrite(STDERR, "Umgebungsvariable fehlt: $name\n");
        exit(1);
    }

    return $inhalt === false ? '' : $inhalt;
};
$php = fn (string $text): string => var_export($text, true);

foreach (['ONLINE_HMAC_SCHLUESSEL', 'ONLINE_SHA_SALT'] as $name) {
    if (strlen($wert($name)) < 32) {
        fwrite(STDERR, "$name muss mindestens 32 Zeichen lang sein.\n");
        exit(1);
    }
}

$adresse = rtrim($wert('ONLINE_ADRESSE'), '/');
$nurHttps = strtolower($wert('ONLINE_NUR_HTTPS', false)) === 'nein' ? 'false' : 'true';
$quelltext = $wert('ONLINE_QUELLTEXT', false) ?: 'https://github.com/stefaktiv/munus';

$db = "<?php\n// Automatisch geschrieben von einrichtung/konfiguration.php\n"
    .'$DB     = '.$php($wert('ONLINE_DB_NAME')).";\n"
    .'$Server = '.$php($wert('ONLINE_DB_HOST')).";\n"
    .'$user   = '.$php($wert('ONLINE_DB_BENUTZER')).";\n"
    .'$PW     = '.$php($wert('ONLINE_DB_KENNWORT', false)).";\n";

$verband = <<<PHP
<?php
// Automatisch geschrieben von einrichtung/konfiguration.php (Musterwerte)
\$VER_ID          = 1;
\$VER_lang        = "Musterjugendverband e.V.";
\$VER_mittel      = "Musterjugendverband";
\$VER_kurz        = "MJV";
\$VER_Bezeichnung = "Muster";
\$VER_Strasse     = "Musterstraße 7a";
\$VER_PLZ         = "77777";
\$VER_Ort         = "Musterstadt";
\$VER_PLZ_Ort     = "77777 Musterstadt";
\$VER_Telefon     = "(0777) 1234 5678";
\$VER_Fax         = "";
\$VER_Email           = "info@example.org";
\$VER_Email_Kassierer = "kasse@example.org";

\$VER_Webseite              = "https://www.example.org";
\$VER_Webseite_Anmeldung    = {$php($adresse)};
\$VER_PersGmd_Link          = \$VER_Webseite_Anmeldung . "/persgmdrueckmeldung.php?ha=";
\$VER_NLS_Link              = \$VER_Webseite_Anmeldung . "/newslettersperre.php";
\$VER_Datenschutzerklaerung = "";
\$VER_Reisebedingungen      = "https://www.example.org/reisebedingungen";
\$VER_Impressum             = "https://www.example.org/impressum";
\$VER_Quelltext             = {$php($quelltext)};

\$VER_Vertreter               = "Max Mustermann (1. Vorsitzender)";
\$VER_Datenschutzbeauftragter = "";
\$VER_Aufsichtsbehoerde       = "";
\$VER_Datenschutz_Zusatz      = "Dies ist eine Musterumgebung mit Musterdaten.";
\$VER_Datenschutz_Stand       = "";

\$VER_Pauschalreise_Veranstalter = "der Musterjugendverband e.V.";
\$VER_Pauschalreise_Absicherung  = "der Musterjugendverband e.V.";

\$VER_Kat_PGMA_Art      = 35;
\$VER_Kat_PGMA_Funktion = 36;

\$VER_Religionsabfrage         = 1;
\$VER_Format_Bestätigungsmails = 1;
\$VER_Email_DNS_Pruefung       = false;

\$VER_App_Zusatzangaben_Arten = array(1000);
\$VER_Verbandsliste_zentral   = true;

\$VER_HMAC_Schluessel = {$php($wert('ONLINE_HMAC_SCHLUESSEL'))};
\$VER_HMAC_nur_HTTPS  = {$nurHttps};
\$VER_SHA_Salt        = {$php($wert('ONLINE_SHA_SALT'))};

// Kein SMTP-Server: Mailversand abgeschaltet
\$VER_SMTP_Host       = "";
\$VER_SMTP_Port       = 587;
\$VER_SMTP_Sicherheit = "tls";
\$VER_SMTP_Benutzer   = "";
\$VER_SMTP_Passwort   = "";
\$VER_SMTP_Absender   = "anmeldung@example.org";

PHP;

$alt = umask(0077);
file_put_contents("$ziel/config/DBConnect.inc.php", $db);
file_put_contents("$ziel/config/verbandinfo.php", $verband);
umask($alt);
echo "Konfiguration geschrieben.\n";

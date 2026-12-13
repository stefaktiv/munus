<?php
/*****************************************************************************
 * Zugangsprüfung für Aufrufe aus der Access-Datenbank (HMAC-SHA256)
 *
 * Jeder Aufruf wird mit einem geheimen Schlüssel signiert, der Schlüssel selbst
 * wird nie übertragen. Die Signatur deckt Methode, Skript, URL-Parameter,
 * Zeit, Einmalwert und alle übertragenen Daten ab. Ein mitgeschnittener Aufruf
 * kann daher weder wiederholt noch verändert werden.
 *
 * Spezifikation, Testvektoren und VBA-Modul: docs/zugang-hmac.md
 *****************************************************************************/

const MUNUS_ZUGANG_ZEITFENSTER = 300;   // Sekunden Abweichung zwischen Access und Server

/** Liefert true, wenn der aktuelle Aufruf gültig signiert ist. */
function Zugang_gueltig(?string $schluessel): bool
{
    global $VER_HMAC_nur_HTTPS;

    // 1. Nur verschlüsselte Verbindungen
    $https = (!empty($_SERVER['HTTPS']) && strtolower((string)$_SERVER['HTTPS']) !== 'off')
          || (isset($_SERVER['SERVER_PORT']) && (int)$_SERVER['SERVER_PORT'] === 443)
          || (isset($_SERVER['HTTP_X_FORWARDED_PROTO']) && strtolower((string)$_SERVER['HTTP_X_FORWARDED_PROTO']) === 'https');
    if (!$https && $VER_HMAC_nur_HTTPS !== false) {
        return Zugang_Fehler("keine HTTPS-Verbindung");
    }

    // 2. Schlüssel muss konfiguriert sein
    if (!is_string($schluessel) || strlen($schluessel) < 32 || strpos($schluessel, "HIER_") === 0) {
        return Zugang_Fehler("kein gültiger Schlüssel in config/verbandinfo.php");
    }

    // 3. Werte aus Header oder URL-Parametern
    $zeit     = Zugang_Wert("HTTP_X_MUNUS_ZEIT", "munus_zeit");
    $nonce    = Zugang_Wert("HTTP_X_MUNUS_NONCE", "munus_nonce");
    $signatur = Zugang_Wert("HTTP_X_MUNUS_SIGNATUR", "munus_signatur");

    if (!preg_match('/^[0-9]{1,12}$/', $zeit)) {
        return Zugang_Fehler("Zeit fehlt oder ist ungültig");
    }
    if (!preg_match('/^[A-Za-z0-9-]{16,64}$/', $nonce)) {
        return Zugang_Fehler("Nonce fehlt oder ist ungültig");
    }
    if (!preg_match('/^[0-9a-fA-F]{64}$/', $signatur)) {
        return Zugang_Fehler("Signatur fehlt oder ist ungültig");
    }

    // 4. Zeitfenster
    if (abs(time() - (int)$zeit) > MUNUS_ZUGANG_ZEITFENSTER) {
        return Zugang_Fehler("Zeit außerhalb des erlaubten Fensters");
    }

    // 5. Signatur (zeitkonstanter Vergleich)
    $erwartet = hash_hmac("sha256", Zugang_Signaturtext($zeit, $nonce), $schluessel);
    if (!hash_equals($erwartet, strtolower($signatur))) {
        return Zugang_Fehler("Signatur stimmt nicht");
    }

    // 6. Jede Nonce nur einmal (Wiederholungsschutz)
    db_abfrage("DELETE FROM Zugang_Nonce WHERE Zeit < ?", array(time() - 2 * MUNUS_ZUGANG_ZEITFENSTER));
    try {
        db_abfrage("INSERT INTO Zugang_Nonce (Nonce, Zeit) VALUES (?, ?)", array($nonce, time()));
    } catch (Throwable $e) {
        if ($e->getCode() == 23000) {
            return Zugang_Fehler("Nonce wurde bereits verwendet (Wiederholung)");
        }
        throw $e;
    }
    return true;
}

/** Text, über den die Signatur gebildet wird (6 Zeilen, getrennt durch \n) */
function Zugang_Signaturtext(string $zeit, string $nonce): string
{
    $methode = strtoupper($_SERVER['REQUEST_METHOD'] ?? "GET");
    $datei   = basename((string)parse_url($_SERVER['REQUEST_URI'] ?? "", PHP_URL_PATH));

    // URL-Parameter unverändert, ohne die munus_*-Parameter
    $teile = array();
    foreach (explode("&", (string)($_SERVER['QUERY_STRING'] ?? "")) as $teil) {
        if ($teil === "" || preg_match('/^munus_(zeit|nonce|signatur)(=|$)/', $teil)) {
            continue;
        }
        $teile[] = $teil;
    }

    return implode("\n", array($methode, $datei, implode("&", $teile), $zeit, $nonce, Zugang_Inhalts_Hash()));
}

/**
 * SHA-256 der übertragenen Daten (Hex).
 * - normale Aufrufe (GET oder POST als application/x-www-form-urlencoded):
 *   Hash des unveränderten Request-Bodys (bei GET der Hash eines leeren Textes)
 * - Datei-Uploads (multipart/form-data, der Rohinhalt ist in PHP nicht lesbar):
 *   Hash eines Kontrolltextes aus allen Feldern in Sende-Reihenfolge
 *   ("name=wert\n") und danach allen Dateien ("datei:name=sha256-des-inhalts\n")
 */
function Zugang_Inhalts_Hash(): string
{
    $typ = strtolower((string)($_SERVER['CONTENT_TYPE'] ?? ""));
    if (strpos($typ, "multipart/form-data") === false) {
        return hash("sha256", (string)file_get_contents("php://input"));
    }
    $text = "";
    foreach (($GLOBALS['MUNUS_POST_ROH'] ?? $_POST) as $name => $wert) {
        if (is_string($wert)) {
            $text .= $name . "=" . $wert . "\n";
        }
    }
    foreach ($_FILES as $name => $datei) {
        if (is_array($datei) && isset($datei['tmp_name']) && is_string($datei['tmp_name']) && is_uploaded_file($datei['tmp_name'])) {
            $text .= "datei:" . $name . "=" . hash_file("sha256", $datei['tmp_name']) . "\n";
        }
    }
    return hash("sha256", $text);
}

/** Wert aus HTTP-Header oder ersatzweise aus URL-Parameter */
function Zugang_Wert(string $header, string $parameter): string
{
    if (isset($_SERVER[$header]) && is_string($_SERVER[$header])) {
        return trim($_SERVER[$header]);
    }
    if (isset($_GET[$parameter]) && is_string($_GET[$parameter])) {
        return trim((string)($_GET[$parameter] ?? ""));
    }
    return "";
}

/** Ablehnungsgrund nur ins Server-Log schreiben, dem Aufrufer HTTP 403 melden */
function Zugang_Fehler(string $grund): bool
{
    error_log("munus: Zugang verweigert (" . $grund . ") für " . basename($_SERVER['SCRIPT_NAME'] ?? "?")
              . " von " . ($_SERVER['REMOTE_ADDR'] ?? "-"));
    if (!headers_sent()) {
        http_response_code(403);
    }
    return false;
}

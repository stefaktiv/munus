<?php
/*****************************************************************************
 * Datenbankschicht (PDO, utf8mb4)
 *
 * Alle Zugriffe laufen über Prepared Statements: Werte aus Eingaben werden nie
 * in SQL-Texte eingesetzt, sondern als Parameter übergeben.
 * Zugangsdaten: config/DBConnect.inc.php (Vorlage: DBConnect.inc_muster.php)
 *****************************************************************************/

require_once __DIR__ . "/config/DBConnect.inc.php";

$Conn = null;

/**
 * Baut die Verbindung auf (nur einmal pro Aufruf) und legt sie in $Conn ab.
 * Der frühere Parameter für den Zeichensatz wird ignoriert: es gilt immer utf8mb4.
 */
function Conn($zeichensatz = null): PDO
{
    global $Conn, $Server, $DB, $user, $PW;

    if ($Conn instanceof PDO) {
        return $Conn;
    }
    try {
        $Conn = new PDO("mysql:host=" . $Server . ";dbname=" . $DB . ";charset=utf8mb4", $user, $PW, array(
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_EMULATE_PREPARES   => false,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ));
        // Die Access-Datenbank liefert leere Felder als leeren Text, auch für Zahlen- und
        // Datumsspalten. Diese Werte werden wie bisher in Standardwerte umgewandelt statt abgewiesen.
        $Conn->exec("SET SESSION sql_mode = 'NO_ENGINE_SUBSTITUTION'");
    } catch (Throwable $e) {
        error_log("munus: Datenbankverbindung fehlgeschlagen: " . $e->getMessage());
        Fehlerseite("Die Datenbank ist im Moment nicht erreichbar. Bitte versuche es später noch einmal.", 503);
    }
    return $Conn;
}

/** Früher: Verbindung trennen. Die Verbindung endet jetzt automatisch mit dem Aufruf. */
function DisConn(): void
{
}

/** SQL mit Platzhaltern (? oder :name) ausführen. NULL-Werte werden wie bisher als leerer Text übergeben. */
function db_abfrage(string $sql, array $parameter = array()): PDOStatement
{
    foreach ($parameter as $schluessel => $wert) {
        if ($wert === null) {
            $parameter[$schluessel] = "";
        }
    }
    $stmt = Conn()->prepare($sql);
    $stmt->execute($parameter);
    return $stmt;
}

/** Tabellen- oder Spaltenname prüfen und in Backticks setzen (nur Namen aus dem Programmcode!) */
function db_name(string $name): string
{
    if (!preg_match('/^[A-Za-z0-9_]+$/', $name)) {
        throw new InvalidArgumentException("Unzulässiger Tabellen- oder Spaltenname: " . $name);
    }
    return "`" . $name . "`";
}

/** Anzahl der Datensätze einer Tabelle, Bedingung mit Platzhaltern */
function db_anzahl(string $tabelle, string $bedingung = "", array $parameter = array()): int
{
    $sql = "SELECT COUNT(*) FROM " . db_name($tabelle) . ($bedingung !== "" ? " WHERE " . $bedingung : "");
    return (int)db_abfrage($sql, $parameter)->fetchColumn();
}

/** Wert für die XML-Ausgabe aufbereiten: & < > " maskieren, unzulässige Steuerzeichen entfernen */
function XML_Text($wert): string
{
    $text = preg_replace('/[\x00-\x08\x0B\x0C\x0E-\x1F]/', '', (string)$wert);
    return htmlspecialchars($text, ENT_XML1 | ENT_QUOTES | ENT_SUBSTITUTE, "UTF-8");
}

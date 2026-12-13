<?php
/*****************************************************************************
 * Verbandsliste für die App hochladen (signierter Aufruf aus Access)
 *
 * Nur auf der zentralen Onlinekomponente ($VER_Verbandsliste_zentral = true).
 * Access schickt die vollständige Liste aus der Zentraldatei in einem Aufruf;
 * sie ersetzt die bisherige Liste vollständig.
 *
 * POST: Benutzer_ID, Anzahl und je Verband n = 1 … Anzahl:
 *       VER_ID_n, VER_Name_n, VER_Kuerzel_n, VER_Art_n, VER_Webseite_n, VER_Online_URL_n
 * Antwort: XML (Funktion_XML_Ausgabe_Einzelwert), Rueckmeldung = Anzahl der Verbände
 *          oder negativ bei Fehlern.
 *****************************************************************************/

require_once __DIR__ . "/init.inc.php";

header("Content-Type: text/xml; charset=UTF-8");

if (!Zugang_gueltig($VER_HMAC_Schluessel)) {
    echo Funktion_XML_Ausgabe_Einzelwert("Verbandsliste", -1, "Falscher Zugangscode! Die Verbandsliste wurde nicht übernommen.");
    exit;
}
if ($VER_Verbandsliste_zentral !== true) {
    echo Funktion_XML_Ausgabe_Einzelwert("Verbandsliste", -3, "Diese Onlinekomponente führt keine Verbandsliste (config/verbandinfo.php: \$VER_Verbandsliste_zentral).");
    exit;
}

$Benutzer_ID = (int)($_POST["Benutzer_ID"] ?? 0);
$anzahl      = (int)($_POST["Anzahl"] ?? -1);
if ($anzahl < 0 || $anzahl > 500) {
    echo Funktion_XML_Ausgabe_Einzelwert("Verbandsliste", -2, "Die Anzahl der Verbände fehlt oder ist ungültig.");
    exit;
}

$liste = array();
for ($n = 1; $n <= $anzahl; $n++) {
    $id  = (int)($_POST["VER_ID_" . $n] ?? 0);
    $url = Adresse_pruefen($_POST["VER_Online_URL_" . $n] ?? "");
    $name = trim((string)($_POST["VER_Name_" . $n] ?? ""));
    if ($id <= 0 || $name === "") {
        echo Funktion_XML_Ausgabe_Einzelwert("Verbandsliste", -2, "Verband Nr. " . $n . ": ID oder Name fehlt.");
        exit;
    }
    if ($url === "") {
        echo Funktion_XML_Ausgabe_Einzelwert("Verbandsliste", -2, "Verband „" . $name . "“: Die Adresse der Onlinekomponente fehlt oder beginnt nicht mit https://.");
        exit;
    }
    $liste[] = array(
        ':id'    => $id,
        ':name'  => mb_substr($name, 0, 100),
        ':kurz'  => mb_substr(trim((string)($_POST["VER_Kuerzel_" . $n] ?? "")), 0, 10),
        ':art'   => mb_substr(trim((string)($_POST["VER_Art_" . $n] ?? "")), 0, 100),
        ':web'   => Adresse_pruefen($_POST["VER_Webseite_" . $n] ?? ""),
        ':url'   => $url,
        ':sort'  => $n,
        ':durch' => $Benutzer_ID,
    );
}

$Conn = Conn();
try {
    $Conn->beginTransaction();
    $Conn->exec("DELETE FROM Verbandsliste");
    $stmt = $Conn->prepare("INSERT INTO Verbandsliste (VER_ID, VER_Name, VER_Kuerzel, VER_Art, VER_Webseite, VER_Online_URL,
                                   VER_Sortierung, VL_hochgeladen_am, VL_hochgeladen_durch)
                            VALUES (:id, :name, :kurz, :art, :web, :url, :sort, NOW(), :durch)");
    foreach ($liste as $werte) {
        $stmt->execute($werte);
    }
    $Conn->commit();
} catch (Throwable $e) {
    if ($Conn->inTransaction()) {
        $Conn->rollBack();
    }
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    echo Funktion_XML_Ausgabe_Einzelwert("Verbandsliste", -2, "Fehler beim Speichern der Verbandsliste (z.B. doppelte Verbands-ID).");
    exit;
}

echo Funktion_XML_Ausgabe_Einzelwert("Verbandsliste", count($liste), count($liste) . " Verbände übernommen.");

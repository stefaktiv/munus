<?php
/*****************************************************************************
 * Schnittstelle für die Verwaltung: alle Katalogwerte in einem Aufruf ersetzen
 *
 * Aufruf: POST, signiert (zugang.inc.php).
 * POST: Benutzer_ID, VER_ID, Anzahl und Katalogwerte (JSON-Liste mit je
 *       Kat_ID, Kat_Schluessel, Kat_Wert, Kat_Kuerzel, Kat_Klartext,
 *       Kat_Beschreibung, Kat_nicht_loeschbar, Kat_inaktuell).
 *       JSON statt einzelner Felder, weil PHP sonst an max_input_vars scheitert.
 * Antwort: XML (Funktion_XML_Ausgabe_Einzelwert), Rueckmeldung = Anzahl der
 *          Katalogwerte oder negativ bei Fehlern. Die bisherigen Werte bleiben
 *          bei einem Fehler unverändert (Transaktion).
 *
 * Ersetzt die vielen Einzelaufrufe von katalogwerte_delete.php und
 * katalogwerte_insert.php; diese bleiben für ältere Fassungen der Verwaltung.
 *****************************************************************************/

require_once __DIR__ . "/init.inc.php";

header("Content-Type: text/xml; charset=UTF-8");

if (!Zugang_gueltig($VER_HMAC_Schluessel)) {
    echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", -1, "Falscher Zugangscode! Die Katalogwerte wurden nicht übernommen.");
    exit;
}

$Benutzer_ID = (int)($_POST["Benutzer_ID"] ?? 0);
$VER_ID      = (int)($_POST["VER_ID"] ?? 0);
$anzahl      = (int)($_POST["Anzahl"] ?? -1);
$werte       = json_decode((string)($_POST["Katalogwerte"] ?? ""), true);

if (!is_array($werte) || $anzahl < 0 || count($werte) !== $anzahl) {
    echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", -2, "Die Liste der Katalogwerte fehlt, ist unvollständig oder ungültig.");
    exit;
}

$Conn = Conn();
try {
    $Conn->beginTransaction();
    $Conn->exec("DELETE FROM Katalogwerte");
    $stmt = $Conn->prepare("INSERT INTO Katalogwerte (VER_ID, Kat_ID, Kat_Schluessel, Kat_Wert, Kat_Kuerzel, Kat_Klartext,
                                   Kat_Beschreibung, Kat_nicht_loeschbar, Kat_inaktuell, Kat_Anlagedatum, Kat_angelegt_durch)
                            VALUES (:ver, :id, :schluessel, :wert, :kuerzel, :klartext, :beschreibung, :fest, :inaktuell, NOW(), :durch)");
    foreach ($werte as $w) {
        $stmt->execute(array(
            ':ver'          => $VER_ID,
            ':id'           => (int)($w["Kat_ID"] ?? 0),
            ':schluessel'   => (int)($w["Kat_Schluessel"] ?? 0),
            ':wert'         => (int)($w["Kat_Wert"] ?? 0),
            ':kuerzel'      => mb_substr((string)($w["Kat_Kuerzel"] ?? ""), 0, 20),
            ':klartext'     => mb_substr((string)($w["Kat_Klartext"] ?? ""), 0, 255),
            ':beschreibung' => mb_substr((string)($w["Kat_Beschreibung"] ?? ""), 0, 255),
            ':fest'         => (int)($w["Kat_nicht_loeschbar"] ?? 0),
            ':inaktuell'    => (int)($w["Kat_inaktuell"] ?? 0),
            ':durch'        => $Benutzer_ID,
        ));
    }
    $Conn->commit();
} catch (Throwable $e) {
    if ($Conn->inTransaction()) {
        $Conn->rollBack();
    }
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", -2, "Fehler beim Speichern der Katalogwerte.");
    exit;
}

echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", count($werte), count($werte) . " Katalogwerte übernommen.");

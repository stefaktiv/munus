<?php
/*****************************************************************************
 * Schnittstelle für Access: Dokument (Bild, Flyer, PDF) hochladen
 *
 * Aufruf: POST multipart/form-data, signiert (zugang.inc.php)
 *   Felder: DS_ID, VER_ID, FZ_ID, DS_Versand, PersFZ_ID, DS_Verwendungszweck,
 *           DS_Zielgruppe, DS_Dateiname, DS_Dateiendung, DS_Copyright,
 *           DS_Copyright_Link, DS_Hashwert, Benutzer_ID, Benutzer
 *   Datei:  uploadfile
 * Antwort: XML (Funktion_XML_Ausgabe_Einzelwert, Knoten "Dateiupload")
 *
 * Das Dokument wird nur in der Datenbank gespeichert und über dokument.php
 * ausgeliefert. Es wird keine Datei im Webverzeichnis abgelegt.
 *****************************************************************************/

require_once __DIR__ . "/init.inc.php";

/** Erlaubte Dateitypen: Endung => MIME-Typ */
const MUNUS_DOKUMENT_TYPEN = array(
    "pdf"  => "application/pdf",
    "jpg"  => "image/jpeg",
    "jpeg" => "image/jpeg",
    "png"  => "image/png",
    "gif"  => "image/gif",
    "webp" => "image/webp",
);
const MUNUS_DOKUMENT_MAX_BYTES = 16 * 1024 * 1024;   // MEDIUMBLOB

function Antwort(int $wert, string $text, int $id = 0): void
{
    echo Funktion_XML_Ausgabe_Einzelwert("Dateiupload", $wert, $text, $id);
    exit;
}

// Hat der Server die Datei wegen seiner Upload-Grenzen verworfen? Dann kann auch die
// Signatur nicht stimmen. Deshalb vorher mit einer verständlichen Meldung abbrechen.
$upload_fehler = $_FILES["uploadfile"]["error"] ?? null;
$zu_gross = in_array($upload_fehler, array(UPLOAD_ERR_INI_SIZE, UPLOAD_ERR_FORM_SIZE), true)
         || (count($_POST) === 0 && count($_FILES) === 0 && (int)($_SERVER["CONTENT_LENGTH"] ?? 0) > 0);
if ($zu_gross) {
    Antwort(-6, "Die Datei ist größer, als der Webserver annimmt (upload_max_filesize = " . ini_get("upload_max_filesize")
              . ", post_max_size = " . ini_get("post_max_size") . "). Bitte die Grenzen in der PHP-Einstellung erhöhen!");
}

if (!Zugang_gueltig($VER_HMAC_Schluessel)) {
    Antwort(-1, "Falscher Zugangscode! Der Dateiupload wurde abgebrochen!");
}

// Werte übernehmen
$intDS_ID               = Eingabe_Zahl($_POST["DS_ID"] ?? "");
$intVER_ID              = Eingabe_Zahl($_POST["VER_ID"] ?? "");
$intFZ_ID               = Eingabe_Zahl($_POST["FZ_ID"] ?? "");
$bFZ_Versand            = Eingabe_Zahl($_POST["DS_Versand"] ?? "") != 0 ? 1 : 0;
$intPersFZ_ID           = Eingabe_Zahl($_POST["PersFZ_ID"] ?? "");
$intDS_Verwendungszweck = Eingabe_Zahl($_POST["DS_Verwendungszweck"] ?? "");
$intDS_Zielgruppe       = Eingabe_Zahl($_POST["DS_Zielgruppe"] ?? "");
$strDS_Dateiname        = trim((string)($_POST["DS_Dateiname"] ?? ""));
$strDS_Dateiendung      = strtolower(trim((string)($_POST["DS_Dateiendung"] ?? ""), " ."));
$strDS_Copyright        = (string)($_POST["DS_Copyright"] ?? "");
$strDS_Copyright_Link   = (string)($_POST["DS_Copyright_Link"] ?? "");
$strDS_Hashwert         = (string)($_POST["DS_Hashwert"] ?? "");
$DS_angelegt_durch      = (string)($_POST["Benutzer"] ?? "");
$DS_Anlagedatum         = date("Y-m-d H:i:s");

if ($intDS_ID <= 0) {
    Antwort(-4, "Es wurde keine gültige ID des Dokuments übergeben!");
}

// Datei prüfen: Upload vorhanden, Größe, erlaubter Typ, Inhalt passt zum Typ
$datei = $_FILES["uploadfile"] ?? null;
if (!is_array($datei) || ($datei["error"] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK || !is_uploaded_file($datei["tmp_name"])) {
    Antwort(-5, "Es wurde keine Datei empfangen (Fehlercode " . (int)($datei["error"] ?? UPLOAD_ERR_NO_FILE) . ")!");
}
if ($datei["size"] <= 0 || $datei["size"] > MUNUS_DOKUMENT_MAX_BYTES) {
    Antwort(-6, "Die Datei ist leer oder größer als 16 MB!");
}
if (!isset(MUNUS_DOKUMENT_TYPEN[$strDS_Dateiendung])) {
    Antwort(-7, "Dateityp nicht erlaubt (erlaubt: " . implode(", ", array_keys(MUNUS_DOKUMENT_TYPEN)) . ")!");
}
$inhalt = file_get_contents($datei["tmp_name"]);
if (function_exists("finfo_open")) {
    $finfo = finfo_open(FILEINFO_MIME_TYPE);
    $erkannt = finfo_buffer($finfo, $inhalt);
    if ($erkannt !== MUNUS_DOKUMENT_TYPEN[$strDS_Dateiendung]) {
        Antwort(-8, "Der Inhalt der Datei passt nicht zur Dateiendung ." . $strDS_Dateiendung . " (erkannt: " . $erkannt . ")!");
    }
}
// Dateiname nur zur Anzeige: Pfadangaben und Steuerzeichen entfernen
$strDS_Dateiname = preg_replace('/[\x00-\x1F\/\\\\:*?"<>|]/u', '_', basename(str_replace("\\", "/", $strDS_Dateiname)));
if ($strDS_Dateiname === "") {
    $strDS_Dateiname = "Dokument";
}

Conn();

// Ist genau dieses Dokument (gleiche ID, gleicher Hashwert) schon vorhanden?
if (db_anzahl("Dokumentenspeicher", "DS_ID = ? AND DS_Hashwert = ?", array($intDS_ID, $strDS_Hashwert)) > 0) {
    Antwort(2, "Die hochzuladende Datei ist bereits vorhanden");
}

// Bereits vorhandene Versionen des Dokuments löschen und neue Fassung speichern
$Conn->beginTransaction();
db_abfrage("DELETE FROM Dokumentenspeicher WHERE DS_ID = ?", array($intDS_ID));

$stmt = $Conn->prepare("INSERT INTO Dokumentenspeicher (DS_ID, VER_ID, FZ_ID, FZ_Versand, PersFZ_ID, DS_Verwendungszweck,
                            DS_Zielgruppe, DS_Dokument, DS_Dateiname, DS_Dateiendung, DS_Copyright, DS_Copyright_Link,
                            DS_Hashwert, DS_Anlagedatum, DS_Letzte_Aenderung, DS_angelegt_durch)
                        VALUES (:DS_ID, :VER_ID, :FZ_ID, :FZ_Versand, :PersFZ_ID, :DS_Verwendungszweck,
                            :DS_Zielgruppe, :DS_Dokument, :DS_Dateiname, :DS_Dateiendung, :DS_Copyright, :DS_Copyright_Link,
                            :DS_Hashwert, :DS_Anlagedatum, :DS_Letzte_Aenderung, :DS_angelegt_durch)");
$stmt->bindValue(":DS_ID", $intDS_ID, PDO::PARAM_INT);
$stmt->bindValue(":VER_ID", $intVER_ID, PDO::PARAM_INT);
$stmt->bindValue(":FZ_ID", $intFZ_ID, PDO::PARAM_INT);
$stmt->bindValue(":FZ_Versand", $bFZ_Versand, PDO::PARAM_INT);
$stmt->bindValue(":PersFZ_ID", $intPersFZ_ID, PDO::PARAM_INT);
$stmt->bindValue(":DS_Verwendungszweck", $intDS_Verwendungszweck, PDO::PARAM_INT);
$stmt->bindValue(":DS_Zielgruppe", $intDS_Zielgruppe, PDO::PARAM_INT);
$stmt->bindValue(":DS_Dokument", $inhalt, PDO::PARAM_LOB);
$stmt->bindValue(":DS_Dateiname", $strDS_Dateiname);
$stmt->bindValue(":DS_Dateiendung", $strDS_Dateiendung);
$stmt->bindValue(":DS_Copyright", $strDS_Copyright);
$stmt->bindValue(":DS_Copyright_Link", $strDS_Copyright_Link);
$stmt->bindValue(":DS_Hashwert", $strDS_Hashwert);
$stmt->bindValue(":DS_Anlagedatum", $DS_Anlagedatum);
$stmt->bindValue(":DS_Letzte_Aenderung", $DS_Anlagedatum);
$stmt->bindValue(":DS_angelegt_durch", $DS_angelegt_durch);

try {
    $stmt->execute();
    $ID = (int)$Conn->lastInsertId();
    $Conn->commit();
} catch (Throwable $e) {
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    $Conn->rollBack();
    error_log("munus: Dokument " . $intDS_ID . " konnte nicht gespeichert werden: " . $e->getMessage());
    Antwort(-3, "Fehler beim Hochladen und Speichern des Dokuments!");
}

Antwort(1, "Das hochgeladene Dokument wurde erfolgreich unter der ID-Nr. $ID gespeichert!", $ID);

<?php
/*****************************************************************************
 * Öffentliche Auslieferung von Dokumenten aus dem Dokumentenspeicher
 *
 * Aufruf: dokument.php?id=DS_ID
 * Ausgeliefert werden nur Dokumente, die zur Veröffentlichung bestimmt sind
 * (Titelbild, weitere Bilder, Flyer). Alle anderen Dokumente bleiben intern.
 *****************************************************************************/

require_once __DIR__ . "/init.inc.php";

/** Verwendungszwecke, die öffentlich abrufbar sind: 310 Titelbild, 311 weiteres Bild, 320 Flyer */
const MUNUS_OEFFENTLICHE_DOKUMENTE = array(310, 311, 320);

const MUNUS_DOKUMENT_MIME = array(
    "pdf"  => "application/pdf",
    "jpg"  => "image/jpeg",
    "jpeg" => "image/jpeg",
    "png"  => "image/png",
    "gif"  => "image/gif",
    "webp" => "image/webp",
);

$id = Eingabe_Zahl($_GET["id"] ?? "");
if ($id <= 0) {
    Fehlerseite("Es wurde kein gültiges Dokument angegeben.", 400);
}

$platzhalter = implode(",", array_fill(0, count(MUNUS_OEFFENTLICHE_DOKUMENTE), "?"));
$stmt = db_abfrage("SELECT DS_Dokument, DS_Dateiname, DS_Dateiendung, DS_Letzte_Aenderung FROM Dokumentenspeicher
                    WHERE DS_ID = ? AND DS_Verwendungszweck IN (" . $platzhalter . ")
                    ORDER BY DS_ID_intern DESC LIMIT 1",
                   array_merge(array($id), MUNUS_OEFFENTLICHE_DOKUMENTE));
$zeile = $stmt->fetch();
$endung = strtolower((string)($zeile["DS_Dateiendung"] ?? ""));
if (!$zeile || !isset(MUNUS_DOKUMENT_MIME[$endung]) || (string)$zeile["DS_Dokument"] === "") {
    Fehlerseite("Das Dokument wurde nicht gefunden.", 404);
}

$dateiname = $zeile["DS_Dateiname"] . "." . $endung;
$ascii     = preg_replace('/[^A-Za-z0-9._-]/u', '_', strtr($dateiname, array("ä" => "ae", "ö" => "oe", "ü" => "ue", "Ä" => "Ae", "Ö" => "Oe", "Ü" => "Ue", "ß" => "ss")));

header("Content-Type: " . MUNUS_DOKUMENT_MIME[$endung]);
header("Content-Length: " . strlen($zeile["DS_Dokument"]));
header("Content-Disposition: inline; filename=\"" . $ascii . "\"; filename*=UTF-8''" . rawurlencode($dateiname));
header("X-Content-Type-Options: nosniff");
header("Content-Security-Policy: default-src 'none'; img-src 'self'; style-src 'unsafe-inline'; sandbox");
header("Cache-Control: public, max-age=3600");
if (!empty($zeile["DS_Letzte_Aenderung"])) {
    header("Last-Modified: " . gmdate("D, d M Y H:i:s", strtotime($zeile["DS_Letzte_Aenderung"])) . " GMT");
}
echo $zeile["DS_Dokument"];

<?php
/*****************************************************************************
 * Schnittstelle für die Verwaltung: Verbindungstest
 *
 * Aufruf: GET, signiert (zugang.inc.php). Ändert nichts.
 * Antwort: XML mit Rueckmeldung (1 = Zugang gültig, -1 = abgelehnt), der
 * Serverzeit und der Zahl der hinterlegten Freizeiten und Katalogwerte. Die
 * Serverzeit steht auch in der Ablehnung: So erkennt die Verwaltung, ob die
 * Uhren zu weit auseinanderliegen.
 *****************************************************************************/

require_once __DIR__ . "/init.inc.php";

header("Content-Type: text/xml; charset=utf-8");

$gueltig = Zugang_gueltig($VER_HMAC_Schluessel);

$xml = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<Verbindungstest>\n";
$xml .= "\t<Rueckmeldung>" . ($gueltig ? 1 : -1) . "</Rueckmeldung>\n";
$xml .= "\t<Serverzeit>" . time() . "</Serverzeit>\n";

if ($gueltig) {
    Conn();
    $xml .= "\t<Rueckmeldung_Klartext>Die Verbindung zur Onlinekomponente funktioniert.</Rueckmeldung_Klartext>\n";
    $xml .= "\t<Freizeiten>" . (int)db_abfrage("SELECT COUNT(*) FROM Freizeiten")->fetchColumn() . "</Freizeiten>\n";
    $xml .= "\t<Katalogwerte>" . (int)db_abfrage("SELECT COUNT(*) FROM Katalogwerte")->fetchColumn() . "</Katalogwerte>\n";
    $xml .= "\t<PHP>" . XML_Text(PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION) . "</PHP>\n";
    DisConn();
} else {
    $xml .= "\t<Rueckmeldung_Klartext>Der Zugang wurde abgelehnt.</Rueckmeldung_Klartext>\n";
}

echo $xml . "</Verbindungstest>\n";

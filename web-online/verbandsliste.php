<?php
/*****************************************************************************
 * Öffentliche Verbandsliste für die App „Munus Freizeitanmeldung“ (JSON)
 *
 * Nur auf der zentralen Onlinekomponente ($VER_Verbandsliste_zentral = true).
 * Die Liste kommt aus der Zentraldatei (verbandsliste_insert.php) und nennt je
 * Verband die Adresse seiner Freizeitliste.
 *
 * Format: docs/app.md, Abschnitt „Verbandsliste“.
 *****************************************************************************/

require_once __DIR__ . "/init.inc.php";

const VERBANDSLISTE_VERSION = 1;

if ($VER_Verbandsliste_zentral !== true) {
    JSON_Ausgabe(array("fehler" => "Diese Onlinekomponente führt keine Verbandsliste."), 404);
}

$verbaende = array();
foreach (db_abfrage("SELECT * FROM Verbandsliste ORDER BY VER_Sortierung, VER_Name") as $ver) {
    $url = Adresse_pruefen($ver['VER_Online_URL']);
    if ($url === "") {
        continue;
    }
    $verbaende[] = array(
        "id"            => (int)$ver['VER_ID'],
        "name"          => (string)$ver['VER_Name'],
        "kuerzel"       => (string)$ver['VER_Kuerzel'] !== "" ? (string)$ver['VER_Kuerzel'] : null,
        "art"           => (string)$ver['VER_Art'] !== "" ? (string)$ver['VER_Art'] : null,
        "webseite"      => (string)$ver['VER_Webseite'] !== "" ? (string)$ver['VER_Webseite'] : null,
        "freizeitliste" => $url . "/freizeitliste.php",
    );
}

JSON_Ausgabe(array(
    "format"    => "munus-verbandsliste",
    "version"   => VERBANDSLISTE_VERSION,
    "stand"     => date("c"),
    "verbaende" => $verbaende,
));

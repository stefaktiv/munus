<?php
/*****************************************************************************
 * Öffentliche Freizeitliste für die App „Munus Freizeitanmeldung“ (JSON)
 *
 * Enthält nur Angaben, die auch im öffentlichen Anmeldeformular stehen, und
 * braucht deshalb keinen Zugangscode. Aufgeführt werden Freizeiten, die
 *   - online gestellt sind (Profil nicht „Nur Offline“),
 *   - noch nicht begonnen haben und
 *   - eine Einzelanmeldung oder eine Mitarbeiteranmeldung (Code) erlauben.
 *
 * Format: docs/app.md, Abschnitt „Freizeitliste“.
 *****************************************************************************/

require_once __DIR__ . "/init.inc.php";

const FREIZEITLISTE_VERSION = 1;
const PROFIL_NUR_OFFLINE    = 10;   // Katalog 27 „Freizeit - Profil“

/** Zahl oder null */
function Zahl_oder_null($wert): ?int
{
    $wert = trim((string)$wert);
    return preg_match('/^\d{1,3}$/', $wert) ? (int)$wert : null;
}

/** Text oder null (leere Texte entfallen) */
function Text_oder_null($wert): ?string
{
    $wert = trim((string)$wert);
    return $wert === "" ? null : $wert;
}

Conn();

// Klartexte für Art (Katalog 2) und Status (Katalog 25) einmal laden
$katalog = array(2 => array(), 25 => array());
foreach (db_abfrage("SELECT Kat_Schluessel, Kat_Wert, Kat_Klartext FROM Katalogwerte WHERE Kat_Schluessel IN (2, 25)") as $kat) {
    $katalog[(int)$kat['Kat_Schluessel']][(int)$kat['Kat_Wert']] = (string)$kat['Kat_Klartext'];
}

$stmt = db_abfrage(
    "SELECT * FROM Freizeiten
      WHERE FZ_Profil <> ?
        AND FZ_Beginn IS NOT NULL AND FZ_Beginn >= CURDATE()
        AND (FZ_online_Einzelanmeldung <> 0 OR FZ_online_MA_Code <> '')
      ORDER BY FZ_Beginn, FZ_Titel",
    array(PROFIL_NUR_OFFLINE));

$basis = rtrim((string)$VER_Webseite_Anmeldung, "/");
$freizeiten = array();

foreach ($stmt as $fz) {
    $art    = (int)$fz['FZ_Art'];
    $status = (int)($fz['FZ_Status'] ?? 0);

    $eintrag = array(
        "id"              => (int)$fz['FZ_ID'],
        "titel"           => (string)$fz['FZ_Titel'],
        "untertitel"      => Text_oder_null($fz['FZ_Titel_Zusatz'] ?? ""),
        "art"             => array("wert" => $art, "text" => $katalog[2][$art] ?? null),
        "zusatzangaben"   => in_array($art, $VER_App_Zusatzangaben_Arten, true),
        "ort"             => Text_oder_null($fz['FZ_Ort']),
        "land"            => Text_oder_null($fz['FZ_Land']),
        "abfahrtsort"     => Text_oder_null($fz['FZ_Abfahrtsort']),
        "beginn"          => (string)$fz['FZ_Beginn'],
        "ende"            => Text_oder_null($fz['FZ_Ende']),
        "alter_min"       => Zahl_oder_null($fz['FZ_Alter_min']) ?: null,
        "alter_max"       => Zahl_oder_null($fz['FZ_Alter_max']),
        "preis"           => round((float)$fz['FZ_Preis'], 2),
        "preis_info"      => Text_oder_null($fz['FZ_Preis_Info'] ?? ""),
        "fruehbucher"     => ((int)$fz['FZ_Fruehbucherrabatt'] !== 0 && !empty($fz['FZ_Fruehbucherrabatt_Datum'])
                                && (string)$fz['FZ_Fruehbucherrabatt_Datum'] >= date("Y-m-d"))
                             ? array("preis" => round((float)$fz['FZ_Fruehbucherrabatt_Preis'], 2),
                                     "bis"   => (string)$fz['FZ_Fruehbucherrabatt_Datum'])
                             : null,
        "anmeldeschluss"  => !empty($fz['FZ_Anmeldeschluss'])
                             ? date("c", strtotime((string)$fz['FZ_Anmeldeschluss'])) : null,
        "status"          => $status > 0 ? array("wert" => $status, "text" => $katalog[25][$status] ?? null) : null,
        "leitung"         => Text_oder_null($fz['FZ_Leitung']),
        "beschreibung"    => Text_oder_null($fz['FZ_Beschreibung'] ?? ""),
        "leistungen"      => Text_oder_null($fz['FZ_Leistungen'] ?? ""),
        "leistungen_extern" => Text_oder_null($fz['FZ_Leistungen_extern'] ?? ""),
        "teilnehmeranmeldung"  => (int)$fz['FZ_online_Einzelanmeldung'] !== 0,
        "mitarbeiteranmeldung" => (string)$fz['FZ_online_MA_Code'] !== "",
        "anmeldung"       => $basis . "/formular.php?fz=" . (int)$fz['FZ_ID'],
    );

    // Anmeldung über eine fremde Seite: Die App öffnet sie ohne Daten des Teilnehmers.
    $extern = Adresse_pruefen($fz['FZ_online_URL_extern'] ?? "");
    if ($extern !== "") {
        $eintrag["anmeldung_extern"] = $extern;
    }
    $freizeiten[] = $eintrag;
}

JSON_Ausgabe(array(
    "format"  => "munus-freizeitliste",
    "version" => FREIZEITLISTE_VERSION,
    "stand"   => date("c"),
    "verband" => array(
        "id"            => (int)$VER_ID,
        "name"          => (string)$VER_lang,
        "name_kurz"     => (string)$VER_mittel,
        "kuerzel"       => (string)$VER_kurz,
        "strasse"       => (string)$VER_Strasse,
        "plz"           => (string)$VER_PLZ,
        "ort"           => (string)$VER_Ort,
        "telefon"       => Text_oder_null($VER_Telefon),
        "email"         => Text_oder_null($VER_Email),
        "webseite"      => Text_oder_null($VER_Webseite),
        "datenschutz"   => Text_oder_null($VER_Datenschutzerklaerung),
        "reisebedingungen" => Text_oder_null($VER_Reisebedingungen),
        "religionsabfrage" => (int)$VER_Religionsabfrage === 1,
    ),
    // Auswahl „Religion / Gemeinde“ wie im Anmeldeformular (ohne Trennlinien)
    "religionen" => (int)$VER_Religionsabfrage === 1 ? array_values(array_filter(Religionsliste(), "strlen")) : array(),
    "freizeiten" => $freizeiten,
));

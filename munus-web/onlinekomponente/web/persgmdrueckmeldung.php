<?php
/*****************************************************************************
 * Rückmeldung von Gemeindemitarbeitern über den Link aus der Abfragemail
 *
 * Aufruf: persgmdrueckmeldung.php?ha=ZUGANGSCODE&pgid=..&pid=..&gid=..&rm=1|2|3
 *   rm = 1: Angaben sind aktuell
 *   rm = 2: Angaben ändern (Formular, gespeichert von persgmdaendern.php)
 *   rm = 3: Mitarbeit besteht nicht mehr
 *****************************************************************************/

header('Content-Type: text/html; charset=UTF-8');
require_once __DIR__ . "/init.inc.php";
require_once __DIR__ . "/persgmd.inc.php";

echo Funktion_Header("Mitarbeit in einer Gemeinde - Abfrage des aktuellen Standes");

$zc         = trim((string)($_GET["ha"] ?? ""));
$persgmd_id = Eingabe_Zahl($_GET["pgid"] ?? "");
$pers_id    = Eingabe_Zahl($_GET["pid"] ?? "");
$gmd_id     = Eingabe_Zahl($_GET["gid"] ?? "");
$rm         = Eingabe_Zahl($_GET["rm"] ?? "");
$ip         = (string)($_SERVER["REMOTE_ADDR"] ?? "");
$heute      = date("Y-m-d");

if (!in_array($rm, array(1, 2, 3), true)) {
    PersGmd_Abbruch("Fehler", "Im Link fehlt die Auswahl (aktuell, ändern oder nicht mehr aktuell).");
}

Conn();
$gm = PersGmd_laden($zc, $persgmd_id, $pers_id, $gmd_id);
$name   = trim($gm["Pers_Vorname"] . " " . $gm["Pers_Nachname"]);
$anrede = PersGmd_Anrede($gm["Pers_Geschlecht"]);

// Status speichern (nur noch nicht übernommene Datensätze)
if ($rm === 3) {
    db_abfrage("UPDATE Gemeindemitarbeiter SET GM_Link_bestaetigt_am = ?, GM_Link_bestaetigt_IP = ?,
                       GM_Link_inaktuell_am = ?, GM_Link_inaktuell_IP = ?, GM_Status = 3
                WHERE GM_ID = ? AND GM_importiert = 0",
               array($heute, $ip, $heute, $ip, $gm["GM_ID"]));
} else {
    db_abfrage("UPDATE Gemeindemitarbeiter SET GM_Link_bestaetigt_am = ?, GM_Link_bestaetigt_IP = ?,
                       GM_Link_inaktuell_am = NULL, GM_Link_inaktuell_IP = '', GM_Status = ?
                WHERE GM_ID = ? AND GM_importiert = 0",
               array($heute, $ip, $rm, $gm["GM_ID"]));
}

echo "<p><b>Mitarbeit in einer Gemeinde - Rückmeldung von " . h($name) . "</b></p>";
echo "<p>" . h($anrede) . " " . h($name) . ",</p>";

// --- 1: Angaben sind aktuell ------------------------------------------------
if ($rm === 1) {
    $link = PersGmd_Link($gm, 2);
    echo "<p>vielen Dank für Deine Rückmeldung: Unsere Angaben zu Deiner Mitarbeit in der Gemeinde "
       . h($gm["Gmd_Name"]) . " sind <b>aktuell</b>.</p>";
    echo "<p>Falls sich Deine Erreichbarkeit oder Deine Aufgaben geändert haben, kannst Du sie hier ändern:<br>"
       . "<a href='" . h($link) . "'>Angaben ändern</a></p>";
    echo "<p>Viele Grüße<br>Dein Team von " . h($VER_mittel) . "</p>" . PersGmd_Sicherheitshinweis() . "</body></html>";
    exit;
}

// --- 3: Mitarbeit besteht nicht mehr ------------------------------------------
if ($rm === 3) {
    $link = PersGmd_Link($gm, 2);
    echo "<p>vielen Dank für Deine Rückmeldung: Du arbeitest in der Gemeinde " . h($gm["Gmd_Name"])
       . " <b>nicht mehr</b> in den bei uns gespeicherten Aufgaben mit. Wir stellen Deine Mitarbeit dort auf inaktuell. "
       . "Bis die Änderung in unserer Datenbank ankommt, können einige Tage vergehen.</p>";
    echo "<p>Weißt Du, wer Deine Aufgaben übernommen hat? Dann schreib uns gerne eine kurze E-Mail an "
       . "<a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>.</p>";
    echo "<p>Wenn Du inzwischen eine andere Aufgabe in Deiner Gemeinde hast, kannst Du das hier eintragen:<br>"
       . "<a href='" . h($link) . "'>Angaben ändern</a></p>";
    echo "<p>Viele Grüße<br>Dein Team von " . h($VER_mittel) . "</p>" . PersGmd_Sicherheitshinweis() . "</body></html>";
    exit;
}

// --- 2: Angaben ändern ---------------------------------------------------------
$aufgaben   = PersGmd_Aufgaben((int)$gm["PersGmd_ID"]);
$funktionen = $VER_Kat_PGMA_Funktion > 0 ? Funktion_Katalog($VER_Kat_PGMA_Funktion) : array();
$arten      = $VER_Kat_PGMA_Art > 0 ? Funktion_Katalog($VER_Kat_PGMA_Art) : array();
$religionen = Funktion_Katalog(11);
$geburtsdatum = (string)($gm["Pers_Geburtsdatum"] ?? "");
if (!defined('PERSGMD_NEU_MAX')) { define('PERSGMD_NEU_MAX', 10); }   // höchstens so viele neue Aufgaben je Rückmeldung
$landesvorwahlen = array("0049", "0041", "0043", "0044", "");

/** Zeile mit Beschriftung und Feldinhalt ($fest: Pflichtstern, nicht änderbar) */
function Zeile_Html(string $beschriftung, string $inhalt, bool $fest = false): string
{
    return "<tr><td class='gm_beschriftung'>" . ($fest ? "<span class='gm_pflicht'>* </span>" : "") . h($beschriftung)
         . ":</td><td class='gm_feld'>" . $inhalt . "</td></tr>\n";
}

/** Textfeld */
function Feld(string $name, $wert, int $laenge = 100, string $klasse = "", string $platzhalter = "", bool $fest = false): string
{
    return "<input type='text' name='" . h($name) . "' value='" . h($wert) . "' maxlength='" . $laenge . "'"
         . ($klasse !== "" ? " class='" . h($klasse) . "'" : "")
         . ($platzhalter !== "" ? " placeholder='" . h($platzhalter) . "'" : "")
         . ($fest ? " readonly" : "") . ">";
}

/** Eingabefeld als Tabellenzeile */
function Zeile(string $beschriftung, string $name, $wert, int $laenge = 100, bool $fest = false): string
{
    return Zeile_Html($beschriftung, Feld($name, $wert, $laenge, "", "", $fest), $fest);
}

/** Mehrere Felder nebeneinander in einer Zeile */
function Gruppe(string ...$teile): string
{
    return "<div class='gm_zeile'>" . implode("", $teile) . "</div>";
}

/** Rufnummer mit Auswahl der Landesvorwahl: Landesvorwahl (Vorwahl) Rufnummer */
function Rufnummer_Zeile(string $beschriftung, string $praefix, array $gm, array $landesvorwahlen): string
{
    $aktuell = (string)$gm[$praefix . "_Landesvorwahl"];
    $auswahl = "<select name='" . $praefix . "_Landesvorwahl' class='gm_lv'>";
    foreach ($landesvorwahlen as $lv) {
        $auswahl .= "<option value='" . h($lv) . "'" . ($lv === $aktuell ? " selected" : "") . ">" . h($lv) . "</option>";
    }
    $auswahl .= "</select>";
    return Zeile_Html($beschriftung, Gruppe(
        $auswahl,
        "<span>(</span>", Feld($praefix . "_Vorwahl", $gm[$praefix . "_Vorwahl"], 10, "gm_vw", "Vorwahl"), "<span>)</span>",
        Feld($praefix . "_Rufnummer", $gm[$praefix . "_Rufnummer"], 20, "gm_rest", "Rufnummer")
    ));
}

/** Auswahlliste aus einem Katalog ($leertext: Anzeige, solange nichts gewählt ist) */
function Katalog_Auswahl(string $name, array $katalog, $aktuell = 0, string $leertext = ""): string
{
    $html = "<select name='" . h($name) . "'><option value='0'>" . h($leertext) . "</option>";
    foreach ($katalog as $wert => $text) {
        $html .= "<option value='" . (int)$wert . "'" . ((int)$wert === (int)$aktuell ? " selected" : "") . ">" . h($text) . "</option>";
    }
    return $html . "</select>";
}

echo "<p>hier findest Du alle bei uns gespeicherten Angaben zu Deiner Mitarbeit in der Gemeinde " . h($gm["Gmd_Name"]) . ". "
   . "Die mit * markierten Grunddaten können hier nicht geändert werden.</p>";
echo "<p><b>Bitte gib nur Aufgaben an, in denen Du verbindlich und dauerhaft (verantwortlich) mitarbeitest.</b></p>";
echo "<p>Mit „Änderungen übernehmen“ speicherst Du Deine Angaben. Bis zur Übernahme in die Datenbank von "
   . h($VER_mittel) . " kannst Du sie über den Link aus der E-Mail erneut ändern.</p>";

echo "<form action='persgmdaendern.php' method='post' class='gm_formular'>\n";
echo "<input type='hidden' name='ha' value='" . h($gm["GM_Link_ZC"]) . "'>\n";
echo "<input type='hidden' name='pgid' value='" . (int)$gm["PersGmd_ID"] . "'>\n";

echo "<p><b>Persönliche Angaben</b></p><table>\n";
echo Zeile("Nachname", "Pers_Nachname", $gm["Pers_Nachname"], 100, true);
echo Zeile("Vorname", "Pers_Vorname", $gm["Pers_Vorname"], 100, true);
echo Zeile("Geburtsname", "Pers_Geburtsname", $gm["Pers_Geburtsname"]);
echo Zeile("Weitere Vornamen", "Pers_Vorname_Weitere", $gm["Pers_Vorname_Weitere"]);
if ($geburtsdatum === "") {
    echo Zeile_Html("Geburtsdatum", Gruppe(
        Feld("Pers_Geburtstag", "", 2, "gm_2", "TT"), "<span>.</span>",
        Feld("Pers_Geburtsmonat", "", 2, "gm_2", "MM"), "<span>.</span>",
        Feld("Pers_Geburtsjahr", "", 4, "gm_4", "JJJJ"), "<span class='gm_hinweis'>(TT.MM.JJJJ)</span>"
    ));
} else {
    echo Zeile("Geburtsdatum", "Geburtsdatum_Anzeige", date("d.m.Y", strtotime($geburtsdatum)), 10, true);
}
echo Zeile("Geburtsort", "Pers_Geburtsort", $gm["Pers_Geburtsort"]);
echo Zeile("Geschlecht", "Geschlecht_Anzeige", Funktion_Kat_Klartext($Conn, 23, $gm["Pers_Geschlecht"]), 50, true);
echo Zeile_Html("Religion / Gemeinde", Katalog_Auswahl("Pers_Religion", $religionen, $gm["Pers_Religion"]));
echo "</table>\n";

echo "<p><b>Anschrift und Erreichbarkeit</b></p><table>\n";
echo Zeile("Straße", "Adr_Strasse", $gm["Adr_Strasse"], 150);
echo Zeile_Html("Hausnummer, Buchstabe", Gruppe(
    Feld("Adr_Nr_von", (int)$gm["Adr_Nr_von"] > 0 ? $gm["Adr_Nr_von"] : "", 6, "gm_nr"),
    Feld("Adr_Buchstabe", $gm["Adr_Buchstabe"], 10, "gm_bs")
));
echo Zeile_Html("PLZ, Ort", Gruppe(
    Feld("Adr_PLZ", $gm["Adr_PLZ"], 10, "gm_plz"),
    Feld("Adr_Ort", $gm["Adr_Ort"], 100, "gm_rest")
));
echo Zeile("Adresszusatz", "Adr_Zusatz", $gm["Adr_Zusatz"], 150);
echo Zeile("E-Mail-Adresse", "Email_Adresse", $gm["Email_Adresse"], 255);
echo Rufnummer_Zeile("Telefon", "Tel", $gm, $landesvorwahlen);
echo Rufnummer_Zeile("Handy", "Handy", $gm, $landesvorwahlen);
echo Rufnummer_Zeile("Fax", "Fax", $gm, $landesvorwahlen);
echo "<tr><td class='gm_beschriftung'></td><td class='gm_feld gm_hinweis'>jeweils: Landesvorwahl (Ortsvorwahl) Rufnummer, Deutschland = 0049</td></tr>\n";
echo "</table>\n";

echo "<p><b>Gemeinde und Mitarbeit</b></p><table>\n";
echo Zeile("Gemeinde", "Gmd_Name_Anzeige", $gm["Gmd_Name"], 150, true);
echo Zeile("Ort der Gemeinde", "Gmd_Ort_Anzeige", $gm["Gmd_Ort"], 100, true);
echo Zeile("Konfession", "Gmd_Konfession_Anzeige", $gm["Gmd_Konfession"], 150, true);
echo "</table>\n";

if (count($aufgaben) > 0) {
    echo "<p>Bei uns gespeicherte Aufgaben - bitte das Häkchen entfernen, wenn Du eine Aufgabe nicht mehr hast:</p><table>\n";
    foreach ($aufgaben as $aufgabe) {
        echo "<tr><td><label class='gm_zeile'><input type='checkbox' name='aufgabe_behalten[]' value='"
           . (int)$aufgabe["PGMA_ID_online"] . "' checked>" . h(PersGmd_Aufgabe_Text($aufgabe)) . "</label></td></tr>\n";
    }
    echo "</table>\n";
}

// Neue Aufgaben: einzeln über "+ Neue Aufgabe hinzufügen" (höchstens PERSGMD_NEU_MAX). Die Zeile kommt aus
// der Vorlage <template>; ohne JavaScript steht stattdessen eine feste Leerzeile im Formular.
$aufgabe_zeile = function (bool $entfernen) use ($funktionen, $arten): string {
    $auswahl = "";
    if (count($funktionen) > 0) {
        $auswahl .= Katalog_Auswahl("neu_funktion[]", $funktionen, 0, "– Aufgabe wählen –");
    }
    if (count($arten) > 0) {
        $auswahl .= Katalog_Auswahl("neu_art[]", $arten, 0, "– Art wählen –");
    }
    return "<tr class='gm_neue_aufgabe'><td>"
         . ($auswahl !== "" ? Gruppe($auswahl) : "")
         . "<div class='gm_ergaenzung gm_zeile'>"
         . Feld("neu_freitext[]", "", 100, "gm_rest", count($funktionen) > 0 ? "Ergänzung" : "Aufgabe")
         . ($entfernen ? "<button type='button' class='gm_entfernen' title='Diese Aufgabe wieder entfernen'>entfernen</button>" : "")
         . "</div></td></tr>\n";
};
echo "<p>Neue Aufgaben:</p>\n";
echo "<table class='gm_aufgabe' id='gm_neue_aufgaben'></table>\n";
echo "<noscript><table class='gm_aufgabe'>" . $aufgabe_zeile(false) . "</table></noscript>\n";
echo "<template id='gm_vorlage_aufgabe'>" . $aufgabe_zeile(true) . "</template>\n";
echo "<p><button type='button' id='gm_aufgabe_neu' class='gm_neu' style='display:none'>+ Neue Aufgabe hinzufügen</button></p>\n";
echo "<script>
(function () {
    var MAX = " . PERSGMD_NEU_MAX . ";
    var tabelle = document.getElementById('gm_neue_aufgaben');
    var vorlage = document.getElementById('gm_vorlage_aufgabe');
    var knopf = document.getElementById('gm_aufgabe_neu');
    if (!tabelle || !vorlage || !knopf || !('content' in vorlage)) { return; }
    knopf.style.display = '';
    function anzahl() { return tabelle.querySelectorAll('tr.gm_neue_aufgabe').length; }
    function pruefen() {
        knopf.disabled = anzahl() >= MAX;
        knopf.title = knopf.disabled ? 'Höchstens ' + MAX + ' neue Aufgaben je Rückmeldung' : '';
    }
    knopf.addEventListener('click', function () {
        if (anzahl() >= MAX) { return; }
        tabelle.appendChild(document.importNode(vorlage.content, true));
        var zeilen = tabelle.querySelectorAll('tr.gm_neue_aufgabe');
        var erstes = zeilen[zeilen.length - 1].querySelector('select, input');
        if (erstes) { erstes.focus(); }
        pruefen();
    });
    tabelle.addEventListener('click', function (e) {
        if (e.target.classList.contains('gm_entfernen')) {
            e.target.closest('tr').remove();
            pruefen();
        }
    });
})();
</script>\n";

echo "<p>* Diese Angaben können hier nicht geändert werden.</p>";
echo "<p><input type='submit' name='submit' value='Änderungen übernehmen'></p>";
echo "</form>\n";
echo PersGmd_Sicherheitshinweis();
echo "</body></html>";

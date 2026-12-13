<?php
/*****************************************************************************
 * Geänderte Angaben von Gemeindemitarbeitern speichern
 * (Formular aus persgmdrueckmeldung.php mit rm=2)
 *
 * - Personendaten werden in Gemeindemitarbeiter aktualisiert (GM_Status = 2).
 * - Nicht mehr angehakte Aufgaben werden in PersGmd_Mitarbeiter als inaktuell
 *   markiert (PGMA_inaktuell = -1, PGMA_Ende = heute). Online angelegte, noch
 *   nicht übernommene Aufgaben werden stattdessen gelöscht.
 * - Neue Aufgaben werden als neue Zeilen mit PGMA_ID = 0 angelegt.
 * Access holt alles über persgmdexport.php ab.
 *****************************************************************************/

header('Content-Type: text/html; charset=UTF-8');
require_once __DIR__ . "/init.inc.php";
require_once __DIR__ . "/persgmd.inc.php";

echo Funktion_Header("Mitarbeit in einer Gemeinde - Änderung speichern");

Conn();
$gm = PersGmd_laden(trim((string)($_POST["ha"] ?? "")), Eingabe_Zahl($_POST["pgid"] ?? ""));
$persgmd_id = (int)$gm["PersGmd_ID"];
$heute      = date("Y-m-d");

// --- Eingaben übernehmen --------------------------------------------------
$feld = function (string $name): string {
    return trim((string)($_POST[$name] ?? ""));
};
$Pers_Geburtsname     = $feld("Pers_Geburtsname");
$Pers_Vorname_Weitere = $feld("Pers_Vorname_Weitere");
$Pers_Geburtsort      = $feld("Pers_Geburtsort");
$Pers_Religion        = Eingabe_Zahl($_POST["Pers_Religion"] ?? "");
$Adr_Strasse          = $feld("Adr_Strasse");
$Adr_Nr_von           = $feld("Adr_Nr_von");
$Adr_Buchstabe        = $feld("Adr_Buchstabe");
$Adr_PLZ              = $feld("Adr_PLZ");
$Adr_Ort              = $feld("Adr_Ort");
$Adr_Zusatz           = $feld("Adr_Zusatz");
$Email_Adresse        = $feld("Email_Adresse");
$Tel_Landesvorwahl    = $feld("Tel_Landesvorwahl");
$Tel_Vorwahl          = $feld("Tel_Vorwahl");
$Tel_Rufnummer        = $feld("Tel_Rufnummer");
$Handy_Landesvorwahl  = $feld("Handy_Landesvorwahl");
$Handy_Vorwahl        = $feld("Handy_Vorwahl");
$Handy_Rufnummer      = $feld("Handy_Rufnummer");
$Fax_Landesvorwahl    = $feld("Fax_Landesvorwahl");
$Fax_Vorwahl          = $feld("Fax_Vorwahl");
$Fax_Rufnummer        = $feld("Fax_Rufnummer");

// Das Geburtsdatum kann nur ergänzt werden, wenn noch keines gespeichert ist
$Pers_Geburtsdatum = $gm["Pers_Geburtsdatum"];
$tag = $feld("Pers_Geburtstag"); $monat = $feld("Pers_Geburtsmonat"); $jahr = $feld("Pers_Geburtsjahr");

// Aufgaben: welche bestehenden bleiben, welche kommen neu dazu
$aufgaben = PersGmd_Aufgaben($persgmd_id);
$behalten = array_map("intval", (array)($_POST["aufgabe_behalten"] ?? array()));
$funktionen = $VER_Kat_PGMA_Funktion > 0 ? Funktion_Katalog($VER_Kat_PGMA_Funktion) : array();
$arten      = $VER_Kat_PGMA_Art > 0 ? Funktion_Katalog($VER_Kat_PGMA_Art) : array();
// Neue Aufgaben kommen als Listen neu_funktion[], neu_art[], neu_freitext[] (je Zeile ein Eintrag,
// höchstens 10; Zeilen werden im Formular mit "+ Neue Aufgabe hinzufügen" angelegt)
$liste = function (string $name): array {
    $werte = $_POST[$name] ?? array();
    return is_array($werte) ? array_values(array_map(function ($w) { return is_scalar($w) ? trim((string)$w) : ""; }, $werte)) : array();
};
$neu_funktion = $liste("neu_funktion");
$neu_art      = $liste("neu_art");
$neu_freitext = $liste("neu_freitext");
$neu = array();
for ($i = 0; $i < min(10, max(count($neu_funktion), count($neu_freitext))); $i++) {
    $funktion = Eingabe_Zahl($neu_funktion[$i] ?? "");
    $art      = Eingabe_Zahl($neu_art[$i] ?? "");
    $freitext = $neu_freitext[$i] ?? "";
    if (!isset($funktionen[$funktion])) { $funktion = 0; }   // nur Werte aus dem Katalog
    if (!isset($arten[$art]))           { $art = 0; }
    if ($funktion > 0 || $freitext !== "") {
        $neu[] = array("PGMA_Art" => $art, "PGMA_Funktion" => $funktion, "PGMA_Funktion_Freitext" => $freitext,
                       "PGMA_ID" => 0, "PGMA_ID_online" => 0);
    }
}

// --- Prüfen ---------------------------------------------------------------
$fehler = false;
$fehlermeldung = "";
$bleiben = array_filter($aufgaben, function ($a) use ($behalten) { return in_array((int)$a["PGMA_ID_online"], $behalten, true); });
if (count($bleiben) + count($neu) === 0) {
    Pruefung_Fehler("Bitte gib mindestens eine Aufgabe an, in der Du mitarbeitest. "
                  . "Wenn Du in der Gemeinde nicht mehr mitarbeitest, nutze bitte den Link „nicht mehr aktuell“ aus der E-Mail.");
}
foreach ($neu as $aufgabe) {
    Pruefung_Text($aufgabe["PGMA_Funktion_Freitext"], false, "neue Aufgabe");
}
Pruefung_Text($Pers_Geburtsname, false, "Geburtsname");
Pruefung_Text($Pers_Vorname_Weitere, false, "Weitere Vornamen");
Pruefung_Text($Pers_Geburtsort, false, "Geburtsort");
Pruefung_Text($Adr_Strasse, true, "die Straße");
Pruefung_Ziffern($Adr_Nr_von, true, "die Hausnummer");
Pruefung_Text($Adr_Buchstabe, false, "Buchstabe der Hausnummer");
Pruefung_Text($Adr_PLZ, true, "die Postleitzahl");
Pruefung_Text($Adr_Ort, true, "den Ort");
Pruefung_Text($Adr_Zusatz, false, "Adresszusatz");
Pruefung_Emailadresse($Email_Adresse, true);
Pruefung_Rufnummer($Tel_Vorwahl, $Tel_Rufnummer, "Telefonnummer", "Tel_Landesvorwahl");
Pruefung_Rufnummer($Handy_Vorwahl, $Handy_Rufnummer, "Handynummer", "Handy_Landesvorwahl");
Pruefung_Rufnummer($Fax_Vorwahl, $Fax_Rufnummer, "Faxnummer", "Fax_Landesvorwahl");
if (empty($Pers_Geburtsdatum) && ($tag . $monat . $jahr) !== "") {
    $Pers_Geburtsdatum = Eingabe_Datum($tag . "." . $monat . "." . $jahr);
    if ($Pers_Geburtsdatum === null || (int)$jahr < (int)date("Y") - 120 || $Pers_Geburtsdatum > $heute) {
        Pruefung_Fehler("Das Geburtsdatum ist ungültig (eingegeben wurde: " . h($tag . "." . $monat . "." . $jahr) . ").");
    }
}

if ($fehler) {
    echo "<p class='error_p'><b>Fehler bei der Eingabe:</b></p>" . $fehlermeldung;
    echo "<p><input type='button' value='Zurück' onclick='history.back();'></p></body></html>";
    exit;
}

$Adr_Strasse = Funktion_Straße_bereinigen($Adr_Strasse);
$Email_Adresse = ohneHeader($Email_Adresse);

// --- Speichern ------------------------------------------------------------
$Conn->beginTransaction();
db_abfrage("UPDATE Gemeindemitarbeiter SET Pers_Geburtsname = ?, Pers_Vorname_Weitere = ?, Pers_Geburtsdatum = ?,
                   Pers_Geburtsort = ?, Pers_Religion = ?, Adr_Strasse = ?, Adr_Nr_von = ?, Adr_Buchstabe = ?,
                   Adr_PLZ = ?, Adr_Ort = ?, Adr_Zusatz = ?, Email_Adresse = ?,
                   Tel_Landesvorwahl = ?, Tel_Vorwahl = ?, Tel_Rufnummer = ?,
                   Handy_Landesvorwahl = ?, Handy_Vorwahl = ?, Handy_Rufnummer = ?,
                   Fax_Landesvorwahl = ?, Fax_Vorwahl = ?, Fax_Rufnummer = ?,
                   GM_Status = 2, GM_Link_bestaetigt_am = ?, GM_Link_bestaetigt_IP = ?
            WHERE GM_ID = ? AND GM_importiert = 0",
           array($Pers_Geburtsname, $Pers_Vorname_Weitere, $Pers_Geburtsdatum ?: null,
                 $Pers_Geburtsort, $Pers_Religion, $Adr_Strasse, (int)$Adr_Nr_von, $Adr_Buchstabe,
                 $Adr_PLZ, $Adr_Ort, $Adr_Zusatz, $Email_Adresse,
                 $Tel_Landesvorwahl, $Tel_Vorwahl, $Tel_Rufnummer,
                 $Handy_Landesvorwahl, $Handy_Vorwahl, $Handy_Rufnummer,
                 $Fax_Landesvorwahl, $Fax_Vorwahl, $Fax_Rufnummer,
                 $heute, (string)($_SERVER["REMOTE_ADDR"] ?? ""), $gm["GM_ID"]));

foreach ($aufgaben as $aufgabe) {
    if (in_array((int)$aufgabe["PGMA_ID_online"], $behalten, true)) {
        continue;
    }
    if ((int)$aufgabe["PGMA_ID"] === 0) {
        // online angelegt und noch nicht in Access: einfach wieder entfernen
        db_abfrage("DELETE FROM PersGmd_Mitarbeiter WHERE PGMA_ID_online = ?", array($aufgabe["PGMA_ID_online"]));
    } else {
        db_abfrage("UPDATE PersGmd_Mitarbeiter SET PGMA_inaktuell = -1, PGMA_Ende = ? WHERE PGMA_ID_online = ?",
                   array($heute, $aufgabe["PGMA_ID_online"]));
    }
}
foreach ($neu as $aufgabe) {
    db_abfrage("INSERT INTO PersGmd_Mitarbeiter (PGMA_ID, PersGmd_ID, PGMA_Art, PGMA_Funktion, PGMA_Funktion_Freitext,
                                                 PGMA_Beginn, PGMA_inaktuell, PGMA_Anlagedatum, PGMA_online_angelegt_durch)
                VALUES (0, ?, ?, ?, ?, ?, 0, ?, 'online')",
               array($persgmd_id, $aufgabe["PGMA_Art"], $aufgabe["PGMA_Funktion"],
                     $aufgabe["PGMA_Funktion_Freitext"] !== "" ? $aufgabe["PGMA_Funktion_Freitext"] : null, $heute, $heute));
}
$Conn->commit();

// --- Bestätigung im Browser -------------------------------------------------
$name   = trim($gm["Pers_Vorname"] . " " . $gm["Pers_Nachname"]);
$anrede = PersGmd_Anrede($gm["Pers_Geschlecht"]);
echo "<p>" . h($anrede) . " " . h($name) . ",</p>";
echo "<p>Deine Angaben zur Mitarbeit in der Gemeinde " . h($gm["Gmd_Name"]) . " wurden gespeichert. "
   . "Vielen Dank, dass Du Dir die Zeit genommen hast! Du erhältst gleich eine E-Mail mit allen gespeicherten Angaben.</p>";
echo "<p>Viele Grüße<br>Dein Team von " . h($VER_mittel) . "</p>" . PersGmd_Sicherheitshinweis() . "</body></html>";

// --- Bestätigungsmail und Info an die Organisation ---------------------------
$aufgaben_jetzt = PersGmd_Aufgaben($persgmd_id);
$telefon = function (string $lv, string $vw, string $nr): string {
    return $nr === "" ? "" : trim($lv . " (" . $vw . ") " . $nr);
};
$angaben = array(
    "Name"                  => $name,
    "Weitere Vornamen"      => $Pers_Vorname_Weitere,
    "Geburtsname"           => $Pers_Geburtsname,
    "Geburtsdatum"          => $Pers_Geburtsdatum ? date("d.m.Y", strtotime($Pers_Geburtsdatum)) : "",
    "Geburtsort"            => $Pers_Geburtsort,
    "Religion / Konfession" => $Pers_Religion > 0 ? Funktion_Kat_Klartext($Conn, 11, $Pers_Religion) : "",
    "Straße, Nr."           => trim($Adr_Strasse . " " . $Adr_Nr_von . $Adr_Buchstabe),
    "PLZ, Ort"              => trim($Adr_PLZ . " " . $Adr_Ort),
    "Adresszusatz"          => $Adr_Zusatz,
    "E-Mail-Adresse"        => $Email_Adresse,
    "Telefon"               => $telefon($Tel_Landesvorwahl, $Tel_Vorwahl, $Tel_Rufnummer),
    "Handy"                 => $telefon($Handy_Landesvorwahl, $Handy_Vorwahl, $Handy_Rufnummer),
    "Fax"                   => $telefon($Fax_Landesvorwahl, $Fax_Vorwahl, $Fax_Rufnummer),
    "Gemeinde"              => trim($gm["Gmd_Name"] . ", " . $gm["Gmd_Ort"], " ,"),
    "Konfession"            => $gm["Gmd_Konfession"],
);
$tabelle = "<table>";
foreach ($angaben as $beschriftung => $wert) {
    $tabelle .= "<tr><td>" . h($beschriftung) . ":</td><td>" . h($wert) . "</td></tr>";
}
$tabelle .= "<tr><td>Aufgaben:</td><td>";
foreach ($aufgaben_jetzt as $aufgabe) {
    $tabelle .= h(PersGmd_Aufgabe_Text($aufgabe)) . ((int)$aufgabe["PGMA_ID"] === 0 ? " (neu)" : "") . "<br>";
}
$tabelle .= "</td></tr></table>";

$kontakt = "<p>" . h($VER_lang) . "<br>" . h($VER_Strasse) . "<br>" . h($VER_PLZ_Ort) . "<br>Tel.: " . h($VER_Telefon)
         . "<br>E-Mail: <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a><br>Webseite: " . h($VER_Webseite) . "</p>";

$mail = "<html><body><p>" . h($anrede) . " " . h($name) . ",</p>"
      . "<p>danke, dass Du die Angaben zu Deiner Mitarbeit in der Gemeinde " . h($gm["Gmd_Name"]) . " aktualisiert hast. "
      . "Du hilfst uns damit, die richtigen Ansprechpersonen in den Gemeinden zu erreichen. Falls sich etwas ändert, "
      . "schreib uns gerne an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>.</p>"
      . "<p><u>Folgende Angaben sind jetzt gespeichert:</u></p>" . $tabelle
      . "<p>Viele Grüße<br>Dein Team von " . h($VER_mittel) . "</p>" . $kontakt . "</body></html>";
Mail_senden($Email_Adresse, "Aktualisierung Deiner Mitarbeiterdaten (automatisch erstellte Bestätigung)", $mail,
            array("absendername" => $VER_mittel . " - Onlineaktualisierung"));

$mail_intern = "<html><body><p>Liebes Team von " . h($VER_mittel) . ",</p>"
             . "<p>" . h($name) . " hat die Angaben zur Mitarbeit in der Gemeinde " . h($gm["Gmd_Name"])
             . " online geändert. Die Änderung kann in der Datenbank über die Importfunktion übernommen werden.</p>"
             . $tabelle . "</body></html>";
Mail_senden($VER_Email, "Gemeindemitarbeit geändert: " . $name, $mail_intern,
            array("absendername" => $VER_mittel . " - Onlineaktualisierung", "antwort_an" => $Email_Adresse));

<?php
/*****************************************************************************
 * Gemeinsame Funktionen für die Rückmeldung von Gemeindemitarbeitern
 * (persgmdrueckmeldung.php und persgmdaendern.php)
 *
 * Ablauf:
 *   1. Access lädt Person (persgmdeintragen.php) und ihre Aufgaben
 *      (pgmaeintragen.php) hoch und verschickt einen Link mit Zugangscode.
 *   2. Die Person bestätigt, meldet sich ab oder ändert ihre Angaben.
 *   3. Access holt die Rückmeldungen mit persgmdexport.php ab und meldet sie
 *      mit persgmdimportiert.php als übernommen.
 *
 * Aufgaben stehen in PersGmd_Mitarbeiter. Art und Funktion sind Katalogwerte,
 * deren Katalogschlüssel in config/verbandinfo.php eingestellt werden
 * ($VER_Kat_PGMA_Art, $VER_Kat_PGMA_Funktion).
 *****************************************************************************/

/** Einfache Seite mit Hinweistext ausgeben und beenden */
function PersGmd_Abbruch(string $titel, string $text): void
{
    global $VER_mittel, $VER_Email;
    echo "<p><b>" . h($titel) . "</b></p><p>" . h($text) . "</p>";
    echo "<p>Bitte wende Dich direkt an " . h($VER_mittel) . " (<a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>).</p>";
    echo "</body></html>";
    exit;
}

/**
 * Datensatz zum Rückmeldelink laden. Liefert die Zeile aus Gemeindemitarbeiter
 * oder bricht mit einer Meldung ab.
 */
function PersGmd_laden(string $zc, int $persgmd_id, int $pers_id = 0, int $gmd_id = 0): array
{
    if (!preg_match('/^[A-Za-z0-9]{16,64}$/', $zc) || $persgmd_id <= 0) {
        PersGmd_Abbruch("Fehler", "Der Link ist unvollständig oder fehlerhaft. Bitte prüfe, ob er vollständig in den Browser übernommen wurde.");
    }
    $sql = "SELECT * FROM Gemeindemitarbeiter WHERE GM_Link_ZC = ? AND PersGmd_ID = ?";
    $parameter = array($zc, $persgmd_id);
    if ($pers_id > 0) { $sql .= " AND Pers_ID = ?"; $parameter[] = $pers_id; }
    if ($gmd_id > 0)  { $sql .= " AND Gmd_ID = ?";  $parameter[] = $gmd_id; }
    $zeilen = db_abfrage($sql . " ORDER BY GM_ID", $parameter)->fetchAll();

    if (count($zeilen) === 0) {
        PersGmd_Abbruch("Fehler", "Mit diesem Link wurde kein Datensatz gefunden. Möglicherweise wurde er bereits übernommen und gelöscht.");
    }
    if (count($zeilen) > 1) {
        PersGmd_Abbruch("Fehler", "Mit diesem Link wurde mehr als ein Datensatz gefunden.");
    }
    if ((int)$zeilen[0]["GM_importiert"] !== 0) {
        PersGmd_Abbruch("Achtung", "Deine letzte Rückmeldung wurde bereits übernommen und kann hier nicht mehr geändert werden.");
    }
    return $zeilen[0];
}

/** Aktuelle Aufgaben einer Person in einer Gemeinde */
function PersGmd_Aufgaben(int $persgmd_id): array
{
    return db_abfrage("SELECT * FROM PersGmd_Mitarbeiter WHERE PersGmd_ID = ? AND PGMA_inaktuell = 0 ORDER BY PGMA_ID_online",
                      array($persgmd_id))->fetchAll();
}

/** Bezeichnung einer Aufgabe für die Anzeige: "Funktion (Art)" bzw. Freitext */
function PersGmd_Aufgabe_Text(array $aufgabe): string
{
    global $Conn, $VER_Kat_PGMA_Art, $VER_Kat_PGMA_Funktion;
    $funktion = ($VER_Kat_PGMA_Funktion > 0 && (int)$aufgabe["PGMA_Funktion"] > 0)
              ? Funktion_Kat_Klartext($Conn, $VER_Kat_PGMA_Funktion, $aufgabe["PGMA_Funktion"]) : "";
    $art      = ($VER_Kat_PGMA_Art > 0 && (int)$aufgabe["PGMA_Art"] > 0)
              ? Funktion_Kat_Klartext($Conn, $VER_Kat_PGMA_Art, $aufgabe["PGMA_Art"]) : "";
    $freitext = trim((string)($aufgabe["PGMA_Funktion_Freitext"] ?? ""));

    $text = $funktion !== "" ? $funktion : $freitext;
    if ($funktion !== "" && $freitext !== "") {
        $text .= ": " . $freitext;
    }
    if ($text === "") {
        $text = "Aufgabe Nr. " . (int)$aufgabe["PGMA_ID"];
    }
    return $art !== "" ? $text . " (" . $art . ")" : $text;
}

/** Anrede nach Geschlecht (Katalog 23: 10 = männlich, 20 = weiblich; sonst neutral "Hallo") */
function PersGmd_Anrede($geschlecht): string
{
    if ((int)$geschlecht === 10) {
        return "Lieber";
    }
    if ((int)$geschlecht === 20) {
        return "Liebe";
    }
    return "Hallo";
}

/** Rückmeldelink (rm: 1 = aktuell, 2 = ändern, 3 = inaktuell) */
function PersGmd_Link(array $gm, int $rm): string
{
    global $VER_PersGmd_Link;
    return $VER_PersGmd_Link . rawurlencode((string)$gm["GM_Link_ZC"]) . "&pgid=" . (int)$gm["PersGmd_ID"]
         . "&pid=" . (int)$gm["Pers_ID"] . "&gid=" . (int)$gm["Gmd_ID"] . "&rm=" . $rm;
}

/** Hinweis zum Schutz der Daten (unter jeder Seite) */
function PersGmd_Sicherheitshinweis(): string
{
    global $VER_mittel;
    return "<p><i>Hinweis: Deine Daten sind mit einem langen Zugangscode im Link geschützt und bleiben nur bis "
         . "zum nächsten Abgleich mit der Datenbank von " . h($VER_mittel) . " online. Bis dahin kannst Du Deine "
         . "Rückmeldung noch ändern. Danach ist der Link nicht mehr aufrufbar und die Daten werden online gelöscht.</i></p>";
}

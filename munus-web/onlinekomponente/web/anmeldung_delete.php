<?PHP
/**
 * Löscht eine abgeholte Anmeldung samt gewählten Freizeitoptionen (Munus 2, Stufe A3).
 * Personendaten liegen in der Onlinekomponente nur bis zur Abholung.
 */

require_once __DIR__ . "/init.inc.php";

header("Content-Type: text/xml; charset=UTF-8");

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldung_geloescht", -1, "Falscher Zugangscode! Die Anmeldung wurde nicht gelöscht.");
   die();
   }

$Anmeldung_ID = Eingabe_Zahl($_POST["ID"] ?? "");
$Anmeldung_ZC = (string)($_POST["ZC"] ?? "");
If ($Anmeldung_ID <= 0)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldung_geloescht", -2, "Es wurde keine Nummer einer Anmeldung angegeben.");
   die();
   }

Conn();

$stmt = $Conn->prepare("DELETE FROM Anmeldung WHERE Anmeldung_ID = :ID AND Anmeldung_ZC = :ZC");
$stmt->execute(array(':ID' => $Anmeldung_ID, ':ZC' => $Anmeldung_ZC));
$anzahl = $stmt->rowCount();
$stmt = $Conn->prepare("DELETE FROM Anmeldung_Res WHERE Anmeldung_ID = :ID");
$stmt->execute(array(':ID' => $Anmeldung_ID));

// Schon gelöscht (z. B. zweiter Versuch nach einem Verbindungsfehler) gilt als Erfolg.
Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldung_geloescht", 1,
     $anzahl === 1 ? "Die Anmeldung wurde gelöscht." : "Die Anmeldung war schon gelöscht.", $Anmeldung_ID);

DisConn();

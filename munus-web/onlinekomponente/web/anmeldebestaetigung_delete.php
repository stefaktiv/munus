<?PHP
/**
 * Löscht den Bestätigungslink einer Anmeldung, nachdem die Verwaltung die Rückmeldung abgeholt
 * hat (Munus 2, Stufe A4).
 */

require_once __DIR__ . "/init.inc.php";

header("Content-Type: text/xml; charset=UTF-8");

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Bestaetigung_geloescht", -1, "Falscher Zugangscode! Die Rückmeldung wurde nicht gelöscht.");
   die();
   }

$PersFZ_ID = Eingabe_Zahl($_POST["PersFZ_ID"] ?? "");
If ($PersFZ_ID <= 0)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Bestaetigung_geloescht", -2, "Es wurde keine Nummer einer Anmeldung angegeben.");
   die();
   }

Conn();

$stmt = $Conn->prepare("DELETE FROM Anmeldebestaetigung WHERE PersFZ_ID = :ID AND AB_bestaetigt <> 0");
$stmt->execute(array(':ID' => $PersFZ_ID));

Echo Funktion_XML_Ausgabe_Einzelwert("Bestaetigung_geloescht", 1, "Die Rückmeldung wurde gelöscht.", $PersFZ_ID);

DisConn();

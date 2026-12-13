<?PHP
/**
 * Rückmeldungen zu Bestätigungslinks abholen (Munus 2, Stufe A4): alle angeklickten Links mit
 * Datum und Uhrzeit. Die Verwaltung löscht jede Rückmeldung danach mit
 * anmeldebestaetigung_delete.php.
 */

require_once __DIR__ . "/init.inc.php";

header("Content-Type: text/xml; charset=UTF-8");

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Bestaetigungen", -1, "Falscher Zugangscode! Die Rückmeldungen konnten nicht abgeholt werden.");
   die();
   }

Conn();

$zeilen = $Conn->query("SELECT PersFZ_ID, AB_ZC, AB_bestaetigt_Datum, AB_bestaetigt_Zeit FROM Anmeldebestaetigung " .
                       "WHERE AB_bestaetigt <> 0 ORDER BY AB_ID LIMIT 200")->fetchAll(PDO::FETCH_ASSOC);

$xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<Bestaetigungen>\n";
$xml .= "\t<Rueckmeldung>1</Rueckmeldung>\n\t<Rueckmeldung_Klartext>" . count($zeilen) . " Rückmeldung(en)</Rueckmeldung_Klartext>\n";
foreach ($zeilen as $row)
   {
   $xml .= "\t<Bestaetigung>";
   foreach (array('PersFZ_ID', 'AB_ZC', 'AB_bestaetigt_Datum', 'AB_bestaetigt_Zeit') as $feld)
      {
      $xml .= "<" . $feld . ">" . XML_Text($row[$feld] ?? "") . "</" . $feld . ">";
      }
   $xml .= "</Bestaetigung>\n";
   }
$xml .= "</Bestaetigungen>\n";

echo $xml;

DisConn();

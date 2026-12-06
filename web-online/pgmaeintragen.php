<?PHP 

header('Content-Type: text/html; charset=utf-8');

require_once __DIR__ . "/init.inc.php";


//Kopf der XML-Rückgabeseite erstellen
$xml_output = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n";
$xml_output .= "<PGMA>\n";

//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   $xml_output .= "\t<Rueckmeldung>-1</Rueckmeldung>\n";
   $xml_output .= "\t<Rueckmeldung_Klartext>Falscher Zugangscode! Der Eintrag in der Tabelle PersGmd_Mitarbeiter konnte nicht erstellt werden!</Rueckmeldung_Klartext>\n";
   $xml_output .= "\t<PersGmd_ID>0</PersGmd_ID>\n";
   $xml_output .= "</PGMA>\n";

   //Zeichensatz umwandeln
   
   Echo $xml_output;
   die();
   }


//Variablen übernehmen
$PGMA_ID = $_POST["PGMA_ID"] ?? "";
$PersGmd_ID = $_POST["PersGmd_ID"] ?? "";
$PGMA_Art = $_POST["PGMA_Art"] ?? "";
$PGMA_Funktion = $_POST["PGMA_Funktion"] ?? "";
$PGMA_Funktion_Freitext = $_POST["PGMA_Funktion_Freitext"] ?? "";
$PGMA_Beginn = Eingabe_Datum($_POST["PGMA_Beginn"] ?? "");
$PGMA_Ende = Eingabe_Datum($_POST["PGMA_Ende"] ?? "");
$PGMA_inaktuell = $_POST["PGMA_inaktuell"] ?? "";
$PGMA_Anlagedatum = Eingabe_Datumzeit($_POST["PGMA_Anlagedatum"] ?? "") ?? date("Y-m-d H:i:s");
$Benutzername = $_POST["Benutzername"] ?? "";
$Aktuelles_Datum = Date("Y") . "-" . Date("m") . "-" . Date("d");
  

//Datenbankverbindung herstellen
Conn();

//Zuerst einmal müssen die vorher eingetragenen Daten der Verbindung gelöscht werden
$stmt = $Conn->prepare('DELETE FROM PersGmd_Mitarbeiter WHERE PGMA_ID = :PGMA_ID');
$Erg = $stmt->execute(array(':PGMA_ID' => $PGMA_ID));

//Jetzt wird der neue SQL-String zum einfügen der neuen Daten zusammengesetzt
$stmt = $Conn->prepare('INSERT INTO PersGmd_Mitarbeiter (' .
    'PGMA_ID, ' .
    'PersGmd_ID, ' .
    'PGMA_Art, ' .
    'PGMA_Funktion, ' .
    'PGMA_Funktion_Freitext, ' .
    'PGMA_Beginn, ' .
    'PGMA_Ende, ' .
    'PGMA_inaktuell, ' .
    'PGMA_Anlagedatum, ' .
    'PGMA_online_angelegt_durch) ' .
    'VALUES (:PGMA_ID,'.
        ':PersGmd_ID,'.
        ':PGMA_Art,'.
        ':PGMA_Funktion,'.
        ':PGMA_Funktion_Freitext,'.
        ':PGMA_Beginn,'.
        ':PGMA_Ende,'.
        ':PGMA_inaktuell,'.
        ':PGMA_Anlagedatum,'.
        ':PGMA_online_angelegt_durch);');

try{ 
$Erg = $stmt->execute(array(
    ':PGMA_ID' => $PGMA_ID,
    ':PersGmd_ID' => $PersGmd_ID,
    ':PGMA_Art' => $PGMA_Art,
    ':PGMA_Funktion' => $PGMA_Funktion,
    ':PGMA_Funktion_Freitext' => $PGMA_Funktion_Freitext,
    ':PGMA_Beginn' => $PGMA_Beginn,
    ':PGMA_Ende' => $PGMA_Ende,
    ':PGMA_inaktuell' => $PGMA_inaktuell,
    ':PGMA_Anlagedatum' => $PGMA_Anlagedatum,
    ':PGMA_online_angelegt_durch' => $Benutzername));

}
catch (Throwable $e)
{
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());

       $xml_output .= "\t<Rueckmeldung>-5</Rueckmeldung>\n";
       $xml_output .= "\t<Rueckmeldung_Klartext>Fehler beim Eintragen in die Tabelle PersGmd_Mitarbeiter!</Rueckmeldung_Klartext>\n";
       $xml_output .= "\t<PersGmd_ID>0</PersGmd_ID>\n";
       $xml_output .= "</PGMA>\n";

       //Zeichensatz umwandeln
   
       Echo $xml_output;
       die();       
}


//Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
if ($Erg) {
          
          $ID = $Conn->lastInsertId();
    
          $xml_output .= "\t<Rueckmeldung>2</Rueckmeldung>\n";
          $xml_output .= "\t<Rueckmeldung_Klartext>Die Funktion des Gemeindemitarbeiters wurde erfolgreich unter der ID-Nr. " . $ID . " gespeichert!</Rueckmeldung_Klartext>\n";
          $xml_output .= "\t<PersGmd_ID>" . XML_Text($ID) . "</PersGmd_ID>\n";
          $xml_output .= "</PGMA>\n";

          //Zeichensatz umwandeln
   
          Echo $xml_output;
          die();

          }  

?>

<?PHP 

require_once __DIR__ . "/init.inc.php";



//Erst einmal pruefen, ob der Zugangscode richtig ist


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("FZVER", -1, "Falscher Zugangscode! Der Eintrag in der Tabelle FZVER konnte nicht erstellt werden!"); 
   die();
   }



//Variablen uebernehmen
$FZ_ID = $_POST["FZ_ID"] ?? "";
$VER_ID = $_POST["VER_ID"] ?? "";
$FZVER_angelegt_durch = $_POST["Benutzer_ID"] ?? "";
$FZVER_Anlagedatum = Date("Y") . "-" . Date("m") . "-" . Date("d");



//Datenbankverbindung herstellen
Conn();
  

//Jetzt wird der neue SQL-String zum einfuegen der neuen Daten zusammengesetzt
$stmt = $Conn->prepare('INSERT INTO FZVER (' .
        'FZ_ID, ' .
        'VER_ID, ' . 
        'FZVER_Anlagedatum, ' .
        'FZVER_angelegt_durch) ' .
        'VALUES (:FZ_ID, ' .
                ':VER_ID, ' .
                ':FZVER_Anlagedatum, ' .
                ':FZVER_angelegt_durch);');



$Erg = $stmt->execute(array(
                      ':FZ_ID' => $FZ_ID,
                      ':VER_ID' => $VER_ID,
                      ':FZVER_Anlagedatum' => $FZVER_Anlagedatum,
                      ':FZVER_angelegt_durch' => $FZVER_angelegt_durch
                      ));
    
    
//$stmt->debugDumpParams();

//Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
if ($Erg) {
          $ID = $Conn->lastInsertId();
              
          $xml_output = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n";
          $xml_output .= "<FZVER>\n";
          $xml_output .= "\t<Rueckmeldung>1</Rueckmeldung>\n";
          $xml_output .= "\t<Rueckmeldung_Klartext>Der zusaetzlichen Veranstalter wurde erfolgreich unter der ID-Nr. " . $ID . " gespeichert!</Rueckmeldung_Klartext>\n";
          $xml_output .= "\t<FZVER_ID>" . XML_Text($ID) . "</FZVER_ID>\n";
          $xml_output .= "</FZVER>\n";

          //Zeichensatz umwandeln
   
          Echo $xml_output;
          DisConn();
          die();

          }  
          
          ELSE
          
          {
          Echo Funktion_XML_Ausgabe_Einzelwert("FZVER", -2, "Fehler beim Eintragen der zusaetzlichen Veranstalter der Freizeit!");
          DisConn();
          die();       
          }




?>

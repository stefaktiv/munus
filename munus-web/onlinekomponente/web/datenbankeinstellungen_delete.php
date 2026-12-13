<?PHP 


require_once __DIR__ . "/init.inc.php";


//ID für die Löschung des inaktuellen Datensatzes übernehmen
$DE_ID = $_POST["DE_ID"] ?? "";



//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Datenbankeinstellungen", -1, "Falscher Zugangscode! Die Einträge der Tabelle Datenbankeinstellungen konnten nicht gelöscht werden!"); 
   die();
   }
   

//Datenbankverbindung herstellen
Conn();
  


//Jetzt wird der neue SQL-String zum einfuegen der neuen Daten zusammengesetzt
$stmt = $Conn->prepare('DELETE FROM Datenbankeinstellungen WHERE DE_ID=:DE_ID;');


    
try {
    $Erg = $stmt->execute(array(':DE_ID' => $DE_ID));
    }
    catch (Throwable $e)
    {
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    Echo Funktion_XML_Ausgabe_Einzelwert("Datenbankeinstellungen", -2, "Fehler beim Löschen der Datenbankeinstellungen!"); 
    DisConn();
    die();
    }



//Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
if ($stmt->rowCount()) 
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Datenbankeinstellungen", 1, "Die Datenbankeinstellungen wurden erfolgreich gelöscht!"); 
   DisConn();
   die();
   }
   ELSE
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Datenbankeinstellungen", 2, "Es konnten keine Datenbankeinstellungen gelöscht werden!"); 
   DisConn();
   die();
   }  



//$stmt->debugDumpParams();


?>
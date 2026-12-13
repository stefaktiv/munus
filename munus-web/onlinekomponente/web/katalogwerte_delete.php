<?PHP 


require_once __DIR__ . "/init.inc.php";


//Leerwert für Datenlöschung setzen
$Kat_ID = 0;


//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", -1, "Falscher Zugangscode! Die Einträge der Tabelle Katalogwerte konnten nicht gelöscht werden!"); 
   die();
   }
   

//Datenbankverbindung herstellen
Conn();
  


//Jetzt wird der neue SQL-String zum einfuegen der neuen Daten zusammengesetzt
$stmt = $Conn->prepare('DELETE FROM Katalogwerte WHERE KAT_ID> :Kat_ID;');


    
try {
    $Erg = $stmt->execute(array(':Kat_ID' => $Kat_ID));
    }
    catch (Throwable $e)
    {
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    Echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", -2, "Fehler beim Löschen der Katalogwerte!"); 
    DisConn();
    die();
    }



//Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
if ($stmt->rowCount()) 
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", 1, "Die Katalogwerte wurden erfolgreich gelöscht!"); 
   DisConn();
   die();
   }
   ELSE
   {
   //Keine Katalogwerte vorhanden (z. B. nach einem abgebrochenen Versuch): kein Fehler, Access trägt danach alle Werte neu ein
   Echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", 2, "Es waren keine Katalogwerte vorhanden."); 
   DisConn();
   die();
   }  



//$stmt->debugDumpParams();


?>
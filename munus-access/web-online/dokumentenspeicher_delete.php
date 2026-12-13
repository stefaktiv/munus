<?PHP 

require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   ECHO Funktion_XML_Ausgabe_Einzelwert("Dateiupload", -1, "Falscher Zugangscode! Das Dokument konnte nicht aus der Tabelle gelöscht werden!"); 
   DIE();
   }


// 1 Löschung anhand der FZ_ID
// 2 Löschung anhand der DS_ID 
$Aufrufart = $_POST["Aufrufart"] ?? "";
$FZ_ID = $_POST["FZ_ID"] ?? "";
$DS_ID = $_POST["DS_ID"] ?? "";



//Datenbankverbindung herstellen
Conn();


// Löschung anhand der FZ_ID
IF  ($Aufrufart==1) 
    {
    $stmt = $Conn->prepare('DELETE FROM Dokumentenspeicher WHERE FZ_ID=:FZ_ID');
    
    // Löschung durchführen
    $Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));
    
    // Ergebnis ausgeben     
    IF ($Erg) 
       {
       ECHO Funktion_XML_Ausgabe_Einzelwert("Dateiupload", 1, "Die Freizeitdokumente wurde erfolgreich aus der Onlinedatenbank entfernt!");
       }
       ELSE
       {
       ECHO Funktion_XML_Ausgabe_Einzelwert("Dateiupload", -2, "Fehler beim Entfernen der Freizeitdokumente!");
       }
    
    // Ausstieg
    DisConn();
    DIE();
        
    }

      

// Löschung anhand der DS_ID    
IF ($Aufrufart==2) 
   {
   
   
   
   // Jetzt den Eintrag zum Dokument / zur Datei löschen
   $stmt = $Conn->prepare('DELETE FROM Dokumentenspeicher WHERE DS_ID=:DS_ID');
   
   // Löschung durchführen
   $Erg = $stmt->execute(array(':DS_ID' => $DS_ID));

    // Ergebnis ausgeben     
    IF ($Erg) 
       {
       ECHO Funktion_XML_Ausgabe_Einzelwert("Dateiupload", 2, "Das Freizeitdokument wurde erfolgreich aus der Onlinedatenbank entfernt!");
       }
       ELSE
       {
       ECHO Funktion_XML_Ausgabe_Einzelwert("Dateiupload", -3, "Fehler beim Entfernen des Freizeitdokuments!");
       }
    
    // Ausstieg
    DisConn();
    DIE();

   }                




?>
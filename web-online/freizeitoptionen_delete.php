<?PHP 

header('Content-Type: text/html; charset=utf-8');

require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   ECHO Funktion_XML_Ausgabe_Einzelwert("FZO", -1, "Falscher Zugangscode! Die Freizeitoption konnten nicht aus der Tabelle gelöscht werden!"); 
   DIE();
   }


// 1 Löschung anhand der FZ_ID
// 2 Löschung anhand der FZO_ID 
$Aufrufart = $_POST["Aufrufart"] ?? "";
$FZ_ID = $_POST["FZ_ID"] ?? "";
$FZO_ID = $_POST["FZO_ID"] ?? "";



//Datenbankverbindung herstellen
Conn();


// Löschung anhand der FZ_ID
IF  ($Aufrufart==1) 
    {
    $stmt = $Conn->prepare('DELETE FROM Freizeitoptionen WHERE FZ_ID=:FZ_ID');
    // Löschung durchführen
    $Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));
    
    // Ergebnis ausgeben     
    IF ($Erg) 
       {
       ECHO Funktion_XML_Ausgabe_Einzelwert("FZO", 1, "Die Freizeitoptionen wurde erfolgreich aus der Onlinedatenbank entfernt!");
       }
       ELSE
       {
       ECHO Funktion_XML_Ausgabe_Einzelwert("FZO", -2, "Fehler beim Entfernen der Freizeitoptionen!");
       }
    
    // Ausstieg
    DisConn();
    DIE();
        
    }

      

// Löschung anhand der FZO_ID    
IF ($Aufrufart==2) 
   {
   
   // In einem ersten Schritt müssen alle zugehörigen Auswahlmöglichkeiten zu einer Freizeitoption gelöscht werden
   $stmt = $Conn->prepare('DELETE FROM Ressourcen WHERE FZO_ID=:FZO_ID AND Res_importiert<>0');
   
   // Löschung durchführen
   $Erg = $stmt->execute(array(':FZO_ID' => $FZO_ID));

    // Ergebnis ausgeben     
    IF ($Erg) 
       {
       }
       ELSE
       {
       ECHO Funktion_XML_Ausgabe_Einzelwert("FZO", -3, "Fehler beim Entfernen der Ressourcen zur Freizeitoption!");
       }   
   
   
   
   // Jetzt die Freizeitoption löschen
   $stmt = $Conn->prepare('DELETE FROM Freizeitoptionen WHERE FZO_ID=:FZO_ID');
   
   // Löschung durchführen
   $Erg = $stmt->execute(array(':FZO_ID' => $FZO_ID));

    // Ergebnis ausgeben     
    IF ($Erg) 
       {
       ECHO Funktion_XML_Ausgabe_Einzelwert("FZO", 2, "Die Freizeitoption wurde erfolgreich aus der Onlinedatenbank entfernt!");
       }
       ELSE
       {
       ECHO Funktion_XML_Ausgabe_Einzelwert("FZO", -4, "Fehler beim Entfernen der Freizeitoption!");
       }
    
    // Ausstieg
    DisConn();
    DIE();

   }                




?>
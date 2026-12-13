<?PHP 

header('Content-Type: text/html; charset=utf-8');

require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   ECHO Funktion_XML_Ausgabe_Einzelwert("Ressourcen", -1, "Falscher Zugangscode! Die Ressourcen konnten nicht in die Tabelle eingetragen werden!"); 
   DIE();
   }



// 1 = Löschen mit FZ_ID 
// 2 = Löschen mit FZO_ID 
$Aufrufart = $_POST["Aufrufart"] ?? "";
$FZ_ID = $_POST["FZ_ID"] ?? "";
$FZO_ID = $_POST["FZO_ID"] ?? "";
$Res_ID = $_POST["Res_ID"] ?? "";
$Res_Kategorie = $_POST["Res_Kategorie"] ?? "";



//Datenbankverbindung herstellen
Conn();


// Löschung anhand der FZ_ID und Kategorie (z.B. Gruppe)
IF  ($Aufrufart==1) 
    {
    $stmt = $Conn->prepare('DELETE FROM Ressourcen WHERE FZ_ID=:FZ_ID AND Res_Kategorie=:Res_Kategorie AND Res_importiert<>0');
    // Löschung durchführen
    $Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID, ':Res_Kategorie' => $Res_Kategorie));
    }
      
// Löschung anhand der FZO_ID    
IF ($Aufrufart==2) 
   {
   $stmt = $Conn->prepare('DELETE FROM Ressourcen WHERE FZO_ID=:FZO_ID');
   // Löschung durchführen
   $Erg = $stmt->execute(array(':FZO_ID' => $FZO_ID));
   }                

// Löschung anhand der RES_ID    
IF ($Aufrufart==3) 
   {
   $stmt = $Conn->prepare('DELETE FROM Ressourcen WHERE Res_ID=:Res_ID AND Res_importiert<>0');
   // Löschung durchführen
   $Erg = $stmt->execute(array(':Res_ID' => $Res_ID));
   }     


// Ergebnis ausgeben     
IF ($Erg) 
   {
   ECHO Funktion_XML_Ausgabe_Einzelwert("Ressourcen", 1, "Die Ressourcen wurden erfolgreich aus der Onlinedatenbank entfernt!");
   }
   ELSE
   {
   ECHO Funktion_XML_Ausgabe_Einzelwert("Ressourcen", -2, "Fehler beim Entfernen der Ressourcen $Aufrufart!");
   }
          

// Ausstieg
DisConn();
DIE();



?>
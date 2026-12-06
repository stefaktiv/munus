<?PHP 

header('Content-Type: text/html; charset=utf-8');



require_once __DIR__ . "/init.inc.php";




//Erst einmal pruefen, ob der Zugangscode richtig ist



If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -1, "Falscher Zugangscode! Der Eintrag in der Tabelle Freizeiten konnte nicht erstellt werden!"); 
   die();
   }




//Variablen uebernehmen
$FZ_ID = $_POST["FZ_ID"] ?? "";


//Datenbankverbindung herstellen
Conn();
  
  
  
  
//Alle bereits importierten Freizeitanmeldungen der Freizeit loeschen         
$stmt = $Conn->prepare('DELETE FROM Anmeldung WHERE FZ_ID=:FZ_ID AND Anmeldung_importiert<>0');
$Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));
        
if ($Erg == FALSE) 
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -2, "Fehler beim Entfernen der Anmeldungen zur Freizeit!"); 
   DisConn();
   die();
   }  


//Alle bereits importierten ausgewählten Freizeitoptionen der Freizeit loeschen         
$stmt = $Conn->prepare('DELETE FROM Anmeldung_Res WHERE FZ_ID=:FZ_ID AND Anmeldung_Res_importiert<>0');
$Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));
        
if ($Erg == FALSE) 
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -3, "Fehler beim Entfernen der ausgewählten Freizeitoptionen zur Freizeit!"); 
   DisConn();
   die();
   }  
  
  
//Alle Dokumente der Freizeit loeschen         
$stmt = $Conn->prepare('DELETE FROM Dokumentenspeicher WHERE FZ_ID=:FZ_ID');
$Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));
        
if ($Erg == FALSE)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -4, "Fehler beim Entfernen der Dokumente der Freizeit!"); 
   DisConn();
   die();
   }   



//Alle Freizeitoptionen der Freizeit loeschen         
$stmt = $Conn->prepare('DELETE FROM Freizeitoptionen WHERE FZ_ID=:FZ_ID');
$Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));
        
if ($Erg == FALSE)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -5, "Fehler beim Entfernen der Freizeitoptionen der Freizeit!"); 
   DisConn();
   die();
   }   



//Alle weiteren Veranstalter der Freizeit loeschen         
$stmt = $Conn->prepare('DELETE FROM FZVER WHERE FZ_ID=:FZ_ID');
$Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));
        
if ($Erg == FALSE)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -6, "Fehler beim Entfernen der weiteren Veranstalter der Freizeit!"); 
   DisConn();
   die();
   }   

  
//Alle Ressourcen bzw. Gruppen der Freizeit loeschen         
$stmt = $Conn->prepare('DELETE FROM Ressourcen WHERE FZ_ID=:FZ_ID AND Res_importiert<>0');
$Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));
        
if ($Erg == FALSE)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -7, "Fehler beim Entfernen der Ressourcen der Freizeit!"); 
   DisConn();
   die();
   }         


//Alle Teilnehmerlistenanforderungen der Freizeit loeschen         
$stmt = $Conn->prepare('DELETE FROM Teilnehmerlistenanforderung WHERE FZ_ID=:FZ_ID AND TLA_synchronisiert<>0');
$Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));
        
if ($Erg == FALSE)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -8, "Fehler beim Entfernen der Teilnehmerlistenanforderungen der Freizeit!"); 
   DisConn();
   die();
   }    
     
  
  
//Im letzten Schritt wird die eigentliche Freizeit aus der Datenbank gelöscht
$stmt = $Conn->prepare('DELETE FROM Freizeiten WHERE FZ_ID=:FZ_ID');
$Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));

if ($Erg == FALSE)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -9, "Fehler beim Entfernen der Freizeit!"); 
   DisConn();
   die();
   }
   


//Wenn alle Schritte fehlerlos durchlaufen wurden, dann jetzt ergebnis ausgeben
Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", 1, "Die Freizeit wurde erfolgreich aus der Onlinedatenbank entfernt!"); 
DisConn();
die();




?>

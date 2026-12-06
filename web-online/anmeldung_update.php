<?PHP 


require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldung_importiert", -1, "Falscher Zugangscode! Die Freizeitanmeldung konnte nicht als importiert markiert werden!"); 
   die();
   }


//Die ID der Freizeitanmeldung übernehmen
$Anmeldung_ID = $_POST["ID"] ?? "";

If ($Anmeldung_ID=="")
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldung_importiert", -2, "Es wurde keine ID einer Freizeitanmeldung angegeben!"); 
   die();
   }



//Datenbankverbindung aufbauen
Conn();

//Abfrage zusammenstellen
$stmt = $Conn->prepare("UPDATE Anmeldung SET Anmeldung_importiert=-1 WHERE Anmeldung_ID=:Anmeldung_ID");
$stmt->execute(array(':Anmeldung_ID' => $Anmeldung_ID));
$Datensätze = $stmt->rowCount();


If ($Datensätze==0)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldung_importiert", -3, "Fehler! Kein Datensatz gefunden - keine Änderungen vorgenommen!"); 
   DisConn();
   die();   
   }

If ($Datensätze>1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldung_importiert", -4, "Fehler! Mehr als ein Datensatz gefunden und geändert!"); 
   DisConn();
   die();   
   }

If ($Datensätze==1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldung_importiert", 1, "Die Änderung wurde in die Datenbank übernommen!"); 
   DisConn();
   die();  
   }


?>
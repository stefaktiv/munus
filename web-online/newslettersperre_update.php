<?PHP 

require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("NLS_synchronisiert", -1, "Falscher Zugangscode! Die Newslettersperre konnte nicht als importiert markiert werden!"); 
   die();
   }


//Die ID der Freizeitanmeldung übernehmen
$NLS_ID = $_POST["NLS_ID"] ?? "";

If ($NLS_ID=="")
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("NLS_synchronisiert", -2, "Es wurde keine ID einer Newslettersperre angegeben!"); 
   die();
   }
   
   

//Datenbankverbindung aufbauen
Conn();

//Abfrage zusammenstellen
$stmt = $Conn->prepare("UPDATE Newslettersperre SET NLS_synchronisiert=-1 WHERE NLS_ID=:NLS_ID");
$stmt->execute(array(':NLS_ID' => $NLS_ID));
$Datensätze = $stmt->rowCount();


If ($Datensätze==0)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("NLS_synchronisiert", -3, "Fehler! Kein Datensatz gefunden - keine Änderungen vorgenommen!"); 
   DisConn();
   die();   
   }

If ($Datensätze>1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("NLS_synchronisiert", -4, "Fehler! Mehr als ein Datensatz gefunden und geändert!"); 
   DisConn();
   die();   
   }

If ($Datensätze==1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("NLS_synchronisiert", 1, "Die Änderung wurde in die Datenbank übernommen!"); 
   DisConn();
   die();  
   }


?>
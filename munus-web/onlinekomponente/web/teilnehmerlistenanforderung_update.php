<?PHP


require_once __DIR__ . "/init.inc.php";


//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("TLA_importiert", -1, "Falscher Zugangscode! Die TLA konnte nicht als importiert markiert werden!"); 
   die();
   }



//Die ID der Freizeitanmeldung übernehmen
$TLA_ID = $_POST["TLA_ID"] ?? "";


If ($TLA_ID=="")
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("TLA_importiert", -2, "Es wurde keine ID einer Teilnehmerlistenanforderung angegeben!"); 
   die();
   }



//Datenbankverbindung aufbauen
Conn();

//Abfrage zusammenstellen
$stmt = $Conn->prepare("UPDATE Teilnehmerlistenanforderung SET TLA_synchronisiert=-1 WHERE TLA_ID=:TLA_ID");
$stmt->execute(array(':TLA_ID' => $TLA_ID));
$Datensätze = $stmt->rowCount();



If ($Datensätze==0)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("TLA_importiert", -3, "Fehler! Kein Datensatz gefunden - keine Änderungen vorgenommen!"); 
   }

If ($Datensätze>1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("TLA_importiert", -4, "Fehler! Mehr als ein Datensatz gefunden und geändert!"); 
   }

If ($Datensätze==1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("TLA_importiert", 1, "Die Änderung wurde in die Datenbank übernommen!");   
   }



//Verbindung zur Datenbank trennen 
DisConn();
DIE();

?>
<?PHP


require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Rueckmeldung_importiert", -1, "Falscher Zugangscode! Die Bestätigung zum Erhalt der Anmeldeunterlagen konnte nicht als importiert markiert werden!"); 
   die();
   }


//Die ID der Freizeitanmeldung übernehmen
$PersFZ_ID = $_POST["PersFZ_ID"] ?? "";

If ($PersFZ_ID=="")
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Rueckmeldung_importiert", -2, "Es wurde keine ID einer Freizeitanmeldung angegeben!"); 
   die();
   }


//Datenbankverbindung aufbauen
Conn();

//Abfrage zusammenstellen
$stmt = $Conn->prepare("UPDATE Anmeldebestaetigung SET AB_synchronisiert=-1 WHERE PersFZ_ID=:PersFZ_ID");
$stmt->execute(array(':PersFZ_ID' => $PersFZ_ID));
$Datensätze = $stmt->rowCount();





If ($Datensätze==0)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Rueckmeldung_importiert", -3, "Fehler! Kein Datensatz gefunden - keine Änderungen vorgenommen!"); 
   }

If ($Datensätze>1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Rueckmeldung_importiert", -4, "Fehler! Mehr als ein Datensatz gefunden und geändert!"); 
   }



If ($Datensätze==1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Rueckmeldung_importiert", 1, "Die Änderung wurde in die Datenbank übernommen!"); 
   }


DisConn();
die();


?>
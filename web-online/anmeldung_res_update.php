<?PHP

header('Content-Type: text/html; charset=UTF-8');


require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("FZO_importiert", -1, "Falscher Zugangscode! Die ausgewählte Freizeitoption konnte nicht als importiert markiert werden!"); 
   die();
   }


//Die ID der ausgewählten Freizeitoption übernehmen
$Anmeldung_Res_ID = $_POST["Anmeldung_Res_ID"] ?? "";

If ($Anmeldung_Res_ID=="")
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("FZO_importiert", -2, "Es wurde keine ID einer ausgewählten Freizeitoption angegeben!"); 
   die(); 
   }




//Datenbankverbindung aufbauen
Conn();

//Abfrage zusammenstellen
$stmt = $Conn->prepare("UPDATE Anmeldung_Res SET Anmeldung_Res_importiert=-1 WHERE Anmeldung_Res_ID=:Anmeldung_Res_ID");
$stmt->execute(array(':Anmeldung_Res_ID' => $Anmeldung_Res_ID));
$Datensätze = $stmt->rowCount();


If ($Datensätze==0)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("FZO_importiert", -3, "Fehler! Kein Datensatz gefunden - keine Änderungen vorgenommen!"); 
   DisConn();
   die();   
   }


If ($Datensätze>1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("FZO_importiert", -4, "Fehler! Mehr als ein Datensatz gefunden und geändert!"); 
   DisConn();
   die();   
   }

If ($Datensätze==1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("FZO_importiert", 1, "Die Änderung wurde in die Datenbank übernommen!"); 
   DisConn();
   die();  
   }


?>
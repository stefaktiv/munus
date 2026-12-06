<?PHP

require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Ressource_importiert", -1, "Falscher Zugangscode! Die Ressource (Gruppe) konnte nicht als importiert markiert werden!"); 
   die();
   }


//Die ID der Freizeitanmeldung übernehmen
$Res_ID = $_POST["Res_ID"] ?? "";
$Res_ID_intern = $_POST["Res_ID_intern"] ?? "";

If ($Res_ID=="")
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Ressource_importiert", -2, "Es wurde keine ID einer Ressource (Gruppe) angegeben!"); 
   die();
   }

If ($Res_ID_intern=="")
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Ressource_importiert", -3, "Es wurde keine interne ID einer Ressource (Gruppe) angegeben!"); 
   die();
   }



//Datenbankverbindung aufbauen
Conn();

//Abfrage zusammenstellen
$stmt = $Conn->prepare("UPDATE Ressourcen SET Res_importiert=-1, Res_ID=:Res_ID WHERE Res_ID_intern=:Res_ID_intern");
$stmt->execute(array(':Res_ID' => $Res_ID, ':Res_ID_intern' => $Res_ID_intern));
$Datensätze = $stmt->rowCount();


If ($Datensätze==0)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Ressource_importiert", -4, "Fehler! Kein Datensatz gefunden - keine Änderungen vorgenommen!"); 
   }

If ($Datensätze>1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Ressource_importiert", -5, "Fehler! Mehr als ein Datensatz gefunden und geändert!"); 
   }

If ($Datensätze==1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Ressource_importiert", 1, "Die Änderung wurde in die Datenbank übernommen!");   
   }



//Verbindung zur Datenbank trennen 
DisConn();
DIE();

?>
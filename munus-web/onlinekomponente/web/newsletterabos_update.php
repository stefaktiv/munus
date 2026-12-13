<?PHP 


require_once __DIR__ . "/init.inc.php";



//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Newsletterabo_importiert", -1, "Falscher Zugangscode! Das eingelesene Newsletterabo konnte nicht als importiert markiert werden!"); 
   die();
   }


//Die ID der Freizeitanmeldung übernehmen
$NLA_ID = $_POST["NLA_ID"] ?? "";

If ($NLA_ID=="")
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Newsletterabo_importiert", -2, "Es wurde keine ID eines Newsletterabos angegeben!"); 
   die();
   }


//Datenbankverbindung aufbauen
Conn();

//Abfrage zusammenstellen
$tagesdatum = date("Y-m-d");
$stmt = $Conn->prepare("UPDATE Newsletterabos SET NLA_importiert=-1, NLA_importiert_am=:tagesdatum WHERE NLA_ID=:NLA_ID");
$stmt->execute(array(':tagesdatum' => $tagesdatum, ':NLA_ID' => $NLA_ID));
$Datensätze = $stmt->rowCount();


If ($Datensätze==0)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Newsletterabo_importiert", -3, "Fehler! Kein Datensatz gefunden - keine Änderungen vorgenommen!"); 
   DisConn();
   die();   
   }

If ($Datensätze>1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Newsletterabo_importiert", -4, "Fehler! Mehr als ein Datensatz gefunden und geändert!"); 
   DisConn();
   die();   
   }

If ($Datensätze==1)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Newsletterabo_importiert", 1, "Die Änderung wurde in die Datenbank übernommen!"); 
   DisConn();
   die();  
   }



?>
<?PHP 

require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldebestaetigung", -1, "Falscher Zugangscode! Anmeldebestätigung konnte nicht eingetragen werden!"); 
   die();
   }



//Variablen übernehmen
$PersFZ_ID = $_POST["PersFZ_ID"] ?? "";
$AB_ZC = $_POST["AB_ZC"] ?? "";
$PersFZ_Teilnahmebestätigung_Datum = Date("Y") . "-" . Date("m") . "-" . Date("d");
 

 
 

//Datenbankverbindung herstellen
Conn();

//Zuerst einmal müssen die vorher eingetragenen Freizeitdaten gelöscht werden
$stmt = $Conn->prepare('DELETE FROM Anmeldebestaetigung WHERE PersFZ_ID= :PersFZ_ID');

$Erg = $stmt->execute(array(':PersFZ_ID' => $PersFZ_ID));

//Prüfen, ob der SQL-String erfolgreich ausgeführt wurde - falls ja, Erfolgsmeldung  
if ($Erg) 
   {
   $Ergebnis_Löschung = "Die vorher gespeicherten Daten zur Anmeldebestätigung der Freizeitanmeldung der ID-Nr. $PersFZ_ID wurden erfolgreich gelöscht!";
   } 
   ELSE
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldebestaetigung", -2, "Die vorher gespeicherten Daten zur Anmeldebestätigung der Freizeitanmeldung der ID-Nr. $PersFZ_ID konnten nicht gelöscht werden!"); 
   DisConn();
   die();
   }



//Jetzt wird der neue SQL-String zum einfügen der neuen Daten zusammengesetzt
$stmt = $Conn->prepare('INSERT INTO Anmeldebestaetigung (PersFZ_ID, PersFZ_Teilnahmebestaetigung_Datum, AB_ZC) ' . 
                       'VALUES (:PersFZ_ID, :PersFZ_Teilnahmebestaetigung_Datum, :AB_ZC);');


$Erg = $stmt->execute(array(':PersFZ_ID' => $PersFZ_ID, ':PersFZ_Teilnahmebestaetigung_Datum' => $PersFZ_Teilnahmebestätigung_Datum ,':AB_ZC' => $AB_ZC));


//Prüfen, ob der SQL-String erfolgreich ausgeführt wurde - falls ja, Erfolgsmeldung  
if ($Erg) 
   {
   $ID = $Conn->lastInsertId();
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldebestaetigung", 1, "Die Anmeldebestätigung zur Freizeitanmeldung wurde erfolgreich unter der ID-Nr. $ID gespeichert!"); 
   DisConn();
   die();
   }
   ELSE
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldebestaetigung", -3, "Die Daten zur Anmeldebestätigung der Freizeitanmeldung der ID-Nr. $PersFZ_ID konnten nicht gespeichert werden!"); 
   DisConn();
   die();
   }
   
   
?>
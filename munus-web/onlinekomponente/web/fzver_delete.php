<?PHP 

require_once __DIR__ . "/init.inc.php";




//Erst einmal pruefen, ob der Zugangscode richtig ist


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("FZVER", -1, "Falscher Zugangscode! Die Einträge in der Tabelle FZVER konnten nicht gelöscht werden!");
   die();
   }



//Variablen uebernehmen
$FZ_ID = $_POST["FZ_ID"] ?? "";
$VER_ID = $_POST["VER_ID"] ?? "";



//Datenbankverbindung herstellen
Conn();
  
//Jetzt die vorherigen Daten löschen
$stmt = $Conn->prepare('DELETE FROM FZVER WHERE FZ_ID=:FZ_ID');

$Erg = $stmt->execute(array(
                      ':FZ_ID' => $FZ_ID
                     ));


IF ($Erg) 
       
       {
       Echo Funktion_XML_Ausgabe_Einzelwert("FZVER", 1, "Alle Veranstalter der Freizeit wurde erfolgreich aus der Onlinedatenbank entfernt!");
       }
       ELSE 
       {
       Echo Funktion_XML_Ausgabe_Einzelwert("FZVER", -2, "Fehler beim Entfernen der Veranstalter der Freizeit!");
       }



DisConn();
Die();




?>

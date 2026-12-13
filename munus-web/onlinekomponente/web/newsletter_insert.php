<?PHP 

require_once __DIR__ . "/init.inc.php";


//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Newsletterabo_eintragen", -1, "Falscher Zugangscode! Der Eintrag in der Tabelle Newsletter konnte nicht erstellt werden!"); 
   die();
   }



//Variablen übernehmen - FZ_online_Status_Person = v nachträglich eingefügt, daher außerhalb der Reihenfolge
$NL_ID = $_POST["NL_ID"] ?? "";
$VER_ID = $_POST["VER_ID"] ?? "";
$NL_Titel = $_POST["NL_Titel"] ?? "";
$NL_Beschreibung = $_POST["NL_Beschreibung"] ?? "";
$NL_aktuell = 1;   // nur aktuelle Newsletter werden hochgeladen
$NL_Upload_durch = $_POST["NL_Upload_durch"] ?? "";
$NL_Upload_am = Date("Y") . "-" . Date("m") . "-" . Date("d");

$intAufrufart = $_POST["Aufrufart"] ?? "";



//Datenbankverbindung herstellen
Conn();


//Prüfen, ob die Newsletter nur gelöscht werden sollte
if ($intAufrufart == 2) 
   {
   $stmt = $Conn->prepare('DELETE FROM Newsletter WHERE VER_ID=:VER_ID');
   $Erg = $stmt->execute(array(':VER_ID' => $VER_ID));
    
   if ($Erg==TRUE) 
      {
      Echo Funktion_XML_Ausgabe_Einzelwert("Newsletterabo_eintragen", 1, "Die Newsletter wurden erfolgreich aus der Onlinedatenbank entfernt!"); 
      DisConn();
      die();   
      } 
      ELSE
      {
      Echo Funktion_XML_Ausgabe_Einzelwert("Newsletterabo_eintragen", -2, "Fehler beim Entfernen der Newsletterdaten!"); 
      DisConn();
      die();   
      }
    die();
    }


//Jetzt wird der neue SQL-String zum einfügen der neuen Daten zusammengesetzt
$stmt = $Conn->prepare('INSERT INTO Newsletter (NL_ID, VER_ID, NL_Titel, ' . 
        'NL_Beschreibung, NL_aktuell, NL_Upload_durch, NL_Upload_am) ' .
        'VALUES (:NL_ID, ' . 
                ':VER_ID, ' .
                ':NL_Titel, ' .
                ':NL_Beschreibung, ' .
                ':NL_aktuell, ' .
                ':NL_Upload_durch, ' .
                ':NL_Upload_am);');

$Erg = $stmt->execute(array(
    ':NL_ID' => $NL_ID,
    ':VER_ID' => $VER_ID,
    ':NL_Titel' => $NL_Titel,
    ':NL_Beschreibung' => $NL_Beschreibung,
    ':NL_aktuell' => $NL_aktuell,
    ':NL_Upload_durch' => $NL_Upload_durch,
    ':NL_Upload_am' => $NL_Upload_am));

//$stmt->debugDumpParams();

//Prüfen, ob der SQL-String erfolgreich ausgeführt wurde - falls ja, Erfolgsmeldung  
if ($Erg) 
   {
   $ID = $Conn->lastInsertId();
   Echo Funktion_XML_Ausgabe_Einzelwert("Newsletterabo_eintragen", 2, "Der Newsletter wurde erfolgreich unter der ID-Nr. $ID gespeichert!"); 
   DisConn();
   die();
   }
   
?>
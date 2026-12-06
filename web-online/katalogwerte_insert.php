<?PHP 

require_once __DIR__ . "/init.inc.php";


//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", -1, "Falscher Zugangscode! Der Eintrag in der Tabelle Katalogwerte konnte nicht erstellt werden!"); 
   die();
   }


$Kat_Eintrag_intern = Date("Y") . "-" . Date("m") . "-" . Date("d");
$Kat_Nutzer_intern = (int)($_POST["Benutzer_ID"] ?? 0);   // Benutzer-ID wie in Munus (Spalte INT)
$VER_ID = $_POST["VER_ID"] ?? "";
$Kat_ID = $_POST["Kat_ID"] ?? "";
$Kat_Schluessel = $_POST["Kat_Schluessel"] ?? "";
$Kat_Wert = $_POST["Kat_Wert"] ?? "";
$Kat_Kuerzel = $_POST["Kat_Kuerzel"] ?? "";
$Kat_Klartext = $_POST["Kat_Klartext"] ?? "";
$Kat_Beschreibung = $_POST["Kat_Beschreibung"] ?? "";
$Kat_nicht_loeschbar = $_POST["Kat_nicht_loeschbar"] ?? 0;
$Kat_inaktuell = $_POST["Kat_inaktuell"] ?? 0;


//Datenbankverbindung herstellen
Conn();
  


//Jetzt wird der neue SQL-String zum einfuegen der neuen Daten zusammengesetzt
$stmt = $Conn->prepare('INSERT INTO Katalogwerte (VER_ID, Kat_ID, Kat_Schluessel, Kat_Wert, ' . 
        'Kat_Kuerzel, Kat_Klartext, Kat_Beschreibung, Kat_nicht_loeschbar, Kat_inaktuell, Kat_Anlagedatum, Kat_angelegt_durch) ' .
        'VALUES (:VER_ID, ' .
            ':Kat_ID, ' .
            ':Kat_Schluessel, ' .
            ':Kat_Wert, ' .
            ':Kat_Kuerzel, ' .
            ':Kat_Klartext, ' .
            ':Kat_Beschreibung, ' .
            ':Kat_nicht_loeschbar, ' .
            ':Kat_inaktuell, ' .
            ':Kat_Anlagedatum, ' .
            ':Kat_angelegt_durch);');

    
try {
    $Erg = $stmt->execute(array(
    ':VER_ID' => $VER_ID,
    ':Kat_ID' => $Kat_ID,
    ':Kat_Schluessel' => $Kat_Schluessel,
    ':Kat_Wert' => $Kat_Wert,
    ':Kat_Kuerzel' => $Kat_Kuerzel,
    ':Kat_Klartext' => $Kat_Klartext,
    ':Kat_Beschreibung' => $Kat_Beschreibung,
    ':Kat_nicht_loeschbar' => $Kat_nicht_loeschbar,
    ':Kat_inaktuell' => $Kat_inaktuell,
    ':Kat_Anlagedatum' => $Kat_Eintrag_intern,
    ':Kat_angelegt_durch' => $Kat_Nutzer_intern));
    }
    catch (Throwable $e)
    {
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    Echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", -2, "Fehler beim Eintragen des Katalogwertes!"); 
    DisConn();
    die();
    }



//Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
if ($Erg) 
   {
   $ID = $Conn->lastInsertId();
    
   Echo Funktion_XML_Ausgabe_Einzelwert("Katalogwerte", 1, "Der Katalogwert wurde erfolgreich unter der ID-Nr. " . $ID . " gespeichert!"); 
   DisConn();
   die();
   }  


//$stmt->debugDumpParams();


?>

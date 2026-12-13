<?PHP 


require_once __DIR__ . "/init.inc.php";



//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Bestätigungen", -1, "Falscher Zugangscode! Die Rückmeldungen zu den Anmeldebestätigungen konnten nicht exportiert werden."); 
   die();
   }



Conn();

$stmt = $Conn->prepare("SELECT * FROM Anmeldebestaetigung WHERE AB_bestaetigt<>0 AND AB_synchronisiert=0 ORDER BY AB_ID");
$stmt->execute();

$xml_output = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n";

$xml_output .= "<Bestätigungen>\n"; 

for($x = 0 ; $x < $stmt->rowCount() ; $x++){ 
    $row = $stmt->fetch(PDO::FETCH_ASSOC); 
    $xml_output .= "\t<Bestätigung>\n"; 
    $xml_output .= "\t\t<AB_ID>" . XML_Text($row['AB_ID']) . "</AB_ID>\n";
    $xml_output .= "\t\t<PersFZ_ID>" . XML_Text($row['PersFZ_ID']) . "</PersFZ_ID>\n";
    $xml_output .= "\t\t<AB_bestätigt>" . XML_Text($row['AB_bestaetigt']) . "</AB_bestätigt>\n";
    $xml_output .= "\t\t<AB_bestätigt_Datum>" . XML_Text($row['AB_bestaetigt_Datum']) . "</AB_bestätigt_Datum>\n";
    $xml_output .= "\t\t<AB_bestätigt_IP>" . XML_Text($row['AB_bestaetigt_IP']) . "</AB_bestätigt_IP>\n"; 
    $xml_output .= "\t</Bestätigung>\n"; 
    } 

$xml_output .= "</Bestätigungen>\n";

//Zeichensatz umwandeln

echo $xml_output; 

//Verbindung zur Datenbank trennen 
DisConn();
?>
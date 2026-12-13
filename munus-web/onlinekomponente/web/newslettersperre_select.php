<?PHP 

require_once __DIR__ . "/init.inc.php";



//Erst einmal pruefen, ob der Zugangscode richtig ist


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Sperrungen", -1, "Falscher Zugangscode!<br>Der Zugriff auf den Export der Newslettersperren wurde verweigert!");
   die();
   }



Conn();

$stmt = $Conn->prepare("SELECT * FROM Newslettersperre WHERE NLS_synchronisiert=0 ORDER BY NLS_ID");
$stmt->execute();

$xml_output = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n";

$xml_output .= "<NLS>\n"; 
$xml_output .= "\t<Rueckmeldung>1</Rueckmeldung>\n\t<Rueckmeldung_Klartext>" . $stmt->rowCount() . " Sperre(n)</Rueckmeldung_Klartext>\n";

for($x = 0 ; $x < $stmt->rowCount() ; $x++){ 
    $row = $stmt->fetch(PDO::FETCH_ASSOC); 
    $xml_output .= "\t<Sperrungen>\n"; 
    $xml_output .= "\t\t<NLS_ID>" . XML_Text($row['NLS_ID']) . "</NLS_ID>\n";
    $xml_output .= "\t\t<NLS_Email_Adresse>" . XML_Text($row['NLS_Email_Adresse']) . "</NLS_Email_Adresse>\n";
    $xml_output .= "\t\t<NLS_Datum>" . XML_Text($row['NLS_Datum']) . "</NLS_Datum>\n";
    $xml_output .= "\t\t<NLS_Zeit>" . XML_Text($row['NLS_Zeit']) . "</NLS_Zeit>\n";
    $xml_output .= "\t\t<NLS_IP>" . XML_Text($row['NLS_IP']) . "</NLS_IP>\n";
    $xml_output .= "\t</Sperrungen>\n"; 
    } 

$xml_output .= "</NLS>\n";

echo $xml_output; 

//Verbindung zur Datenbank trennen 
DisConn();
?>
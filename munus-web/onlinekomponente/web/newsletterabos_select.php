<?PHP 

require_once __DIR__ . "/init.inc.php";



//Erst einmal pruefen, ob der Zugangscode richtig ist


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Newsletterabo", -1, "Falscher Zugangscode!<br>Der Zugriff auf den XML-Newsletteraboexport wurde verweigert!");
   die();
   }




Conn();

$stmt = $Conn->prepare("SELECT * FROM Newsletterabos WHERE NLA_bestaetigt=1 AND NLA_importiert=0 ORDER BY NLA_ID");
$stmt->execute();

$xml_output = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n";


$xml_output .= "<Newsletterabos>\n"; 
$xml_output .= "\t<Rueckmeldung>1</Rueckmeldung>\n\t<Rueckmeldung_Klartext>" . $stmt->rowCount() . " Newsletterabo(s)</Rueckmeldung_Klartext>\n";

for($x = 0 ; $x < $stmt->rowCount() ; $x++){ 
    $row = $stmt->fetch(PDO::FETCH_ASSOC); 
    $xml_output .= "\t<Newsletterabo>\n"; 
    $xml_output .= "\t\t<NLA_ID>" . XML_Text($row['NLA_ID']) . "</NLA_ID>\n";
    $xml_output .= "\t\t<NL_ID>" . XML_Text($row['NL_ID']) . "</NL_ID>\n";
    $xml_output .= "\t\t<VER_ID>" . XML_Text($row['VER_ID']) . "</VER_ID>\n";
    $xml_output .= "\t\t<Email_Adresse>" . XML_Text($row['Email_Adresse']) . "</Email_Adresse>\n"; 
    $xml_output .= "\t\t<NLA_ZC>" . XML_Text($row['NLA_ZC']) . "</NLA_ZC>\n";
    $xml_output .= "\t\t<NLA_Datum>" . XML_Text($row['NLA_Datum']) . "</NLA_Datum>\n";    
    $xml_output .= "\t\t<NLA_Zeit>" . XML_Text($row['NLA_Zeit']) . "</NLA_Zeit>\n";
    $xml_output .= "\t\t<NLA_IP>" . XML_Text($row['NLA_IP']) . "</NLA_IP>\n";
    $xml_output .= "\t\t<NLA_Browser>" . XML_Text($row['NLA_Browser']) . "</NLA_Browser>\n";
    $xml_output .= "\t\t<NLA_bestaetigt>" . XML_Text($row['NLA_bestaetigt']) . "</NLA_bestaetigt>\n";
    $xml_output .= "\t</Newsletterabo>\n"; 
    } 

$xml_output .= "</Newsletterabos>\n";

echo $xml_output; 

//Verbindung zur Datenbank trennen 
DisConn();
?>
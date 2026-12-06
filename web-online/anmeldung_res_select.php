<?PHP 

require_once __DIR__ . "/init.inc.php";



//Erst einmal pruefen, ob der Zugangscode richtig ist


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldungen_Res", -1, "Falscher Zugangscode!");
   die();
   }




Conn();

$stmt = $Conn->prepare("SELECT * FROM Anmeldung_Res WHERE Anmeldung_Res_importiert=0 ORDER BY Anmeldung_Res_ID");
$stmt->execute();

$xml_output = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n";

$xml_output .= "<Anmeldungen_Res>\n"; 

for($x = 0 ; $x < $stmt->rowCount() ; $x++){ 
    $row = $stmt->fetch(PDO::FETCH_ASSOC); 
    $xml_output .= "\t<Anmeldung_Res>\n"; 
    $xml_output .= "\t\t<Anmeldung_Res_ID>" . XML_Text($row['Anmeldung_Res_ID']) . "</Anmeldung_Res_ID>\n";
    $xml_output .= "\t\t<Anmeldung_ID>" . XML_Text($row['Anmeldung_ID']) . "</Anmeldung_ID>\n";
    $xml_output .= "\t\t<FZ_ID>" . XML_Text($row['FZ_ID']) . "</FZ_ID>\n";
    $xml_output .= "\t\t<FZO_ID>" . XML_Text($row['FZO_ID']) . "</FZO_ID>\n";
    $xml_output .= "\t\t<FZO_Titel>" . htmlspecialchars($row['FZO_Titel'], ENT_COMPAT | ENT_HTML401, 'UTF-8') . "</FZO_Titel>\n";
    $xml_output .= "\t\t<Res_ID>" . XML_Text($row['Res_ID']) . "</Res_ID>\n"; 
    $xml_output .= "\t\t<Res_Titel>" . htmlspecialchars($row['Res_Titel'], ENT_COMPAT | ENT_HTML401, 'UTF-8') . "</Res_Titel>\n";
    $xml_output .= "\t</Anmeldung_Res>\n"; 
    } 

$xml_output .= "</Anmeldungen_Res>\n";


echo $xml_output; 

//Verbindung zur Datenbank trennen 
DisConn();
?>
<?PHP 

require_once __DIR__ . "/init.inc.php";


//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)
$Res_Kategorie = $_POST["Res_Kategorie"] ?? "";



If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Ressourcen", -1, "Falscher Zugangscode! Die Gruppen konnten nicht exportiert werden!"); 
   die();
   }



Conn();

$stmt = $Conn->prepare("SELECT * FROM Ressourcen WHERE Res_importiert=0 AND Res_Kategorie=:Kategorie ORDER BY Res_ID_intern");
$stmt->execute(array(':Kategorie' => $Res_Kategorie));

$xml_output = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n";

$xml_output .= "<Ressourcen>\n"; 

for($x = 0 ; $x < $stmt->rowCount() ; $x++){ 
    $row = $stmt->fetch(PDO::FETCH_ASSOC); 
    $xml_output .= "\t<Ressource>\n"; 
    $xml_output .= "\t\t<Res_ID_intern>" . XML_Text($row['Res_ID_intern']) . "</Res_ID_intern>\n";
    $xml_output .= "\t\t<Res_Eintrag_intern>" . XML_Text($row['Res_Eintrag_intern']) . "</Res_Eintrag_intern>\n";
    $xml_output .= "\t\t<Res_IP_intern>" . XML_Text($row['Res_IP_intern'] ?? "") . "</Res_IP_intern>\n";
    $xml_output .= "\t\t<Res_Nutzer_intern>" . XML_Text($row['Res_Nutzer_intern']) . "</Res_Nutzer_intern>\n"; 
    $xml_output .= "\t\t<FZ_ID>" . XML_Text($row['FZ_ID']) . "</FZ_ID>\n";
    $xml_output .= "\t\t<Pers_ID>" . XML_Text($row['Pers_ID']) . "</Pers_ID>\n";    
    $xml_output .= "\t\t<Res_ID>" . XML_Text($row['Res_ID']) . "</Res_ID>\n";
    $xml_output .= "\t\t<Gmd_ID>" . XML_Text($row['Gmd_ID']) . "</Gmd_ID>\n";
    $xml_output .= "\t\t<JUR_ID>" . XML_Text($row['JUR_ID'] ?? "") . "</JUR_ID>\n";
    $xml_output .= "\t\t<XML_ID>" . XML_Text($row['XML_ID']) . "</XML_ID>\n";
    $xml_output .= "\t\t<Res_Zugangscode>" . XML_Text($row['Res_Zugangscode']) . "</Res_Zugangscode>\n";    
    $xml_output .= "\t\t<Res_nur_männlich>" . XML_Text($row['Res_nur_maennlich']) . "</Res_nur_männlich>\n";  
    $xml_output .= "\t\t<Res_nur_weiblich>" . XML_Text($row['Res_nur_weiblich']) . "</Res_nur_weiblich>\n";    
    $xml_output .= "\t\t<Res_Kategorie>" . XML_Text($row['Res_Kategorie']) . "</Res_Kategorie>\n";
    $xml_output .= "\t\t<Res_Titel>" . XML_Text($row['Res_Titel']) . "</Res_Titel>\n";
    $xml_output .= "\t\t<Res_Beschreibung>" . XML_Text($row['Res_Beschreibung']) . "</Res_Beschreibung>\n";
    $xml_output .= "\t\t<Res_Anlagedatum>" . XML_Text($row['Res_Anlagedatum'] ?? "") . "</Res_Anlagedatum>\n";
    $xml_output .= "\t\t<Res_angelegt_durch>" . XML_Text($row['Res_angelegt_durch'] ?? "") . "</Res_angelegt_durch>\n";
    $xml_output .= "\t\t<Res_Letzte_Änderung>" . XML_Text($row['Res_Letzte_Aenderung'] ?? "") . "</Res_Letzte_Änderung>\n";
    $xml_output .= "\t\t<Res_geändert_durch>" . XML_Text($row['Res_geaendert_durch'] ?? "") . "</Res_geändert_durch>\n";            
    $xml_output .= "\t</Ressource>\n"; 
    } 

$xml_output .= "</Ressourcen>\n";

//Zeichensatz umwandeln

echo $xml_output; 

//Verbindung zur Datenbank trennen 
DisConn();
?>
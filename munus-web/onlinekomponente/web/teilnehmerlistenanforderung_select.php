<?PHP 

require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("TLA", -1, "Falscher Zugangscode! Die Liste der neuen Teilnehmerlistenanforderungen konnte nicht erstellt werden!"); 
   die();
   }




Conn();

$stmt = $Conn->prepare("SELECT * FROM Teilnehmerlistenanforderung WHERE TLA_synchronisiert=0 ORDER BY TLA_ID");
$stmt->execute();

$xml_output = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n";

$xml_output .= "<TLA>\n"; 
$xml_output .= "\t<Rueckmeldung>1</Rueckmeldung>\n\t<Rueckmeldung_Klartext>" . $stmt->rowCount() . " Anforderung(en)</Rueckmeldung_Klartext>\n";

for($x = 0 ; $x < $stmt->rowCount() ; $x++){ 
    $row = $stmt->fetch(PDO::FETCH_ASSOC); 
    $xml_output .= "\t<Anforderung>\n"; 
    $xml_output .= "\t\t<TLA_ID>" . XML_Text($row['TLA_ID']) . "</TLA_ID>\n";
    $xml_output .= "\t\t<FZ_ID>" . XML_Text($row['FZ_ID']) . "</FZ_ID>\n";
    $xml_output .= "\t\t<Pers_ID>" . XML_Text($row['Pers_ID']) . "</Pers_ID>\n";
    $xml_output .= "\t\t<Email_ID>" . XML_Text($row['Email_ID']) . "</Email_ID>\n";
    $xml_output .= "\t\t<FZ_online_MA_ZC>" . XML_Text($row['FZ_online_MA_ZC']) . "</FZ_online_MA_ZC>\n";
    $xml_output .= "\t\t<TLA_Listenart>" . XML_Text($row['TLA_Listenart']) . "</TLA_Listenart>\n";
    $xml_output .= "\t\t<TLA_Datum>" . XML_Text($row['TLA_Datum']) . "</TLA_Datum>\n";
    $xml_output .= "\t\t<TLA_Zeit>" . XML_Text($row['TLA_Zeit']) . "</TLA_Zeit>\n";
    $xml_output .= "\t\t<TLA_IP>" . XML_Text($row['TLA_IP']) . "</TLA_IP>\n";   
    $xml_output .= "\t</Anforderung>\n"; 
    } 

$xml_output .= "</TLA>\n";

//Zeichensatz umwandeln

echo $xml_output; 

//Verbindung zur Datenbank trennen 
DisConn();
?>
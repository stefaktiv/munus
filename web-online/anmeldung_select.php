<?PHP 

require_once __DIR__ . "/init.inc.php";



//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)


header("Content-Type: text/xml; charset=UTF-8"); 



If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldungen", -1, "Falscher Zugangscode! Die Freizeitanmeldungen konnte nicht importiert werden!"); 
   die();
   }




Conn();

$stmt = $Conn->prepare("SELECT * FROM Anmeldung WHERE Anmeldung_importiert=0 ORDER BY Anmeldung_ID LIMIT 15");
$stmt->execute();

$xml_output = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n";

$xml_output .= "<Anmeldungen>\n"; 

for($x = 0 ; $x < $stmt->rowCount() ; $x++){ 
    $row = $stmt->fetch(PDO::FETCH_ASSOC); 
    $xml_output .= "\t<Anmeldung>\n"; 
    $xml_output .= "\t\t<Anmeldung_ID>" . XML_Text($row['Anmeldung_ID']) . "</Anmeldung_ID>\n";
    $xml_output .= "\t\t<Anmeldung_Datum>" . XML_Text($row['Anmeldung_Datum']) . "</Anmeldung_Datum>\n";
    $xml_output .= "\t\t<Anmeldung_IP>" . XML_Text($row['Anmeldung_IP']) . "</Anmeldung_IP>\n";
    $xml_output .= "\t\t<FZ_ID>" . XML_Text($row['FZ_ID']) . "</FZ_ID>\n";
    $xml_output .= "\t\t<Pers_Nachname>" . XML_Text($row['Pers_Nachname']) . "</Pers_Nachname>\n"; 
    $xml_output .= "\t\t<Pers_Vorname>" . XML_Text($row['Pers_Vorname']) . "</Pers_Vorname>\n";
    $xml_output .= "\t\t<Pers_Geburtsdatum>" . XML_Text($row['Pers_Geburtsdatum']) . "</Pers_Geburtsdatum>\n";
    $xml_output .= "\t\t<Pers_Geschlecht>" . XML_Text($row['Pers_Geschlecht']) . "</Pers_Geschlecht>\n";
    $xml_output .= "\t\t<Adr_Straße>" . XML_Text($row['Adr_Strasse']) . "</Adr_Straße>\n";
    $xml_output .= "\t\t<Adr_Nr_von>" . XML_Text($row['Adr_Nr_von']) . "</Adr_Nr_von>\n";
    $xml_output .= "\t\t<Adr_Nr_bis>" . XML_Text($row['Adr_Nr_bis']) . "</Adr_Nr_bis>\n";
    $xml_output .= "\t\t<Adr_Buchstabe>" . XML_Text($row['Adr_Buchstabe']) . "</Adr_Buchstabe>\n";
    $xml_output .= "\t\t<Adr_Zusatz>" . XML_Text($row['Adr_Zusatz']) . "</Adr_Zusatz>\n";
    $xml_output .= "\t\t<Adr_PLZ>" . XML_Text($row['Adr_PLZ']) . "</Adr_PLZ>\n";
    $xml_output .= "\t\t<Adr_Ort>" . XML_Text($row['Adr_Ort']) . "</Adr_Ort>\n";
    $xml_output .= "\t\t<Email_Adresse>" . XML_Text($row['Email_Adresse']) . "</Email_Adresse>\n";
    $xml_output .= "\t\t<Tel_Landesvorwahl>" . XML_Text($row['Tel_Landesvorwahl']) . "</Tel_Landesvorwahl>\n";
    $xml_output .= "\t\t<Tel_Vorwahl>" . XML_Text($row['Tel_Vorwahl']) . "</Tel_Vorwahl>\n";
    $xml_output .= "\t\t<Tel_Rufnummer>" . XML_Text($row['Tel_Rufnummer']) . "</Tel_Rufnummer>\n";
    $xml_output .= "\t\t<Handy_Landesvorwahl>" . XML_Text($row['Handy_Landesvorwahl']) . "</Handy_Landesvorwahl>\n";
    $xml_output .= "\t\t<Handy_Vorwahl>" . XML_Text($row['Handy_Vorwahl']) . "</Handy_Vorwahl>\n";
    $xml_output .= "\t\t<Handy_Rufnummer>" . XML_Text($row['Handy_Rufnummer']) . "</Handy_Rufnummer>\n";
    $xml_output .= "\t\t<Fax_Landesvorwahl>" . XML_Text($row['Fax_Landesvorwahl']) . "</Fax_Landesvorwahl>\n";
    $xml_output .= "\t\t<Fax_Vorwahl>" . XML_Text($row['Fax_Vorwahl']) . "</Fax_Vorwahl>\n";
    $xml_output .= "\t\t<Fax_Rufnummer>" . XML_Text($row['Fax_Rufnummer']) . "</Fax_Rufnummer>\n";
    $xml_output .= "\t\t<Pers_Religion>" . XML_Text($row['Pers_Religion']) . "</Pers_Religion>\n";
    $xml_output .= "\t\t<Anmeldung_Zusatz>" . XML_Text($row['Anmeldung_Zusatz']) . "</Anmeldung_Zusatz>\n";
    $xml_output .= "\t\t<Anmeldung_Info_von>" . XML_Text($row['Anmeldung_Info_von']) . "</Anmeldung_Info_von>\n";
    $xml_output .= "\t\t<Anmeldung_Zeit>" . XML_Text($row['Anmeldung_Zeit']) . "</Anmeldung_Zeit>\n";
    $xml_output .= "\t\t<XML_Anzahl_FZO>" . XML_Text($row['FZO_Anzahl']) . "</XML_Anzahl_FZO>\n";
    $xml_output .= "\t\t<XML_Gruppe>" . XML_Text($row['XML_Gruppe']) . "</XML_Gruppe>\n";
    $xml_output .= "\t\t<XML_Gruppenleiter>" . XML_Text($row['XML_Gruppenleiter']) . "</XML_Gruppenleiter>\n";
    $xml_output .= "\t\t<XML_Gruppenleiter_Code>" . XML_Text($row['XML_Gruppenleiter_Code']) . "</XML_Gruppenleiter_Code>\n";
    $xml_output .= "\t\t<XML_Gruppe_ID>" . XML_Text($row['XML_Gruppe_ID']) . "</XML_Gruppe_ID>\n";
    $xml_output .= "\t\t<Anmeldung_Quellinfo>" . XML_Text($row['Anmeldung_Quellinfo']) . "</Anmeldung_Quellinfo>\n";
    $xml_output .= "\t\t<XML_Geschwisterrabatt>" . XML_Text($row['XML_Geschwisterrabatt']) . "</XML_Geschwisterrabatt>\n";
    $xml_output .= "\t\t<XML_Optionsfeld_1>" . XML_Text($row['XML_Optionsfeld_1']) . "</XML_Optionsfeld_1>\n";    
    $xml_output .= "\t\t<XML_Optionsfeld_1_Beschr>" . XML_Text($row['XML_Optionsfeld_1_Beschr']) . "</XML_Optionsfeld_1_Beschr>\n";
    $xml_output .= "\t\t<XML_Optionsfeld_2>" . XML_Text($row['XML_Optionsfeld_2']) . "</XML_Optionsfeld_2>\n";    
    $xml_output .= "\t\t<XML_Optionsfeld_2_Beschr>" . XML_Text($row['XML_Optionsfeld_2_Beschr']) . "</XML_Optionsfeld_2_Beschr>\n";
    $xml_output .= "\t\t<XML_Optionsfeld_3>" . XML_Text($row['XML_Optionsfeld_3']) . "</XML_Optionsfeld_3>\n";    
    $xml_output .= "\t\t<XML_Optionsfeld_3_Beschr>" . XML_Text($row['XML_Optionsfeld_3_Beschr']) . "</XML_Optionsfeld_3_Beschr>\n";
    $xml_output .= "\t\t<Anmeldung_Browser>" . XML_Text($row['Anmeldung_Browser']) . "</Anmeldung_Browser>\n";
    $xml_output .= "\t\t<Anmeldung_Status_Person>" . XML_Text($row['Anmeldung_Status_Person']) . "</Anmeldung_Status_Person>\n";
    $xml_output .= "\t</Anmeldung>\n"; 
    } 

$xml_output .= "</Anmeldungen>\n";


echo $xml_output; 

//Verbindung zur Datenbank trennen 
DisConn();
?>
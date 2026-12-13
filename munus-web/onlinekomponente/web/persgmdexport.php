<?php

require_once __DIR__ . "/init.inc.php";


//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo ("<p>Fehler!<br>Es wurde ein falscher Zugangscode übergeben!<br><br>");
   Echo ("Bitte überprüfen Sie, ob der Link vollständig übernommen wurde.<br><br>");
   Echo ("Bitte wenden Sie sich direkt an " . h($VER_mittel) . ".</p>");
   die();
   }


Conn();

//Zuerst die vorher importierten Datensätze löschen, soweit diese vor mehr als 7 Tagen importiert wurden
$Datum=date('Y-m-d');
$Datum_arr=explode('-',$Datum);
$Datum2=Date("Y-m-d",mktime(0,0,0,$Datum_arr[1],$Datum_arr[2]-7,$Datum_arr[0]));
$Datum3=Date("Y-m-d",mktime(0,0,0,$Datum_arr[1],$Datum_arr[2]-28,$Datum_arr[0]));
$stmt = $Conn->prepare("DELETE FROM Gemeindemitarbeiter WHERE GM_importiert = -1 AND GM_importiert_am<:Datum2");
$stmt->execute(array(':Datum2' => $Datum2));
db_abfrage("DELETE FROM PersGmd_Mitarbeiter WHERE PersGmd_ID NOT IN (SELECT PersGmd_ID FROM Gemeindemitarbeiter)");

//Veraltete Datensätze auf unerledigt stellen
$stmt = $Conn->prepare("UPDATE Gemeindemitarbeiter SET GM_Status=4 WHERE GM_importiert = 0 AND GM_Status=0 AND GM_Link_letzte_Abfrage<:Datum3");
$stmt->execute(array(':Datum3' => $Datum3));

$stmt = $Conn->prepare("SELECT * FROM Gemeindemitarbeiter WHERE GM_importiert <> -1 AND GM_Status>0 ORDER BY GM_ID LIMIT 15");
$stmt->execute();


$xml_output = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n";

$xml_output .= "<Mitarbeiterdaten>\n";
$xml_output .= "\t<Rueckmeldung>1</Rueckmeldung>\n";
$xml_output .= "\t<Rueckmeldung_Klartext>Rückmeldungen gelesen</Rueckmeldung_Klartext>\n";

for($x = 0 ; $x <$stmt->rowCount() ; $x++){ 
    $row = $stmt->fetch(PDO::FETCH_ASSOC); 
    $xml_output .= "\t<Gemeindemitarbeiter>\n"; 
    $xml_output .= "\t\t<GM_ID>" . XML_Text($row['GM_ID']) . "</GM_ID>\n";
    $xml_output .= "\t\t<Pers_ID>" . XML_Text($row['Pers_ID']) . "</Pers_ID>\n";
    $xml_output .= "\t\t<Pers_Nachname>" . XML_Text($row['Pers_Nachname']) . "</Pers_Nachname>\n";
    $xml_output .= "\t\t<Pers_Geburtsname>" . XML_Text($row['Pers_Geburtsname']) . "</Pers_Geburtsname>\n";
    $xml_output .= "\t\t<Pers_Vorname>" . XML_Text($row['Pers_Vorname']) . "</Pers_Vorname>\n";
    $xml_output .= "\t\t<Pers_Vorname_Weitere>" . XML_Text($row['Pers_Vorname_Weitere']) . "</Pers_Vorname_Weitere>\n";
    $xml_output .= "\t\t<Pers_Geburtsdatum>" . XML_Text($row['Pers_Geburtsdatum']) . "</Pers_Geburtsdatum>\n";
    $xml_output .= "\t\t<Pers_Geburtsort>" . XML_Text($row['Pers_Geburtsort']) . "</Pers_Geburtsort>\n";
    $xml_output .= "\t\t<Pers_Geschlecht>" . XML_Text($row['Pers_Geschlecht']) . "</Pers_Geschlecht>\n";
    $xml_output .= "\t\t<Pers_Religion>" . XML_Text($row['Pers_Religion']) . "</Pers_Religion>\n";
    $xml_output .= "\t\t<Adr_ID>" . XML_Text($row['Adr_ID']) . "</Adr_ID>\n";
    $xml_output .= "\t\t<Adr_Strasse>" . XML_Text($row['Adr_Strasse']) . "</Adr_Strasse>\n";
    $xml_output .= "\t\t<Adr_Nr_von>" . XML_Text($row['Adr_Nr_von']) . "</Adr_Nr_von>\n";
    $xml_output .= "\t\t<Adr_Buchstabe>" . XML_Text($row['Adr_Buchstabe']) . "</Adr_Buchstabe>\n";
    $xml_output .= "\t\t<Adr_PLZ>" . XML_Text($row['Adr_PLZ']) . "</Adr_PLZ>\n";
    $xml_output .= "\t\t<Adr_Ort>" . XML_Text($row['Adr_Ort']) . "</Adr_Ort>\n";
    $xml_output .= "\t\t<Adr_Zusatz>" . XML_Text($row['Adr_Zusatz']) . "</Adr_Zusatz>\n";
    $xml_output .= "\t\t<Email_ID>" . XML_Text($row['Email_ID']) . "</Email_ID>\n";
    $xml_output .= "\t\t<Email_Adresse>" . XML_Text($row['Email_Adresse']) . "</Email_Adresse>\n";
    $xml_output .= "\t\t<Tel_ID>" . XML_Text($row['Tel_ID']) . "</Tel_ID>\n";
    $xml_output .= "\t\t<Tel_Landesvorwahl>" . XML_Text($row['Tel_Landesvorwahl']) . "</Tel_Landesvorwahl>\n";
    $xml_output .= "\t\t<Tel_Vorwahl>" . XML_Text($row['Tel_Vorwahl']) . "</Tel_Vorwahl>\n";
    $xml_output .= "\t\t<Tel_Rufnummer>" . XML_Text($row['Tel_Rufnummer']) . "</Tel_Rufnummer>\n";
    $xml_output .= "\t\t<Handy_ID>" . XML_Text($row['Handy_ID']) . "</Handy_ID>\n";
    $xml_output .= "\t\t<Handy_Landesvorwahl>" . XML_Text($row['Handy_Landesvorwahl']) . "</Handy_Landesvorwahl>\n";
    $xml_output .= "\t\t<Handy_Vorwahl>" . XML_Text($row['Handy_Vorwahl']) . "</Handy_Vorwahl>\n";
    $xml_output .= "\t\t<Handy_Rufnummer>" . XML_Text($row['Handy_Rufnummer']) . "</Handy_Rufnummer>\n";
    $xml_output .= "\t\t<Fax_ID>" . XML_Text($row['Fax_ID']) . "</Fax_ID>\n";
    $xml_output .= "\t\t<Fax_Landesvorwahl>" . XML_Text($row['Fax_Landesvorwahl']) . "</Fax_Landesvorwahl>\n";
    $xml_output .= "\t\t<Fax_Vorwahl>" . XML_Text($row['Fax_Vorwahl']) . "</Fax_Vorwahl>\n";
    $xml_output .= "\t\t<Fax_Rufnummer>" . XML_Text($row['Fax_Rufnummer']) . "</Fax_Rufnummer>\n";
    $xml_output .= "\t\t<Gmd_ID>" . XML_Text($row['Gmd_ID']) . "</Gmd_ID>\n";
    $xml_output .= "\t\t<Gmd_Name>" . XML_Text($row['Gmd_Name']) . "</Gmd_Name>\n";
    $xml_output .= "\t\t<Gmd_Ort>" . XML_Text($row['Gmd_Ort']) . "</Gmd_Ort>\n";
    $xml_output .= "\t\t<Gmd_Konfession>" . XML_Text($row['Gmd_Konfession']) . "</Gmd_Konfession>\n";
    $xml_output .= "\t\t<PersGmd_ID>" . XML_Text($row['PersGmd_ID']) . "</PersGmd_ID>\n";
    $xml_output .= "\t\t<GM_Link_ZC>" . XML_Text($row['GM_Link_ZC']) . "</GM_Link_ZC>\n";
    $xml_output .= "\t\t<GM_Link_letzte_Abfrage>" . XML_Text($row['GM_Link_letzte_Abfrage']) . "</GM_Link_letzte_Abfrage>\n";
    $xml_output .= "\t\t<GM_Link_letzte_Abfrage_durch>" . XML_Text($row['GM_Link_letzte_Abfrage_durch']) . "</GM_Link_letzte_Abfrage_durch>\n";
    $xml_output .= "\t\t<GM_Link_letzte_Abfrage_IP>" . XML_Text($row['GM_Link_letzte_Abfrage_IP']) . "</GM_Link_letzte_Abfrage_IP>\n";
    $xml_output .= "\t\t<GM_Link_bestaetigt_am>" . XML_Text($row['GM_Link_bestaetigt_am']) . "</GM_Link_bestaetigt_am>\n";
    $xml_output .= "\t\t<GM_Link_bestaetigt_IP>" . XML_Text($row['GM_Link_bestaetigt_IP']) . "</GM_Link_bestaetigt_IP>\n";
    $xml_output .= "\t\t<GM_Link_inaktuell_am>" . XML_Text($row['GM_Link_inaktuell_am']) . "</GM_Link_inaktuell_am>\n";
    $xml_output .= "\t\t<GM_Link_inaktuell_IP>" . XML_Text($row['GM_Link_inaktuell_IP']) . "</GM_Link_inaktuell_IP>\n";
    $xml_output .= "\t\t<GM_Status>" . XML_Text($row['GM_Status']) . "</GM_Status>\n";
    $xml_output .= "\t\t<GM_importiert>" . XML_Text($row['GM_importiert']) . "</GM_importiert>\n";
    $xml_output .= "\t\t<GM_importiert_am>" . XML_Text($row['GM_importiert_am']) . "</GM_importiert_am>\n";
    $xml_output .= "\t\t<GM_importiert_durch>" . XML_Text($row['GM_importiert_durch']) . "</GM_importiert_durch>\n";
    $xml_output .= "\t\t<GM_Timestamp>" . XML_Text($row['GM_Timestamp']) . "</GM_Timestamp>\n";
    // Aufgaben der Person in der Gemeinde (PersGmd_Mitarbeiter), auch online neu angelegte (PGMA_ID = 0)
    // und online beendete (PGMA_inaktuell = -1)
    $xml_output .= "\t\t<Aufgaben>\n";
    $aufgaben = db_abfrage("SELECT * FROM PersGmd_Mitarbeiter WHERE PersGmd_ID = ? ORDER BY PGMA_ID_online", array($row['PersGmd_ID']));
    while ($aufgabe = $aufgaben->fetch()) {
        $xml_output .= "\t\t\t<Aufgabe>\n";
        foreach (array("PGMA_ID_online", "PGMA_ID", "PersGmd_ID", "PGMA_Art", "PGMA_Funktion", "PGMA_Funktion_Freitext",
                       "PGMA_Beginn", "PGMA_Ende", "PGMA_inaktuell", "PGMA_Anlagedatum", "PGMA_online_angelegt_durch") as $spalte) {
            $xml_output .= "\t\t\t\t<" . $spalte . ">" . XML_Text($aufgabe[$spalte]) . "</" . $spalte . ">\n";
        }
        $xml_output .= "\t\t\t</Aufgabe>\n";
    }
    $xml_output .= "\t\t</Aufgaben>\n";
    $xml_output .= "\t</Gemeindemitarbeiter>\n"; 
    } 

$xml_output .= "</Mitarbeiterdaten>\n";


//Zeichensatz umwandeln

echo $xml_output; 

//Verbindung zur Datenbank trennen 
DisConn();

?>
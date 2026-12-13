<?PHP 

header('Content-Type: text/html; charset=utf-8');

require_once __DIR__ . "/init.inc.php";


//Kopf der XML-Rückgabeseite erstellen
$xml_output = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n";
$xml_output .= "<Gemeindemitarbeiter>\n";

//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   $xml_output .= "\t<Rueckmeldung>-1</Rueckmeldung>\n";
   $xml_output .= "\t<Rueckmeldung_Klartext>Falscher Zugangscode! Der Eintrag in der Tabelle Gemeindemitarbeiter konnte nicht erstellt werden!</Rueckmeldung_Klartext>\n";
   $xml_output .= "\t<PersGmd_ID>0</PersGmd_ID>\n";
   $xml_output .= "</Gemeindemitarbeiter>\n";

   //Zeichensatz umwandeln
   
   Echo $xml_output;
   die();
   }


//Variablen übernehmen
$Pers_ID = $_POST["Pers_ID"] ?? "";

$Pers_Nachname = $_POST["Pers_Nachname"] ?? "";
$Pers_Geburtsname = $_POST["Pers_Geburtsname"] ?? "";
$Pers_Vorname = $_POST["Pers_Vorname"] ?? "";
$Pers_Vorname_Weitere = $_POST["Pers_Vorname_Weitere"] ?? "";
$Pers_Geburtsdatum = Eingabe_Datum($_POST["Pers_Geburtsdatum"] ?? "");
$Pers_Geburtsort = $_POST["Pers_Geburtsort"] ?? "";
$Pers_Geschlecht = $_POST["Pers_Geschlecht"] ?? "";
$Pers_Religion = $_POST["Pers_Religion"] ?? "";
$Adr_ID = $_POST["Adr_ID"] ?? "";
$Adr_Strasse = $_POST["Adr_Strasse"] ?? "";
$Adr_Nr_von = $_POST["Adr_Nr_von"] ?? "";
$Adr_Buchstabe = $_POST["Adr_Buchstabe"] ?? "";
$Adr_PLZ = $_POST["Adr_PLZ"] ?? "";
$Adr_Ort = $_POST["Adr_Ort"] ?? "";
$Adr_Zusatz = $_POST["Adr_Zusatz"] ?? "";
$Email_ID = $_POST["Email_ID"] ?? "";
$Email_Adresse = $_POST["Email_Adresse"] ?? "";
$Tel_ID = $_POST["Tel_ID"] ?? "";
$Tel_Landesvorwahl = $_POST["Tel_Landesvorwahl"] ?? "";
$Tel_Vorwahl = $_POST["Tel_Vorwahl"] ?? "";
$Tel_Rufnummer = $_POST["Tel_Rufnummer"] ?? "";
$Handy_ID = $_POST["Handy_ID"] ?? "";
$Handy_Landesvorwahl = $_POST["Handy_Landesvorwahl"] ?? "";
$Handy_Vorwahl = $_POST["Handy_Vorwahl"] ?? "";
$Handy_Rufnummer = $_POST["Handy_Rufnummer"] ?? "";
$Fax_ID = $_POST["Fax_ID"] ?? "";
$Fax_Landesvorwahl = $_POST["Fax_Landesvorwahl"] ?? "";
$Fax_Vorwahl = $_POST["Fax_Vorwahl"] ?? "";
$Fax_Rufnummer = $_POST["Fax_Rufnummer"] ?? "";
$Gmd_ID = $_POST["Gmd_ID"] ?? "";
$Gmd_Name = $_POST["Gmd_Name"] ?? "";
$Gmd_Ort = $_POST["Gmd_Ort"] ?? "";
$Gmd_Konfession = $_POST["Gmd_Konfession"] ?? "";
$PersGmd_ID = $_POST["PersGmd_ID"] ?? "";
$PersGmd_Link_ZC = $_POST["PersGmd_Link_ZC"] ?? "";
$PersGmd_Link_letzte_Abfrage_durch_Vorname = $_POST["PersGmd_Link_letzte_Abfrage_durch_Vorname"] ?? "";
$PersGmd_Link_letzte_Abfrage_durch_Nachname = $_POST["PersGmd_Link_letzte_Abfrage_durch_Nachname"] ?? "";
                           
$PersGmd_Link_letzte_Abfrage = Date("Y") . "-" . Date("m") . "-" . Date("d");
$PersGmd_Link_letzte_Abfrage_durch = $PersGmd_Link_letzte_Abfrage_durch_Vorname . " " . $PersGmd_Link_letzte_Abfrage_durch_Nachname;
$IP_Nummer = $_SERVER['REMOTE_ADDR'];
 

//Datenbankverbindung herstellen
Conn();

//Zuerst einmal müssen die vorher eingetragenen Daten der Verbindung gelöscht werden
$stmt = $Conn->prepare('DELETE FROM Gemeindemitarbeiter WHERE PersGmd_ID = :PersGmd_ID');
$Erg = $stmt->execute(array(':PersGmd_ID' => $PersGmd_ID));

//Online angelegte, noch nicht übernommene Aufgaben einer früheren Abfrage verwerfen
db_abfrage('DELETE FROM PersGmd_Mitarbeiter WHERE PersGmd_ID = ? AND PGMA_ID = 0', array($PersGmd_ID));

//Jetzt wird der neue SQL-String zum einfügen der neuen Daten zusammengesetzt
$stmt = $Conn->prepare('INSERT INTO Gemeindemitarbeiter (' .
    'Pers_ID, ' .
    'Pers_Nachname, ' .
    'Pers_Geburtsname, ' .
    'Pers_Vorname, ' .
    'Pers_Vorname_Weitere, ' .
    'Pers_Geburtsdatum, ' .
    'Pers_Geburtsort, ' .
    'Pers_Geschlecht, ' .
    'Pers_Religion, ' .
    'Adr_ID, ' .
    'Adr_Strasse, ' .
    'Adr_Nr_von, ' .
    'Adr_Buchstabe, ' .
    'Adr_PLZ, ' .
    'Adr_Ort, ' .
    'Adr_Zusatz, ' .
    'Email_ID, ' .
    'Email_Adresse, ' .
    'Tel_ID, ' .
    'Tel_Landesvorwahl, ' .
    'Tel_Vorwahl, ' .
    'Tel_Rufnummer, ' .
    'Handy_ID, ' .
    'Handy_Landesvorwahl, ' .
    'Handy_Vorwahl, ' .
    'Handy_Rufnummer, ' .
    'Fax_ID, ' .
    'Fax_Landesvorwahl, ' .
    'Fax_Vorwahl, ' .
    'Fax_Rufnummer, ' .
    'Gmd_ID, ' .
    'Gmd_Name, ' .
    'Gmd_Ort, ' .
    'Gmd_Konfession, ' .
    'PersGmd_ID, ' .
    'GM_Link_ZC, ' .
    'GM_Link_letzte_Abfrage, ' . 
    'GM_Link_letzte_Abfrage_durch, ' .
    'GM_Link_letzte_Abfrage_IP) ' .
    'VALUES (:Pers_ID,'.
        ':Pers_Nachname,'.
        ':Pers_Geburtsname,'.
        ':Pers_Vorname,'.
        ':Pers_Vorname_Weitere,'.
        ':Pers_Geburtsdatum,'.
        ':Pers_Geburtsort,'.
        ':Pers_Geschlecht,'.
        ':Pers_Religion,'.
        ':Adr_ID,'.
        ':Adr_Strasse,'.
        ':Adr_Nr_von,'.
        ':Adr_Buchstabe,'.
        ':Adr_PLZ,'.
        ':Adr_Ort,'.
        ':Adr_Zusatz,'.
        ':Email_ID,'.
        ':Email_Adresse,'.
        ':Tel_ID,'.
        ':Tel_Landesvorwahl,'.
        ':Tel_Vorwahl,'.
        ':Tel_Rufnummer,'.
        ':Handy_ID,'.
        ':Handy_Landesvorwahl,'.
        ':Handy_Vorwahl,'.
        ':Handy_Rufnummer,'.
        ':Fax_ID,'.
        ':Fax_Landesvorwahl,'.
        ':Fax_Vorwahl,'.
        ':Fax_Rufnummer,'.
        ':Gmd_ID,'.
        ':Gmd_Name,'.
        ':Gmd_Ort,'.
        ':Gmd_Konfession,'.
        ':PersGmd_ID,'.
        ':PersGmd_Link_ZC,'.
        ':PersGmd_Link_letzte_Abfrage,'.
        ':PersGmd_Link_letzte_Abfrage_durch,'.
        ':IP_Nummer);');

try{ 
$Erg = $stmt->execute(array(
    ':Pers_ID' => $Pers_ID,
    ':Pers_Nachname' => $Pers_Nachname,
    ':Pers_Geburtsname' => $Pers_Geburtsname,
    ':Pers_Vorname' => $Pers_Vorname,
    ':Pers_Vorname_Weitere' => $Pers_Vorname_Weitere,
    ':Pers_Geburtsdatum' => $Pers_Geburtsdatum,
    ':Pers_Geburtsort' => $Pers_Geburtsort,
    ':Pers_Geschlecht' => $Pers_Geschlecht,
    ':Pers_Religion' => $Pers_Religion,
    ':Adr_ID' => $Adr_ID,
    ':Adr_Strasse' => $Adr_Strasse,
    ':Adr_Nr_von' => $Adr_Nr_von,
    ':Adr_Buchstabe' => $Adr_Buchstabe,
    ':Adr_PLZ' => $Adr_PLZ,
    ':Adr_Ort' => $Adr_Ort,
    ':Adr_Zusatz' => $Adr_Zusatz,
    ':Email_ID' => $Email_ID,
    ':Email_Adresse' => $Email_Adresse,
    ':Tel_ID' => $Tel_ID,
    ':Tel_Landesvorwahl' => $Tel_Landesvorwahl,
    ':Tel_Vorwahl' => $Tel_Vorwahl,
    ':Tel_Rufnummer' => $Tel_Rufnummer,
    ':Handy_ID' => $Handy_ID,
    ':Handy_Landesvorwahl' => $Handy_Landesvorwahl,
    ':Handy_Vorwahl' => $Handy_Vorwahl,
    ':Handy_Rufnummer' => $Handy_Rufnummer,
    ':Fax_ID' => $Fax_ID,
    ':Fax_Landesvorwahl' => $Fax_Landesvorwahl,
    ':Fax_Vorwahl' => $Fax_Vorwahl,
    ':Fax_Rufnummer' => $Fax_Rufnummer,
    ':Gmd_ID' => $Gmd_ID,
    ':Gmd_Name' => $Gmd_Name,
    ':Gmd_Ort' => $Gmd_Ort,
    ':Gmd_Konfession' => $Gmd_Konfession,
    ':PersGmd_ID' => $PersGmd_ID,
    ':PersGmd_Link_ZC' => $PersGmd_Link_ZC,
    ':PersGmd_Link_letzte_Abfrage' => $PersGmd_Link_letzte_Abfrage,
    ':PersGmd_Link_letzte_Abfrage_durch' => $PersGmd_Link_letzte_Abfrage_durch,
    ':IP_Nummer' => $IP_Nummer));

}
catch (Throwable $e)
{
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());

       $xml_output .= "\t<Rueckmeldung>-5</Rueckmeldung>\n";
       $xml_output .= "\t<Rueckmeldung_Klartext>Fehler beim Eintragen der Gemeindemitarbeit!</Rueckmeldung_Klartext>\n";
       $xml_output .= "\t<PersGmd_ID>0</PersGmd_ID>\n";
       $xml_output .= "</Gemeindemitarbeiter>\n";

       //Zeichensatz umwandeln
   
       Echo $xml_output;
       die();       
}


//Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
if ($Erg) {
          
          $ID = $Conn->lastInsertId();
    
          $xml_output .= "\t<Rueckmeldung>2</Rueckmeldung>\n";
          $xml_output .= "\t<Rueckmeldung_Klartext>Die Gemeindemitarbeit wurde erfolgreich unter der ID-Nr. " . $ID . " gespeichert!</Rueckmeldung_Klartext>\n";
          $xml_output .= "\t<PersGmd_ID>" . XML_Text($ID) . "</PersGmd_ID>\n";
          $xml_output .= "</Gemeindemitarbeiter>\n";

          //Zeichensatz umwandeln
   
          Echo $xml_output;
          die();

          }  

?>

<?PHP
/**
 * Abholen der Onlineanmeldungen durch die Verwaltung (Munus 2, Stufe A3).
 *
 * Liefert höchstens 15 Anmeldungen mit den gewählten Freizeitoptionen. Zur Gruppe kommen die
 * Angaben aus der Tabelle Ressourcen mit (Res_ID der Verwaltung und Zugangscode). IP-Adresse und
 * Browser werden nicht weitergegeben. Nach der Übernahme löscht die Verwaltung jede Anmeldung mit
 * anmeldung_delete.php.
 */

require_once __DIR__ . "/init.inc.php";

header("Content-Type: text/xml; charset=UTF-8");

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Anmeldungen", -1, "Falscher Zugangscode! Die Anmeldungen konnten nicht abgeholt werden.");
   die();
   }

Conn();

$felder = array('Anmeldung_ID', 'Anmeldung_ZC', 'Anmeldung_Datum', 'Anmeldung_Zeit', 'FZ_ID', 'Anmeldung_Status_Person',
                'Pers_Nachname', 'Pers_Vorname', 'Pers_Geburtsdatum', 'Pers_Geschlecht', 'Pers_Religion',
                'Adr_Strasse', 'Adr_Nr_von', 'Adr_Nr_bis', 'Adr_Buchstabe', 'Adr_Zusatz', 'Adr_PLZ', 'Adr_Ort',
                'Email_Adresse', 'Tel_Landesvorwahl', 'Tel_Vorwahl', 'Tel_Rufnummer',
                'Handy_Landesvorwahl', 'Handy_Vorwahl', 'Handy_Rufnummer', 'Fax_Landesvorwahl', 'Fax_Vorwahl', 'Fax_Rufnummer',
                'Anmeldung_Zusatz', 'Anmeldung_Info_von', 'Anmeldung_Quellinfo',
                'XML_Gruppe', 'XML_Gruppe_ID', 'XML_Gruppenleiter', 'XML_Gruppenleiter_Code', 'XML_Gruppenleiter_ID',
                'XML_Geschwisterrabatt', 'XML_Optionsfeld_1', 'XML_Optionsfeld_1_Beschr', 'XML_Optionsfeld_2',
                'XML_Optionsfeld_2_Beschr', 'XML_Optionsfeld_3', 'XML_Optionsfeld_3_Beschr');

$anmeldungen = $Conn->query("SELECT A.*, R.Res_ID AS Gruppe_Res_ID, R.Res_Zugangscode AS Gruppe_Zugangscode " .
                            "FROM Anmeldung A LEFT JOIN Ressourcen R ON R.Res_ID_intern = A.XML_Gruppe_ID AND A.XML_Gruppe_ID > 0 " .
                            "ORDER BY A.Anmeldung_ID LIMIT 15")->fetchAll(PDO::FETCH_ASSOC);
$optionen = $Conn->prepare("SELECT FZO_ID, FZO_Titel, Res_ID, Res_Titel FROM Anmeldung_Res WHERE Anmeldung_ID = :ID ORDER BY Anmeldung_Res_ID");

$xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<Anmeldungen>\n";
$xml .= "\t<Rueckmeldung>1</Rueckmeldung>\n\t<Rueckmeldung_Klartext>" . count($anmeldungen) . " Anmeldung(en)</Rueckmeldung_Klartext>\n";
foreach ($anmeldungen as $row)
   {
   $xml .= "\t<Anmeldung>\n";
   foreach ($felder as $feld)
      {
      $xml .= "\t\t<" . $feld . ">" . XML_Text($row[$feld] ?? "") . "</" . $feld . ">\n";
      }
   $xml .= "\t\t<Gruppe_Res_ID>" . XML_Text($row['Gruppe_Res_ID'] ?? "") . "</Gruppe_Res_ID>\n";
   $xml .= "\t\t<Gruppe_Zugangscode>" . XML_Text($row['Gruppe_Zugangscode'] ?? "") . "</Gruppe_Zugangscode>\n";
   $xml .= "\t\t<Optionen>\n";
   $optionen->execute(array(':ID' => $row['Anmeldung_ID']));
   foreach ($optionen->fetchAll(PDO::FETCH_ASSOC) as $option)
      {
      $xml .= "\t\t\t<Option>";
      foreach (array('FZO_ID', 'FZO_Titel', 'Res_ID', 'Res_Titel') as $feld)
         {
         $xml .= "<" . $feld . ">" . XML_Text($option[$feld]) . "</" . $feld . ">";
         }
      $xml .= "</Option>\n";
      }
   $xml .= "\t\t</Optionen>\n";
   $xml .= "\t</Anmeldung>\n";
   }
$xml .= "</Anmeldungen>\n";

echo $xml;

DisConn();

<?PHP 

require_once __DIR__ . "/init.inc.php";


//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Datenbankeinstellungen", -1, "Falscher Zugangscode! Der Eintrag in der Tabelle Datenbankeinstellungen konnte nicht erstellt werden!"); 
   die();
   }


$intDE_ID = $_POST["DE_ID"] ?? "";
$strDE_VER_Bezeichnung = $_POST["DE_VER_Bezeichnung"] ?? "";
$strDE_VER_Bezeichnung_mittel = $_POST["DE_VER_Bezeichnung_mittel"] ?? "";
$strDE_VER_Bezeichnung_kurz = $_POST["DE_VER_Bezeichnung_kurz"] ?? "";
$strAdr_Strasse = $_POST["Adr_Strasse"] ?? "";
$intAdr_Nr_von = $_POST["Adr_Nr_von"] ?? "";
$strAdr_Buchstabe = $_POST["Adr_Buchstabe"] ?? "";
$strAdr_PLZ = $_POST["Adr_PLZ"] ?? "";
$strAdr_Ort = $_POST["Adr_Ort"] ?? "";
$strTel_Vorwahl = $_POST["Tel_Vorwahl"] ?? "";
$strTel_Rufnummer = $_POST["Tel_Rufnummer"] ?? "";
$strFax_Vorwahl = $_POST["Fax_Vorwahl"] ?? "";
$strFax_Rufnummer = $_POST["Fax_Rufnummer"] ?? "";
$strEmail_Adresse = $_POST["Email_Adresse"] ?? "";
$strEmail_Adresse_Kassierer = $_POST["Email_Adresse_Kassierer"] ?? "";
$strDE_VER_URL = $_POST["DE_VER_URL"] ?? "";
$strDE_Online_URL = $_POST["DE_Online_URL"] ?? "";
$strDE_PersGmd_bestaetigen_URL = $_POST["DE_PersGmd_bestaetigen_URL"] ?? "";
$strDE_NLS_URL = $_POST["DE_NLS_URL"] ?? "";
$bDE_Pers_Religion_Anzeige = $_POST["DE_Pers_Religion_Anzeige"] ?? "";
$intDE_Format_Bestaetigungsmails = $_POST["DE_Format_Bestaetigungsmails"] ?? "";




//Datenbankverbindung herstellen
Conn();
  


//Prüfen, ob die Datenbankeinstellung schon online gespeichert ist
$intAnzahl = Prod_DCount($Conn, "DE_ID", "Datenbankeinstellungen", $intDE_ID);




//Fehler abfangen - die Datenbankeinstellungen war mehr als einmal gespeichert - dann jetzt alle Versionen löschen
IF  ($intAnzahl>1)
    {
    $stmt = $Conn->prepare('DELETE FROM Datenbankeinstellungen WHERE DE_ID=:DE_ID');
    $Erg = $stmt->execute(array(':DE_ID' => $intDE_ID));

    if ($Erg == FALSE)
       {
       Echo Funktion_XML_Ausgabe_Einzelwert("Datenbankeinstellungen", -2, "Die Datenbankeinstellung ist mehrfach online vorhanden - konnte aber nicht gelöscht werden!"); 
       die();
       }
    
    //Die Anzahl zurücksetzen
    $intAnzahl=0;      
    }




//Wenn die Datenbankeinstellungen noch nicht gespeichert war, dann jetzt eintragen
IF  ($intAnzahl==0)

    {
    
    //Jetzt wird der neue SQL-String zum einfuegen der neuen Daten zusammengesetzt
    $stmt = $Conn->prepare('INSERT INTO Datenbankeinstellungen (' . 
                           'DE_ID, ' .
                           'DE_VER_Bezeichnung, ' .
                           'DE_VER_Bezeichnung_mittel, ' .
                           'DE_VER_Bezeichnung_kurz, ' .
                           'Adr_Strasse, ' . 
                           'Adr_Nr_von, ' . 
                           'Adr_Buchstabe, ' .
                           'Adr_PLZ, ' .
                           'Adr_Ort, ' . 
                           'Tel_Vorwahl, ' .
                           'Tel_Rufnummer, ' .
                           'Fax_Vorwahl, ' . 
                           'Fax_Rufnummer, ' . 
                           'Email_Adresse, ' . 
                           'Email_Adresse_Kassierer, ' . 
                           'DE_VER_URL, ' . 
                           'DE_Online_URL, ' .
                           'DE_PersGmd_bestaetigen_URL, ' . 
                           'DE_NLS_URL, ' . 
                           'DE_Pers_Religion_Anzeige, ' . 
                           'DE_Format_Bestaetigungsmails) ' .
                       
                           'VALUES (' . 
                           ':DE_ID, ' .
                           ':DE_VER_Bezeichnung, ' .
                           ':DE_VER_Bezeichnung_mittel, ' .
                           ':DE_VER_Bezeichnung_kurz, ' .
                           ':Adr_Strasse, ' .
                           ':Adr_Nr_von, ' .
                           ':Adr_Buchstabe, ' .
                           ':Adr_PLZ, ' .
                           ':Adr_Ort, ' .
                           ':Tel_Vorwahl, ' .                           
                           ':Tel_Rufnummer, ' .                           
                           ':Fax_Vorwahl, ' .                           
                           ':Fax_Rufnummer, ' .                           
                           ':Email_Adresse, ' .                           
                           ':Email_Adresse_Kassierer, ' .                           
                           ':DE_VER_URL, ' .                           
                           ':DE_Online_URL, ' .                           
                           ':DE_PersGmd_bestaetigen_URL, ' .                           
                           ':DE_NLS_URL, ' .                           
                           ':DE_Pers_Religion_Anzeige, ' . 
                           ':DE_Format_Bestaetigungsmails);');

    
    //$stmt->debugDumpParams();
    
    try {
        $Erg = $stmt->execute(array(
        ':DE_ID' => $intDE_ID,
        ':DE_VER_Bezeichnung' => $strDE_VER_Bezeichnung,
        ':DE_VER_Bezeichnung_mittel' => $strDE_VER_Bezeichnung_mittel,
        ':DE_VER_Bezeichnung_kurz' => $strDE_VER_Bezeichnung_kurz,
        ':Adr_Strasse' => $strAdr_Strasse,
        ':Adr_Nr_von' => $intAdr_Nr_von,
        ':Adr_Buchstabe' => $strAdr_Buchstabe,
        ':Adr_PLZ' => $strAdr_PLZ,
        ':Adr_Ort' => $strAdr_Ort,
        ':Tel_Vorwahl' => $strTel_Vorwahl,
        ':Tel_Rufnummer' => $strTel_Rufnummer,
        ':Fax_Vorwahl' => $strFax_Vorwahl,
        ':Fax_Rufnummer' => $strFax_Rufnummer,
        ':Email_Adresse' => $strEmail_Adresse,
        ':Email_Adresse_Kassierer' => $strEmail_Adresse_Kassierer,
        ':DE_VER_URL' => $strDE_VER_URL,
        ':DE_Online_URL' => $strDE_Online_URL,
        ':DE_PersGmd_bestaetigen_URL' => $strDE_PersGmd_bestaetigen_URL,
        ':DE_NLS_URL' => $strDE_NLS_URL,
        ':DE_Pers_Religion_Anzeige' => $bDE_Pers_Religion_Anzeige,
        ':DE_Format_Bestaetigungsmails' => $intDE_Format_Bestaetigungsmails));
        
        //$stmt->debugDumpParams();
        }
        catch (Throwable $e)
        {
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
        Echo Funktion_XML_Ausgabe_Einzelwert("Datenbankeinstellungen", -3, "Fehler beim Eintragen der Datenbankeinstellung!"); 
        DisConn();
        die();
        }
    
    //Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
    if ($Erg) 
       {
       $ID = $Conn->lastInsertId();
    
       Echo Funktion_XML_Ausgabe_Einzelwert("Datenbankeinstellungen", 1, "Die Datenbankeinstellung wurde erfolgreich unter der ID-Nr. " . $ID . " gespeichert!"); 
       die();
       }  
    
    }





//Wenn die Datenbankeinstellung schon gespeichert war, dann jetzt updaten
IF  ($intAnzahl==1)
    {
    
    //Jetzt wird der neue SQL-String zum Aktualisieren Daten zur Freizeit zusammengesetzt
    $stmt = $Conn->prepare('UPDATE Datenbankeinstellungen SET ' . 
                           'DE_VER_Bezeichnung=:DE_VER_Bezeichnung, ' .
                           'DE_VER_Bezeichnung_mittel=:DE_VER_Bezeichnung_mittel, ' .
                           'DE_VER_Bezeichnung_kurz=:DE_VER_Bezeichnung_kurz, ' .
                           'Adr_Strasse=:Adr_Strasse, ' .
                           'Adr_Nr_von=:Adr_Nr_von, ' .
                           'Adr_Buchstabe=:Adr_Buchstabe, ' .
                           'Adr_PLZ=:Adr_PLZ, ' .
                           'Adr_Ort=:Adr_Ort, ' .
                           'Tel_Vorwahl=:Tel_Vorwahl, ' .
                           'Tel_Rufnummer=:Tel_Rufnummer, ' .
                           'Fax_Vorwahl=:Fax_Vorwahl, ' .
                           'Fax_Rufnummer=:Fax_Rufnummer, ' .
                           'Email_Adresse=:Email_Adresse, ' .
                           'Email_Adresse_Kassierer=:Email_Adresse_Kassierer, ' .
                           'DE_VER_URL=:DE_VER_URL, ' .
                           'DE_Online_URL=:DE_Online_URL, ' .
                           'DE_PersGmd_bestaetigen_URL=:DE_PersGmd_bestaetigen_URL, ' .
                           'DE_NLS_URL=:DE_NLS_URL, ' .
                           'DE_Pers_Religion_Anzeige=:DE_Pers_Religion_Anzeige, ' .
                           'DE_Format_Bestaetigungsmails=:DE_Format_Bestaetigungsmails ' .
                           'WHERE DE_ID=:DE_ID'
                           );
    
    
    
    //$stmt->debugDumpParams();
    
    try{
    $Erg = $stmt->execute(array(
        ':DE_VER_Bezeichnung' => $strDE_VER_Bezeichnung,
        ':DE_VER_Bezeichnung_mittel' => $strDE_VER_Bezeichnung_mittel,
        ':DE_VER_Bezeichnung_kurz' => $strDE_VER_Bezeichnung_kurz,
        ':Adr_Strasse' => $strAdr_Strasse,
        ':Adr_Nr_von' => $intAdr_Nr_von,
        ':Adr_Buchstabe' => $strAdr_Buchstabe,
        ':Adr_PLZ' => $strAdr_PLZ,
        ':Adr_Ort' => $strAdr_Ort,
        ':Tel_Vorwahl' => $strTel_Vorwahl,
        ':Tel_Rufnummer' => $strTel_Rufnummer,
        ':Fax_Vorwahl' => $strFax_Vorwahl,
        ':Fax_Rufnummer' => $strFax_Rufnummer,
        ':Email_Adresse' => $strEmail_Adresse,
        ':Email_Adresse_Kassierer' => $strEmail_Adresse_Kassierer,
        ':DE_VER_URL' => $strDE_VER_URL,
        ':DE_Online_URL' => $strDE_Online_URL,
        ':DE_PersGmd_bestaetigen_URL' => $strDE_PersGmd_bestaetigen_URL,
        ':DE_NLS_URL' => $strDE_NLS_URL,
        ':DE_Pers_Religion_Anzeige' => $bDE_Pers_Religion_Anzeige,
        ':DE_Format_Bestaetigungsmails' => $intDE_Format_Bestaetigungsmails,
        ':DE_ID' => $intDE_ID));
    }
    catch (Throwable $e)
    {
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    Echo Funktion_XML_Ausgabe_Einzelwert("Datenbankeinstellungen", -4, "Fehler beim Updaten der Datenbankeinstellung!"); 
    die();
    }

    //Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
    if ($Erg) 
       {
       Echo Funktion_XML_Ausgabe_Einzelwert("Datenbankeinstellungen", 2, "Die Datenbankeinstellung wurde erfolgreich aktualisiert!"); 
       die();
       }  

    }    



?>
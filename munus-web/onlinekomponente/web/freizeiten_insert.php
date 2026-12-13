<?PHP 

header('Content-Type: text/html; charset=utf-8');



require_once __DIR__ . "/init.inc.php";




//Erst einmal pruefen, ob der Zugangscode richtig ist



If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -1, "Falscher Zugangscode! Der Eintrag in der Tabelle Freizeiten konnte nicht erstellt werden!"); 
   die();
   }



//Variablen uebernehmen - FZ_online_Status_Person = nachtraeglich eingefuegt, daher ausserhalb der Reihenfolge
$FZ_Eintrag_intern = Date("Y") . "-" . Date("m") . "-" . Date("d");
//$FZ_IP_intern = $_SERVER['REMOTE_ADDR'];
$FZ_IP_intern = '0';
$FZ_Nutzer_intern = $_POST["Benutzername"] ?? "";
$VER_ID = $_POST["VER_ID"] ?? "";
$FZ_ID = $_POST["FZ_ID"] ?? "";
$FZ_Art = $_POST["FZ_Art"] ?? "";
$FZ_Ort = $_POST["FZ_Ort"] ?? "";
$FZ_Land = $_POST["FZ_Land"] ?? "";
$FZ_Alter_min = $_POST["FZ_Alter_min"] ?? "";
$FZ_Alter_max = $_POST["FZ_Alter_max"] ?? "";
$FZ_Beginn = Eingabe_Datum($_POST["FZ_Beginn"] ?? "");
$FZ_Ende = Eingabe_Datum($_POST["FZ_Ende"] ?? "");
$FZ_Preis = Eingabe_Dezimal($_POST["FZ_Preis"] ?? "");
$FZ_Anzahlung = Eingabe_Dezimal($_POST["FZ_Anzahlung"] ?? "");
$FZ_Mitarbeiterpreis = Eingabe_Dezimal($_POST["FZ_Mitarbeiterpreis"] ?? "");
$FZ_Fruehbucherrabatt = $_POST["FZ_Fruehbucherrabatt"] ?? "";
$FZ_Fruehbucherrabatt_Datum = Eingabe_Datum($_POST["FZ_Fruehbucherrabatt_Datum"] ?? "");
$FZ_Fruehbucherrabatt_Preis = Eingabe_Dezimal($_POST["FZ_Fruehbucherrabatt_Preis"] ?? "");
$FZ_TN_max = $_POST["FZ_TN_max"] ?? "";
$FZ_TN_min = $_POST["FZ_TN_min"] ?? "";
$FZ_TN_max_maennlich = $_POST["FZ_TN_max_maennlich"] ?? "";
$FZ_TN_max_weiblich = $_POST["FZ_TN_max_weiblich"] ?? "";
$FZ_online_Status_Person = $_POST["FZ_online_Status_Person"] ?? "";
$FZ_Titel = $_POST["FZ_Titel"] ?? "";
$FZ_Titel_Geschlecht = $_POST["FZ_Titel_Geschlecht"] ?? "";
$FZ_Leitung = $_POST["FZ_Leitung"] ?? "";
$FZ_Beschreibung = $_POST["FZ_Beschreibung"] ?? "";
$FZ_online_Mail_VER = $_POST["FZ_online_Mail_VER"] ?? "";
$FZ_online_Mail_TN = $_POST["FZ_online_Mail_TN"] ?? "";
$FZ_online_Gruppe = $_POST["FZ_online_Gruppe"] ?? "";
$FZ_online_Einzelanmeldung = $_POST["FZ_online_Einzelanmeldung"] ?? "";
$FZ_online_Gruppenanmeldung = $_POST["FZ_online_Gruppenanmeldung"] ?? "";
$FZ_online_Geschwisterrabatt = $_POST["FZ_online_Geschwisterrabatt"] ?? "";
$FZ_online_Optionsfeld_1 = $_POST["FZ_online_Optionsfeld_1"] ?? "";
$FZ_online_Optionsfeld_1_Beschr = $_POST["FZ_online_Optionsfeld_1_Beschr"] ?? "";
$FZ_online_Optionsfeld_2 = $_POST["FZ_online_Optionsfeld_2"] ?? "";
$FZ_online_Optionsfeld_2_Beschr = $_POST["FZ_online_Optionsfeld_2_Beschr"] ?? "";
$FZ_online_Optionsfeld_3 = $_POST["FZ_online_Optionsfeld_3"] ?? "";
$FZ_online_Optionsfeld_3_Beschr = $_POST["FZ_online_Optionsfeld_3_Beschr"] ?? "";
$FZ_online_Fahrgemeinschaften = $_POST["FZ_online_Fahrgemeinschaften"] ?? "";
$FZ_online_MA_ZC = $_POST["FZ_online_MA_ZC"] ?? "";
// Code für die Mitarbeiteranmeldung (leer = keine Mitarbeiteranmeldung), siehe docs/app.md
$FZ_online_MA_Code = Mitarbeitercode_normalisieren($_POST["FZ_online_MA_Code"] ?? "");
$FZ_online_Zusatztext_1 = $_POST["FZ_online_Zusatztext_1"] ?? "";
$FZ_online_Zusatztext_2 = $_POST["FZ_online_Zusatztext_2"] ?? "";
$FZ_online_Zusatztext_3 = $_POST["FZ_online_Zusatztext_3"] ?? "";
$FZ_online_Zusatztext_4 = $_POST["FZ_online_Zusatztext_4"] ?? "";
$FZ_online_Zusatztext_5 = $_POST["FZ_online_Zusatztext_5"] ?? "";
$FZ_online_Zusatztext_6 = $_POST["FZ_online_Zusatztext_6"] ?? "";
$FZ_online_entfernen = $_POST["xx"] ?? "";

$QF_Art = $_POST["QF_Art"] ?? 0;
$FZ_online_Pflichtfeldreduzierung = $_POST["FZ_online_Pflichtfeldreduzierung"] ?? 0;
$FZ_Status = $_POST["FZ_Status"] ?? 100;
$FZ_Titel_Zusatz = $_POST["FZ_Titel_Zusatz"] ?? "";
$FZ_Anreise = $_POST["FZ_Anreise"] ?? "";
$FZ_Leistungen = $_POST["FZ_Leistungen"] ?? "";
$FZ_Leistungen_extern = $_POST["FZ_Leistungen_extern"] ?? "";
$FZ_Logo = $_POST["FZ_Logo"] ?? 100;
$FZ_Anmeldeschluss = Eingabe_Datumzeit($_POST["FZ_Anmeldeschluss"] ?? "");
$FZ_online_URL_extern = $_POST["FZ_online_URL_extern"] ?? "";
$FZ_weitere_Veranstalter = $_POST["FZ_weitere_Veranstalter"] ?? 0;
$FZ_Profil = $_POST["FZ_Profil"] ?? 20;
$FZ_Preis_Info = $_POST["FZ_Preis_Info"] ?? "";
$FZ_separates_Konto = $_POST["FZ_separates_Konto"] ?? 0;





//Datenbankverbindung herstellen
Conn();
  
//Prüfen, ob die Freizeit schon online gespeichert ist
$intAnzahl = Prod_DCount($Conn, "FZ_ID", "Freizeiten", $FZ_ID);




//Fehler abfangen - die Freizeit war mehr als einmal gespeichert - dann jetzt alle Versionen löschen
IF  ($intAnzahl>1)
    {
    $stmt = $Conn->prepare('DELETE FROM Freizeiten WHERE FZ_ID=:FZ_ID');
    $Erg = $stmt->execute(array(':FZ_ID' => $FZ_ID));

    if ($Erg == FALSE)
       {
       Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -2, "Die Freizeit ist mehrfach online vorhanden - konnte aber nicht gelöscht werden!"); 
       DisConn();
       die();
       }
    
    //Die Anzahl zurücksetzen
    $intAnzahl=0;      
    }




//Wenn die Freizeit noch nicht gespeichert war, dann jetzt eintragen
IF  ($intAnzahl==0)
    {
     
    //Jetzt wird der neue SQL-String zum einfuegen der neuen Daten zusammengesetzt
    $stmt = $Conn->prepare('INSERT INTO Freizeiten (FZ_Eintrag_intern, ' .
            'FZ_IP_intern, ' .
            'FZ_Nutzer_intern, ' .
            'VER_ID, ' . 
            'FZ_ID, ' .
            'FZ_Art, ' .
            'FZ_Ort, ' .
            'FZ_Land, ' .
            'FZ_Alter_min, ' .
            'FZ_Alter_max, ' .
            'FZ_Beginn, ' .
            'FZ_Ende, ' .
            'FZ_Preis, ' .
            'FZ_Anzahlung, ' .
            'FZ_Mitarbeiterpreis, ' .
            'FZ_Fruehbucherrabatt, ' .
            'FZ_Fruehbucherrabatt_Datum, ' .
            'FZ_Fruehbucherrabatt_Preis, ' .
            'FZ_TN_max, ' .
            'FZ_TN_min, ' .
            'FZ_TN_max_maennlich, ' .
            'FZ_TN_max_weiblich, ' .
            'FZ_online_Status_Person, ' .
            'FZ_Titel, ' .
            'FZ_Titel_Geschlecht, ' .
            'FZ_Leitung, ' .
            'FZ_Beschreibung, ' .
            'FZ_online_Mail_VER, ' .
            'FZ_online_Mail_TN, ' .
            'FZ_online_Gruppe, ' .
            'FZ_online_Geschwisterrabatt, ' .
            'FZ_online_Optionsfeld_1, ' .
            'FZ_online_Optionsfeld_1_Beschr, ' .
            'FZ_online_Optionsfeld_2, ' .
            'FZ_online_Optionsfeld_2_Beschr, ' .
            'FZ_online_Optionsfeld_3, ' .
            'FZ_online_Optionsfeld_3_Beschr, ' .
            'FZ_online_Einzelanmeldung, ' .
            'FZ_online_Gruppenanmeldung, ' . 
            'FZ_online_Fahrgemeinschaften, ' .
            'FZ_online_MA_ZC, ' .
            'FZ_online_MA_Code, ' .
            'FZ_online_Zusatztext_1, ' .
            'FZ_online_Zusatztext_2, ' .
            'FZ_online_Zusatztext_3, ' .
            'FZ_online_Zusatztext_4, ' .
            'FZ_online_Zusatztext_5, ' .
            'FZ_online_Zusatztext_6, ' .
            'FZ_online_am, ' .
            'FZ_online_durch, ' .        
            'QF_Art, ' .
            'FZ_online_Pflichtfeldreduzierung, ' .        
            'FZ_Status, ' .        
            'FZ_Titel_Zusatz, ' .        
            'FZ_Anreise, ' .        
            'FZ_Leistungen, ' .        
            'FZ_Leistungen_extern, ' .        
            'FZ_Logo, ' .        
            'FZ_Anmeldeschluss, ' .        
            'FZ_online_URL_extern, ' .        
            'FZ_weitere_Veranstalter, ' .        
            'FZ_Profil, ' .        
            'FZ_Preis_Info, ' .        
            'FZ_separates_Konto) ' .
            'VALUES (:FZ_Eintrag_intern, ' .
                ':FZ_IP_intern, ' .
                ':FZ_Nutzer_intern, ' .
                ':VER_ID, ' .
                ':FZ_ID, ' .
                ':FZ_Art, ' .
                ':FZ_Ort, ' .
                ':FZ_Land, ' .
                ':FZ_Alter_min, ' .
                ':FZ_Alter_max, ' .
                ':FZ_Beginn, ' .
                ':FZ_Ende, ' .
                ':FZ_Preis, ' .
                ':FZ_Anzahlung, ' .
                ':FZ_Mitarbeiterpreis, ' .
                ':FZ_Fruehbucherrabatt, ' .
                ':FZ_Fruehbucherrabatt_Datum, ' .
                ':FZ_Fruehbucherrabatt_Preis, ' .
                ':FZ_TN_max, ' .
                ':FZ_TN_min, ' .
                ':FZ_TN_max_maennlich, ' .
                ':FZ_TN_max_weiblich, ' .
                ':FZ_online_Status_Person, ' .
                ':FZ_Titel, ' .
                ':FZ_Titel_Geschlecht, ' .
                ':FZ_Leitung, ' .            
                ':FZ_Beschreibung, ' .
                ':FZ_online_Mail_VER, ' .
                ':FZ_online_Mail_TN, ' .
                ':FZ_online_Gruppe, ' .
                ':FZ_online_Geschwisterrabatt, ' .
                ':FZ_online_Optionsfeld_1, ' .
                ':FZ_online_Optionsfeld_1_Beschr, ' .
                ':FZ_online_Optionsfeld_2, ' .
                ':FZ_online_Optionsfeld_2_Beschr, ' .
                ':FZ_online_Optionsfeld_3, ' .
                ':FZ_online_Optionsfeld_3_Beschr, ' .
                ':FZ_online_Einzelanmeldung, ' .
                ':FZ_online_Gruppenanmeldung, ' .
                ':FZ_online_Fahrgemeinschaften, ' .
                ':FZ_online_MA_ZC, ' .
                ':FZ_online_MA_Code, ' .
                ':FZ_online_Zusatztext_1, ' .
                ':FZ_online_Zusatztext_2, ' .
                ':FZ_online_Zusatztext_3, ' .
                ':FZ_online_Zusatztext_4, ' .
                ':FZ_online_Zusatztext_5, ' .
                ':FZ_online_Zusatztext_6, ' .
                ':FZ_online_am, ' .
                ':FZ_online_durch, ' .
                ':QF_Art, ' .            
                ':FZ_online_Pflichtfeldreduzierung, ' .
                ':FZ_Status, ' .
                ':FZ_Titel_Zusatz, ' .            
                ':FZ_Anreise, ' .            
                ':FZ_Leistungen, ' .            
                ':FZ_Leistungen_extern, ' .            
                ':FZ_Logo, ' .
                ':FZ_Anmeldeschluss, ' .            
                ':FZ_online_URL_extern, ' .
                ':FZ_weitere_Veranstalter, ' .            
                ':FZ_Profil, ' .                        
                ':FZ_Preis_Info, ' .
                ':FZ_separates_Konto);');

    try{
    $Erg = $stmt->execute(array(
        ':FZ_Eintrag_intern' => $FZ_Eintrag_intern,
        ':FZ_IP_intern' => $FZ_IP_intern,
        ':FZ_Nutzer_intern' => $FZ_Nutzer_intern,
        ':VER_ID' => $VER_ID,
        ':FZ_ID' => $FZ_ID,
        ':FZ_Art' => $FZ_Art,
        ':FZ_Ort' => $FZ_Ort,
        ':FZ_Land' => $FZ_Land,
        ':FZ_Alter_min' => $FZ_Alter_min,
        ':FZ_Alter_max' => $FZ_Alter_max,
        ':FZ_Beginn' => $FZ_Beginn,
        ':FZ_Ende' => $FZ_Ende,
        ':FZ_Preis' => $FZ_Preis,
        ':FZ_Anzahlung' => $FZ_Anzahlung,
        ':FZ_Mitarbeiterpreis' => $FZ_Mitarbeiterpreis,
        ':FZ_Fruehbucherrabatt' => $FZ_Fruehbucherrabatt,
        ':FZ_Fruehbucherrabatt_Datum' => $FZ_Fruehbucherrabatt_Datum,
        ':FZ_Fruehbucherrabatt_Preis' => $FZ_Fruehbucherrabatt_Preis,
        ':FZ_TN_max' => $FZ_TN_max,
        ':FZ_TN_min' => $FZ_TN_min,
        ':FZ_TN_max_maennlich' => $FZ_TN_max_maennlich,
        ':FZ_TN_max_weiblich' => $FZ_TN_max_weiblich,
        ':FZ_online_Status_Person' => $FZ_online_Status_Person,
        ':FZ_Titel' => $FZ_Titel,
        ':FZ_Titel_Geschlecht' => $FZ_Titel_Geschlecht,
        ':FZ_Leitung' => $FZ_Leitung,
        ':FZ_Beschreibung' => $FZ_Beschreibung,
        ':FZ_online_Mail_VER' => $FZ_online_Mail_VER,
        ':FZ_online_Mail_TN' => $FZ_online_Mail_TN,
        ':FZ_online_Gruppe' => $FZ_online_Gruppe,
        ':FZ_online_Geschwisterrabatt' => $FZ_online_Geschwisterrabatt,
        ':FZ_online_Optionsfeld_1' => $FZ_online_Optionsfeld_1,
        ':FZ_online_Optionsfeld_1_Beschr' => $FZ_online_Optionsfeld_1_Beschr,
        ':FZ_online_Optionsfeld_2' => $FZ_online_Optionsfeld_2,
        ':FZ_online_Optionsfeld_2_Beschr' => $FZ_online_Optionsfeld_2_Beschr,
        ':FZ_online_Optionsfeld_3' => $FZ_online_Optionsfeld_3,
        ':FZ_online_Optionsfeld_3_Beschr' => $FZ_online_Optionsfeld_3_Beschr,
        ':FZ_online_Einzelanmeldung' => $FZ_online_Einzelanmeldung,
        ':FZ_online_Gruppenanmeldung' => $FZ_online_Gruppenanmeldung,
        ':FZ_online_Fahrgemeinschaften' => $FZ_online_Fahrgemeinschaften,
        ':FZ_online_MA_ZC' => $FZ_online_MA_ZC,
        ':FZ_online_MA_Code' => $FZ_online_MA_Code,
        ':FZ_online_Zusatztext_1' => $FZ_online_Zusatztext_1,
        ':FZ_online_Zusatztext_2' => $FZ_online_Zusatztext_2,
        ':FZ_online_Zusatztext_3' => $FZ_online_Zusatztext_3,
        ':FZ_online_Zusatztext_4' => $FZ_online_Zusatztext_4,
        ':FZ_online_Zusatztext_5' => $FZ_online_Zusatztext_5,
        ':FZ_online_Zusatztext_6' => $FZ_online_Zusatztext_6,
        ':FZ_online_am' => $FZ_Eintrag_intern,
        ':FZ_online_durch' => $FZ_Nutzer_intern,
        ':QF_Art' => $QF_Art,
        ':FZ_online_Pflichtfeldreduzierung' => $FZ_online_Pflichtfeldreduzierung,
        ':FZ_Status' => $FZ_Status,
        ':FZ_Titel_Zusatz' => $FZ_Titel_Zusatz,
        ':FZ_Anreise' => $FZ_Anreise,
        ':FZ_Leistungen' => $FZ_Leistungen,
        ':FZ_Leistungen_extern' => $FZ_Leistungen_extern,
        ':FZ_Logo' => $FZ_Logo,
        ':FZ_Anmeldeschluss' => $FZ_Anmeldeschluss,
        ':FZ_online_URL_extern' => $FZ_online_URL_extern,
        ':FZ_weitere_Veranstalter' => $FZ_weitere_Veranstalter,
        ':FZ_Profil' => $FZ_Profil,
        ':FZ_Preis_Info' => $FZ_Preis_Info,
        ':FZ_separates_Konto' => $FZ_separates_Konto));
    }
    catch (Throwable $e)
    {
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -3, "Fehler beim Eintragen der Freizeit!"); 
    DisConn();
    die();
    }

    //Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
    IF ($Erg) 
       {
       $ID = $Conn->lastInsertId();
       
       Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", 1, "Die Freizeit wurde erfolgreich unter der ID-Nr. " . $ID . " gespeichert!", $ID); 
       DisConn();
       die();
       }  

    }


//Wenn die Freizeit schon gespeichert war, dann jetzt updaten
IF  ($intAnzahl==1)
    {
    
    //Jetzt wird der neue SQL-String zum Aktualisieren Daten zur Freizeit zusammengesetzt
    $stmt = $Conn->prepare('UPDATE Freizeiten SET FZ_Eintrag_intern=:FZ_Eintrag_intern, ' .
                                                 'FZ_IP_intern=:FZ_IP_intern, ' .
                                                 'FZ_Nutzer_intern=:FZ_Nutzer_intern, ' .
                                                 'VER_ID=:VER_ID, ' . 
                                                 'FZ_Art=:FZ_Art, ' .
                                                 'FZ_Ort=:FZ_Ort, ' .
                                                 'FZ_Land=:FZ_Land, ' .
                                                 'FZ_Alter_min=:FZ_Alter_min, ' .
                                                 'FZ_Alter_max=:FZ_Alter_max, ' .
                                                 'FZ_Beginn=:FZ_Beginn, ' .
                                                 'FZ_Ende=:FZ_Ende, ' .
                                                 'FZ_Preis=:FZ_Preis, ' .
                                                 'FZ_Anzahlung=:FZ_Anzahlung, ' .
                                                 'FZ_Mitarbeiterpreis=:FZ_Mitarbeiterpreis, ' .
                                                 'FZ_Fruehbucherrabatt=:FZ_Fruehbucherrabatt, ' .
                                                 'FZ_Fruehbucherrabatt_Datum=:FZ_Fruehbucherrabatt_Datum, ' .
                                                 'FZ_Fruehbucherrabatt_Preis=:FZ_Fruehbucherrabatt_Preis, ' .
                                                 'FZ_TN_max=:FZ_TN_max, ' .
                                                 'FZ_TN_min=:FZ_TN_min, ' .
                                                 'FZ_TN_max_maennlich=:FZ_TN_max_maennlich, ' .
                                                 'FZ_TN_max_weiblich=:FZ_TN_max_weiblich, ' .
                                                 'FZ_online_Status_Person=:FZ_online_Status_Person, ' .
                                                 'FZ_Titel=:FZ_Titel, ' .
                                                 'FZ_Titel_Geschlecht=:FZ_Titel_Geschlecht, ' .
                                                 'FZ_Leitung=:FZ_Leitung, ' .
                                                 'FZ_Beschreibung=:FZ_Beschreibung, ' .
                                                 'FZ_online_Mail_VER=:FZ_online_Mail_VER, ' .
                                                 'FZ_online_Mail_TN=:FZ_online_Mail_TN, ' .
                                                 'FZ_online_Gruppe=:FZ_online_Gruppe, ' .
                                                 'FZ_online_Geschwisterrabatt=:FZ_online_Geschwisterrabatt, ' .
                                                 'FZ_online_Optionsfeld_1=:FZ_online_Optionsfeld_1, ' .
                                                 'FZ_online_Optionsfeld_1_Beschr=:FZ_online_Optionsfeld_1_Beschr, ' .
                                                 'FZ_online_Optionsfeld_2=:FZ_online_Optionsfeld_2, ' .
                                                 'FZ_online_Optionsfeld_2_Beschr=:FZ_online_Optionsfeld_2_Beschr, ' .
                                                 'FZ_online_Optionsfeld_3=:FZ_online_Optionsfeld_3, ' .
                                                 'FZ_online_Optionsfeld_3_Beschr=:FZ_online_Optionsfeld_3_Beschr, ' .
                                                 'FZ_online_Einzelanmeldung=:FZ_online_Einzelanmeldung, ' .
                                                 'FZ_online_Gruppenanmeldung=:FZ_online_Gruppenanmeldung, ' . 
                                                 'FZ_online_Fahrgemeinschaften=:FZ_online_Fahrgemeinschaften, ' .
                                                 'FZ_online_MA_ZC=:FZ_online_MA_ZC, ' .
                                                 'FZ_online_MA_Code=:FZ_online_MA_Code, ' .
                                                 'FZ_online_Zusatztext_1=:FZ_online_Zusatztext_1, ' .
                                                 'FZ_online_Zusatztext_2=:FZ_online_Zusatztext_2, ' .
                                                 'FZ_online_Zusatztext_3=:FZ_online_Zusatztext_3, ' .
                                                 'FZ_online_Zusatztext_4=:FZ_online_Zusatztext_4, ' .
                                                 'FZ_online_Zusatztext_5=:FZ_online_Zusatztext_5, ' .
                                                 'FZ_online_Zusatztext_6=:FZ_online_Zusatztext_6, ' .
                                                 'FZ_online_am=:FZ_online_am, ' .
                                                 'FZ_online_durch=:FZ_online_durch, ' .        
                                                 'QF_Art=:QF_Art, ' .
                                                 'FZ_online_Pflichtfeldreduzierung=:FZ_online_Pflichtfeldreduzierung, ' .        
                                                 'FZ_Status=:FZ_Status, ' .        
                                                 'FZ_Titel_Zusatz=:FZ_Titel_Zusatz, ' .        
                                                 'FZ_Anreise=:FZ_Anreise, ' .        
                                                 'FZ_Leistungen=:FZ_Leistungen, ' .        
                                                 'FZ_Leistungen_extern=:FZ_Leistungen_extern, ' .        
                                                 'FZ_Logo=:FZ_Logo, ' .        
                                                 'FZ_Anmeldeschluss=:FZ_Anmeldeschluss, ' .        
                                                 'FZ_online_URL_extern=:FZ_online_URL_extern, ' .        
                                                 'FZ_weitere_Veranstalter=:FZ_weitere_Veranstalter, ' .        
                                                 'FZ_Profil=:FZ_Profil, ' .        
                                                 'FZ_Preis_Info=:FZ_Preis_Info, ' .        
                                                 'FZ_separates_Konto=:FZ_separates_Konto ' .
                                                 'WHERE FZ_ID=' . $FZ_ID
                                        );
    
    
    
    try{
    $Erg = $stmt->execute(array(
        ':FZ_Eintrag_intern' => $FZ_Eintrag_intern,
        ':FZ_IP_intern' => $FZ_IP_intern,
        ':FZ_Nutzer_intern' => $FZ_Nutzer_intern,
        ':VER_ID' => $VER_ID,
        ':FZ_Art' => $FZ_Art,
        ':FZ_Ort' => $FZ_Ort,
        ':FZ_Land' => $FZ_Land,
        ':FZ_Alter_min' => $FZ_Alter_min,
        ':FZ_Alter_max' => $FZ_Alter_max,
        ':FZ_Beginn' => $FZ_Beginn,
        ':FZ_Ende' => $FZ_Ende,
        ':FZ_Preis' => $FZ_Preis,
        ':FZ_Anzahlung' => $FZ_Anzahlung,
        ':FZ_Mitarbeiterpreis' => $FZ_Mitarbeiterpreis,
        ':FZ_Fruehbucherrabatt' => $FZ_Fruehbucherrabatt,
        ':FZ_Fruehbucherrabatt_Datum' => $FZ_Fruehbucherrabatt_Datum,
        ':FZ_Fruehbucherrabatt_Preis' => $FZ_Fruehbucherrabatt_Preis,
        ':FZ_TN_max' => $FZ_TN_max,
        ':FZ_TN_min' => $FZ_TN_min,
        ':FZ_TN_max_maennlich' => $FZ_TN_max_maennlich,
        ':FZ_TN_max_weiblich' => $FZ_TN_max_weiblich,
        ':FZ_online_Status_Person' => $FZ_online_Status_Person,
        ':FZ_Titel' => $FZ_Titel,
        ':FZ_Titel_Geschlecht' => $FZ_Titel_Geschlecht,
        ':FZ_Leitung' => $FZ_Leitung,
        ':FZ_Beschreibung' => $FZ_Beschreibung,
        ':FZ_online_Mail_VER' => $FZ_online_Mail_VER,
        ':FZ_online_Mail_TN' => $FZ_online_Mail_TN,
        ':FZ_online_Gruppe' => $FZ_online_Gruppe,
        ':FZ_online_Geschwisterrabatt' => $FZ_online_Geschwisterrabatt,
        ':FZ_online_Optionsfeld_1' => $FZ_online_Optionsfeld_1,
        ':FZ_online_Optionsfeld_1_Beschr' => $FZ_online_Optionsfeld_1_Beschr,
        ':FZ_online_Optionsfeld_2' => $FZ_online_Optionsfeld_2,
        ':FZ_online_Optionsfeld_2_Beschr' => $FZ_online_Optionsfeld_2_Beschr,
        ':FZ_online_Optionsfeld_3' => $FZ_online_Optionsfeld_3,
        ':FZ_online_Optionsfeld_3_Beschr' => $FZ_online_Optionsfeld_3_Beschr,
        ':FZ_online_Einzelanmeldung' => $FZ_online_Einzelanmeldung,
        ':FZ_online_Gruppenanmeldung' => $FZ_online_Gruppenanmeldung,
        ':FZ_online_Fahrgemeinschaften' => $FZ_online_Fahrgemeinschaften,
        ':FZ_online_MA_ZC' => $FZ_online_MA_ZC,
        ':FZ_online_MA_Code' => $FZ_online_MA_Code,
        ':FZ_online_Zusatztext_1' => $FZ_online_Zusatztext_1,
        ':FZ_online_Zusatztext_2' => $FZ_online_Zusatztext_2,
        ':FZ_online_Zusatztext_3' => $FZ_online_Zusatztext_3,
        ':FZ_online_Zusatztext_4' => $FZ_online_Zusatztext_4,
        ':FZ_online_Zusatztext_5' => $FZ_online_Zusatztext_5,
        ':FZ_online_Zusatztext_6' => $FZ_online_Zusatztext_6,
        ':FZ_online_am' => $FZ_Eintrag_intern,
        ':FZ_online_durch' => $FZ_Nutzer_intern,
        ':QF_Art' => $QF_Art,
        ':FZ_online_Pflichtfeldreduzierung' => $FZ_online_Pflichtfeldreduzierung,
        ':FZ_Status' => $FZ_Status,
        ':FZ_Titel_Zusatz' => $FZ_Titel_Zusatz,
        ':FZ_Anreise' => $FZ_Anreise,
        ':FZ_Leistungen' => $FZ_Leistungen,
        ':FZ_Leistungen_extern' => $FZ_Leistungen_extern,
        ':FZ_Logo' => $FZ_Logo,
        ':FZ_Anmeldeschluss' => $FZ_Anmeldeschluss,
        ':FZ_online_URL_extern' => $FZ_online_URL_extern,
        ':FZ_weitere_Veranstalter' => $FZ_weitere_Veranstalter,
        ':FZ_Profil' => $FZ_Profil,
        ':FZ_Preis_Info' => $FZ_Preis_Info,
        ':FZ_separates_Konto' => $FZ_separates_Konto));
    }
    catch (Throwable $e)
    {
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", -4, "Fehler beim Updaten der Freizeit!"); 
    DisConn();
    die();
    }

    //Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
    if ($Erg) 
       {
       Echo Funktion_XML_Ausgabe_Einzelwert("Freizeiten", 2, "Die Freizeit wurde erfolgreich aktualisiert!"); 
       DisConn();
       die();
       }  

    }    
    



?>

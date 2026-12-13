<?PHP 

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Ressourcen", -1, "Falscher Zugangscode! Die Ressourcen konnten nicht in die Tabelle eingetragen werden!"); 
   die();
   }



// 1 = Neu mit FZ_ID (Alt 5)
// 2 = Neu mit FZO_ID (Alt 6)
$Aufrufart = $_GET["Aufrufart"] ?? "";

$Res_Nutzer_intern = $_POST["Benutzer"] ?? "";
$Res_ID = $_POST["RES_ID"] ?? "";
$FZO_ID = $_POST["FZO_ID"] ?? "";
$FZ_ID = $_POST["FZ_ID"] ?? "";
$Pers_ID = $_POST["Pers_ID"] ?? "";
$Pers_Emailadresse = $_POST["Pers_Emailadresse"] ?? "";
$Gmd_ID = $_POST["Gmd_ID"] ?? "";
$JUR_ID = $_POST["JUR_ID"] ?? "";
$XML_ID = $_POST["XML_ID"] ?? "";
$Res_Sortierung = $_POST["Res_Sortierung"] ?? "";
$Res_Zielgruppe = $_POST["Res_Zielgruppe"] ?? "";
$Res_Zugangscode = $_POST["Res_Zugangscode"] ?? "";
$Res_nur_maennlich = $_POST["Res_nur_maennlich"] ?? "";
$Res_nur_weiblich = $_POST["Res_nur_weiblich"] ?? "";
$Res_Kategorie = $_POST["Res_Kategorie"] ?? "";
$Res_Titel = $_POST["Res_Titel"] ?? "";
$Res_Beschreibung = $_POST["Res_Beschreibung"] ?? "";
$Res_Buchung = $_POST["Res_Buchung"] ?? "";
$Res_Buchung_Betrag = Eingabe_Dezimal($_POST["Res_Buchung_Betrag"] ?? "");


//Datenbankverbindung herstellen
Conn();



//Prüfen, ob die Ressource schon online gespeichert ist
$intAnzahl = Prod_DCount($Conn, "Res_ID", "Ressourcen", $Res_ID);


//Fehler abfangen - die Ressource war mehr als einmal gespeichert - dann jetzt alle Versionen löschen
IF  ($intAnzahl>1)
    {
    $stmt = $Conn->prepare('DELETE FROM Ressourcen WHERE Res_ID=:Res_ID');
    $Erg = $stmt->execute(array(':Res_ID' => $Res_ID));

    if ($Erg == FALSE)
       {
       Echo Funktion_XML_Ausgabe_Einzelwert("Ressourcen", -2, "Die Ressource ist mehrfach online vorhanden - konnte aber nicht gelöscht werden!"); 
       DisConn();
       die();
       }
    
    //Die Anzahl zurücksetzen
    $intAnzahl=0;      
    }




//Wenn die Ressource noch nicht gespeichert war, dann jetzt eintragen
IF  ($intAnzahl==0)
    {
    
    //Jetzt wird der neue SQL-String zum einfügen der neuen Daten zusammengesetzt
    $stmt = $Conn->prepare('INSERT INTO Ressourcen (Res_Eintrag_intern, Res_Nutzer_intern, ' . 
            'Res_ID, FZO_ID, FZ_ID, Pers_ID, Pers_Emailadresse, Gmd_ID, XML_ID, Res_Sortierung, Res_Zielgruppe, Res_Zugangscode, ' .
            'Res_nur_maennlich, Res_nur_weiblich, Res_Kategorie, Res_Titel, Res_Beschreibung, ' .
            'Res_Buchung, Res_Buchung_Betrag, Res_importiert) ' .
            'VALUES (:Res_hochgeladen_am,'.
                    ':Res_Nutzer_intern,'.
                    ':Res_ID,'.
                    ':FZO_ID,'.
                    ':FZ_ID,'.
                    ':Pers_ID,'.
                    ':Pers_Emailadresse,'.
                    ':Gmd_ID,'.
                    ':XML_ID,'.
                    ':Res_Sortierung,'.
                    ':Res_Zielgruppe,'.
                    ':Res_Zugangscode,'.
                    ':Res_nur_maennlich,'.
                    ':Res_nur_weiblich,'.
                    ':Res_Kategorie,'.
                    ':Res_Titel,'.
                    ':Res_Beschreibung,'.
                    ':Res_Buchung,'.
                    ':Res_Buchung_Betrag,'.
                    -1 . ');');

    $Erg = $stmt->execute(array(
                    ':Res_hochgeladen_am' => date("Y-m-d"),
                    ':Res_Nutzer_intern' => $Res_Nutzer_intern,
                    ':Res_ID' => $Res_ID,
                    ':FZO_ID' => $FZO_ID,
                    ':FZ_ID' => $FZ_ID,
                    ':Pers_ID' => $Pers_ID,
                    ':Pers_Emailadresse' => $Pers_Emailadresse,
                    ':Gmd_ID' => $Gmd_ID,
                    ':XML_ID' => $XML_ID,
                    ':Res_Sortierung' => $Res_Sortierung,
                    ':Res_Zielgruppe' => $Res_Zielgruppe,
                    ':Res_Zugangscode' => $Res_Zugangscode,
                    ':Res_nur_maennlich' => $Res_nur_maennlich,
                    ':Res_nur_weiblich' => $Res_nur_weiblich,
                    ':Res_Kategorie' => $Res_Kategorie,
                    ':Res_Titel' => $Res_Titel,
                    ':Res_Beschreibung' => $Res_Beschreibung,
                    ':Res_Buchung' => $Res_Buchung,
                    ':Res_Buchung_Betrag' => $Res_Buchung_Betrag));

    //Prüfen, ob der SQL-String erfolgreich ausgeführt wurde - falls ja, Erfolgsmeldung  
    IF ($Erg) 
       {
       $ID = $Conn->lastInsertId();
       ECHO Funktion_XML_Ausgabe_Einzelwert("Ressourcen", 1, "Die Ressource wurde erfolgreich unter der ID-Nr. $ID gespeichert!");
       } 
       ELSE
       {
       ECHO Funktion_XML_Ausgabe_Einzelwert("Ressourcen", -3, "Die Ressource konnte nicht gespeichert werden!");
       }    

    } 



//Wenn die Ressource schon gespeichert war, dann jetzt updaten
IF  ($intAnzahl==1)
    {
        //Jetzt wird der neue SQL-String zum einfügen der neuen Daten zusammengesetzt
    $stmt = $Conn->prepare('UPDATE Ressourcen SET ' .  
                                  'Res_Eintrag_intern=:Res_hochgeladen_am, ' . 
                                  'Res_Nutzer_intern=:Res_Nutzer_intern, ' . 
                                  'FZO_ID=:FZO_ID, ' . 
                                  'FZ_ID=:FZ_ID, ' . 
                                  'Pers_ID=:Pers_ID, ' . 
                                  'Pers_Emailadresse=:Pers_Emailadresse, ' . 
                                  'Gmd_ID=:Gmd_ID, ' . 
                                  'XML_ID=:XML_ID, ' . 
                                  'Res_Sortierung=:Res_Sortierung, ' . 
                                  'Res_Zielgruppe=:Res_Zielgruppe, ' . 
                                  'Res_Zugangscode=:Res_Zugangscode, ' .
                                  'Res_nur_maennlich=:Res_nur_maennlich, ' . 
                                  'Res_nur_weiblich=:Res_nur_weiblich, ' . 
                                  'Res_Kategorie=:Res_Kategorie, ' . 
                                  'Res_Titel=:Res_Titel, ' . 
                                  'Res_Beschreibung=:Res_Beschreibung, ' .
                                  'Res_Buchung=:Res_Buchung, ' . 
                                  'Res_Buchung_Betrag=:Res_Buchung_Betrag, ' . 
                                  'Res_importiert=-1 ' .
                                  'WHERE Res_ID=' . $Res_ID
                          );
    
    try{
    $Erg = $stmt->execute(array(
                    ':Res_hochgeladen_am' => date("Y-m-d"),
                    ':Res_Nutzer_intern' => $Res_Nutzer_intern,
                    ':FZO_ID' => $FZO_ID,
                    ':FZ_ID' => $FZ_ID,
                    ':Pers_ID' => $Pers_ID,
                    ':Pers_Emailadresse' => $Pers_Emailadresse,
                    ':Gmd_ID' => $Gmd_ID,
                    ':XML_ID' => $XML_ID,
                    ':Res_Sortierung' => $Res_Sortierung,
                    ':Res_Zielgruppe' => $Res_Zielgruppe,
                    ':Res_Zugangscode' => $Res_Zugangscode,
                    ':Res_nur_maennlich' => $Res_nur_maennlich,
                    ':Res_nur_weiblich' => $Res_nur_weiblich,
                    ':Res_Kategorie' => $Res_Kategorie,
                    ':Res_Titel' => $Res_Titel,
                    ':Res_Beschreibung' => $Res_Beschreibung,
                    ':Res_Buchung' => $Res_Buchung,
                    ':Res_Buchung_Betrag' => $Res_Buchung_Betrag
                    ));
    
    
        
    
    
       }
       
    catch (Throwable $e)
    {
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    Echo Funktion_XML_Ausgabe_Einzelwert("Ressourcen", -4, "Fehler beim Updaten der Ressource!"); 
    DisConn();
    die();
    }

    //Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
    if ($Erg) 
       {
       Echo Funktion_XML_Ausgabe_Einzelwert("Ressourcen", 2, "Die Ressource wurde erfolgreich aktualisiert!", $ID); 
       DisConn();
       die();       
       }  
       
    }



?>
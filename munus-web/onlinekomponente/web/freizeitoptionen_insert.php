<?PHP 

header('Content-Type: text/html; charset=utf-8');

require_once __DIR__ . "/init.inc.php";




//Erst einmal pruefen, ob der Zugangscode richtig ist


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("FZO", -1, "Falscher Zugangscode!");
   die();
   }



//Variablen übernehmen - FZ_online_Status_Person = v nachträglich eingefügt, daher außerhalb der Reihenfolge
$FZO_ID = $_POST["fzoid"] ?? "";
$FZ_ID = $_POST["fzid"] ?? "";
$FZO_Titel = $_POST["fzot"] ?? "";
$FZO_Beschreibung = $_POST["fzob"] ?? "";
$FZO_Anzahl_pro_Person = $_POST["app"] ?? "";
$FZO_Anzahl_Felder_online = $_POST["afo"] ?? "";
$FZO_oberste_Auswahl_als_Standard = $_POST["oas"] ?? "";
$FZO_Benutzer = $_POST["Ben"] ?? "";
$FZO_hochgeladen_am = Date("Y") . "-" . Date("m") . "-" . Date("d");



//Datenbankverbindung herstellen
Conn();

//Prüfen, ob die Freizeitoption schon online gespeichert ist
$intAnzahl = Prod_DCount($Conn, "FZO_ID", "Freizeitoptionen", $FZO_ID);



//Fehler abfangen - die Freizeitoption war mehr als einmal gespeichert - dann jetzt alle Versionen löschen
IF  ($intAnzahl>1)
    {
    $stmt = $Conn->prepare('DELETE FROM Freizeitoptionen WHERE FZO_ID=:FZO_ID');
    $Erg = $stmt->execute(array(':FZO_ID' => $FZO_ID));

    if ($Erg == FALSE)
       {
       Echo Funktion_XML_Ausgabe_Einzelwert("FZO", -2, "Die Freizeitoption ist mehrfach online vorhanden - konnte aber nicht gelöscht werden!"); 
       DisConn();
       die();
       }
    
    //Die Anzahl zurücksetzen
    $intAnzahl=0;      
    }



//Wenn die Freizeitoption noch nicht gespeichert war, dann jetzt eintragen
IF  ($intAnzahl==0)
    {
    //Jetzt wird der neue SQL-String zum einfügen der neuen Daten zusammengesetzt
    $stmt = $Conn->prepare('INSERT INTO Freizeitoptionen (FZO_ID, FZ_ID, FZO_Titel, ' . 
                           'FZO_Beschreibung, FZO_Anzahl_pro_Person, FZO_Anzahl_Felder_online, FZO_oberste_Auswahl_als_Standard, FZO_hochgeladen_durch, FZO_hochgeladen_am) ' .
                           'VALUES (:FZO_ID, ' . 
                                   ':FZ_ID, ' . 
                                   ':FZO_Titel, ' . 
                                   ':FZO_Beschreibung, ' . 
                                   ':FZO_Anzahl_pro_Person, ' . 
                                   ':FZO_Anzahl_Felder_online, ' . 
                                   ':FZO_oberste_Auswahl_als_Standard, ' . 
                                   ':FZO_Benutzer, ' . 
                                   ':FZO_hochgeladen_am);');

    $Erg = $stmt->execute(array(
                                   ':FZO_ID' => $FZO_ID,
                                   ':FZ_ID' => $FZ_ID,
                                   ':FZO_Titel' => $FZO_Titel,
                                   ':FZO_Beschreibung' => $FZO_Beschreibung,
                                   ':FZO_Anzahl_pro_Person' => $FZO_Anzahl_pro_Person,
                                   ':FZO_Anzahl_Felder_online' => $FZO_Anzahl_Felder_online,
                                   ':FZO_oberste_Auswahl_als_Standard' => $FZO_oberste_Auswahl_als_Standard,
                                   ':FZO_Benutzer' => $FZO_Benutzer,
                                   ':FZO_hochgeladen_am' => $FZO_hochgeladen_am));

    //Prüfen, ob der SQL-String erfolgreich ausgeführt wurde - falls ja, Erfolgsmeldung  
    if ($Erg == TRUE) 
        {
        $ID = $Conn->lastInsertId();
        Echo Funktion_XML_Ausgabe_Einzelwert("FZO", 1, "Die Freizeitoption wurde erfolgreich unter der ID-Nr. $ID gespeichert!", $ID);
        }
        ELSE
        {
        Echo Funktion_XML_Ausgabe_Einzelwert("FZO", -3, "Fehler beim Speichern der Freizeitoption");
        }

    DisConn();
    Die();
    }


//Wenn die Freizeitoption schon gespeichert war, dann jetzt updaten
IF  ($intAnzahl==1)
    {
        //Jetzt wird der neue SQL-String zum einfügen der neuen Daten zusammengesetzt
    $stmt = $Conn->prepare('UPDATE Freizeitoptionen SET ' .
                           'FZ_ID=:FZ_ID, ' . 
                           'FZO_Titel=:FZO_Titel,' . 
                           'FZO_Beschreibung=:FZO_Beschreibung, ' . 
                           'FZO_Anzahl_pro_Person=:FZO_Anzahl_pro_Person, ' . 
                           'FZO_Anzahl_Felder_online=:FZO_Anzahl_Felder_online, ' . 
                           'FZO_oberste_Auswahl_als_Standard=:FZO_oberste_Auswahl_als_Standard, ' . 
                           'FZO_hochgeladen_durch=:FZO_Benutzer, ' . 
                           'FZO_hochgeladen_am=:FZO_hochgeladen_am ' . 
                           'WHERE FZO_ID=' . $FZO_ID
                           );
                           
                           
                              

    try{
    $Erg = $stmt->execute(array(
                           ':FZ_ID' => $FZ_ID,
                           ':FZO_Titel' => $FZO_Titel,
                           ':FZO_Beschreibung' => $FZO_Beschreibung,
                           ':FZO_Anzahl_pro_Person' => $FZO_Anzahl_pro_Person,
                           ':FZO_Anzahl_Felder_online' => $FZO_Anzahl_Felder_online,
                           ':FZO_oberste_Auswahl_als_Standard' => $FZO_oberste_Auswahl_als_Standard,
                           ':FZO_Benutzer' => $FZO_Benutzer,
                           ':FZO_hochgeladen_am' => $FZO_hochgeladen_am
                    ));
    
    
        
    
    
       }
       
    catch (Throwable $e)
    {
    error_log("munus: " . basename(__FILE__) . ": " . $e->getMessage());
    Echo Funktion_XML_Ausgabe_Einzelwert("FZO", -4, "Fehler beim Updaten der Freizeitoption!"); 
    DisConn();
    die();
    }

    //Pruefen, ob der SQL-String erfolgreich ausgefuehrt wurde - falls ja, Erfolgsmeldung  
    if ($Erg) 
       {
       Echo Funktion_XML_Ausgabe_Einzelwert("FZO", 2, "Die Freizeitoption wurde erfolgreich aktualisiert!", $ID); 
       DisConn();
       die();       
       }  
       
    }





?>
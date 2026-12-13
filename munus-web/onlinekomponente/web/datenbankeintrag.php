<?PHP 

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";



//Kopf der HTML-Seite einfügen
ECHO Funktion_Header("Freizeitanmeldung abschließen");


//Prüfen, ob die Maßnahmenbedingungen akzeptiert wurden
if(empty($_POST["bedingungen"]))
   {
   Echo ("<p class=\"error_p\">Um die verbindliche Anmeldung abzuschicken, musst Du zuerst die Datenschutzerklärung und Maßnahmenbestimmungen akzeptieren, indem Du in das Kästchen vor dem entsprechenden Text klickst!<br></p>");
   Echo("<tr><td><input type='button' value='zurück' onClick='history.back();'></td>");
   die();
   }  



//Vorbelegungen
$zu = "\n";
$strDokumentedownload = "";
$empfaengerCC = "";

//Freizeitvariablen übernehmen
$FZ_ID = $_POST['freizeit'] ?? "";
$FZ_Art = $_POST['FZ_Art'] ?? "";
$FZ_Ort = $_POST['FZ_Ort'] ?? "";
$FZ_Land = $_POST['FZ_Land'] ?? "";
$FZ_Alter_min = $_POST['FZ_Alter_min'] ?? "";
$FZ_Alter_max = $_POST['FZ_Alter_max'] ?? "";
$FZ_Beginn = $_POST['FZ_Beginn'] ?? "";
$FZ_Ende = $_POST['FZ_Ende'] ?? "";
$Datumstext = $_POST['Datumstext'] ?? "";
$FZ_Preis = $_POST['FZ_Preis'] ?? "";
$FZ_Anzahlung = $_POST['FZ_Anzahlung'] ?? "";
$FZ_TN_max = $_POST['FZ_TN_max'] ?? "";
$FZ_TN_min = $_POST['FZ_TN_min'] ?? "";
$FZ_Titel = $_POST['FZ_Titel'] ?? "";
$FZ_Titel_Geschlecht = $_POST['FZ_Titel_Geschlecht'] ?? "";
$FZ_Geschlecht = $_POST['FZ_Geschlecht'] ?? "";
//Anzahl der Freizeitoptionen nur als Ganzzahl von 0 bis 100 übernehmen
$FZO_Anzahl = min(max(Eingabe_Zahl($_POST['FZO_Anzahl'] ?? ""), 0), 100);
$FZ_online_Mail_VER = $_POST['FZ_online_Mail_VER'] ?? "";
$FZ_online_Mail_TN = $_POST['FZ_online_Mail_TN'] ?? "";
$FZ_online_Einzelanmeldung = $_POST['FZ_online_Einzelanmeldung'] ?? "";
$Res_Titelnanmeldung = $_POST['FZ_online_Gruppenanmeldung'] ?? "";
$FZ_online_Fahrgemeinschaften = $_POST['FZ_online_Fahrgemeinschaften'] ?? "";
$FZ_GA = $_POST['FZ_GA'] ?? "";
$Anmeldung_Quellinfo = $_POST['Anmeldung_Quellinfo'] ?? "";



//Angaben des Gruppenleiters bei einer neuen Teilnehmeranmeldung übernehmen 
$GL_Res_ID = $_POST['GL_Res_ID'] ?? "";
$Res_ID_intern = $_POST['Res_ID_intern'] ?? "";
$Pers_ID = $_POST['Pers_ID'] ?? "";
$XML_ID = $_POST['XML_ID'] ?? "";
$GL_Res_Titel = $_POST['GL_Res_Titel'] ?? "";
$Res_Zugangscode = $_POST['Res_Zugangscode'] ?? "";
$GL_Email = $_POST['GL_Email'] ?? "";
                               
                               

   
   


//Benutzereingaben übernehmen
$Anmeldung_Zufallscode = $_POST['Anmeldung_Zufallscode'] ?? "";
$FZ_online_Status_Person = $_POST['FZ_online_Status_Person'] ?? "";
//Code der Mitarbeiteranmeldung (nur bei Mitarbeitern, siehe formular.php)
$ma_code = Mitarbeitercode_normalisieren($_POST['ma_code'] ?? "");
$nachname = $_POST['nachname'] ?? "";
$vorname = $_POST['vorname'] ?? "";
$geburtsdatum = $_POST['geburtsdatum'] ?? "";
$geschlecht = $_POST['geschlecht'] ?? "";
$religion = $_POST['religion'] ?? "";
$strasse = $_POST['strasse'] ?? "";
$hausnummer = $_POST['hausnummer'] ?? "";
$bis = $_POST['bis'] ?? "";
$buchstabe = $_POST['buchstabe'] ?? "";
$zusatz = $_POST['zusatz'] ?? "";
$plz = $_POST['plz'] ?? "";
$ort = $_POST['ort'] ?? "";
$email = $_POST['email'] ?? "";
$landesvorwahl = $_POST['landesvorwahl'] ?? "";
$vorwahl = $_POST['vorwahl'] ?? "";
$rufnummer = $_POST['rufnummer'] ?? "";
$handy_landesvorwahl = $_POST['handy_landesvorwahl'] ?? "";
$handy_vorwahl = $_POST['handy_vorwahl'] ?? "";
$handy_rufnummer = $_POST['handy_rufnummer'] ?? "";
$fax_landesvorwahl = $_POST['fax_landesvorwahl'] ?? "";
$fax_vorwahl = $_POST['fax_vorwahl'] ?? "";
$fax_rufnummer = $_POST['fax_rufnummer'] ?? "";

//Ohne Rufnummer auch keine Landesvorwahl übernehmen. Muss vor der Prüfsumme geschehen,
//damit alle Formularschritte mit denselben Werten rechnen.
if (trim($handy_vorwahl . $handy_rufnummer) === "") { $handy_landesvorwahl = ""; }
if (trim($fax_vorwahl . $fax_rufnummer) === "") { $fax_landesvorwahl = ""; }
$hinweis = $_POST['hinweis'] ?? "";
$aufmerksam = (int)Eingabe_Zahl($_POST['aufmerksam'] ?? 0);   // Katalog 44 "Aufmerksam geworden durch"
$aufmerksam = ($aufmerksam > 0) ? (string)$aufmerksam : "";
$FZ_online_Geschwisterrabatt = $_POST['FZ_online_Geschwisterrabatt'] ?? "";
$FZ_online_Geschwisterrabatt_aktiv = $_POST['FZ_online_Geschwisterrabatt_aktiv'] ?? "";

$FZ_online_Optionsfeld_1 = $_POST['FZ_online_Optionsfeld_1'] ?? "";
$FZ_online_Optionsfeld_1_Beschr = $_POST['FZ_online_Optionsfeld_1_Beschr'] ?? "";

$FZ_online_Optionsfeld_2 = $_POST['FZ_online_Optionsfeld_2'] ?? "";
$FZ_online_Optionsfeld_2_Beschr = $_POST['FZ_online_Optionsfeld_2_Beschr'] ?? "";

$FZ_online_Optionsfeld_3 = $_POST['FZ_online_Optionsfeld_3'] ?? "";
$FZ_online_Optionsfeld_3_Beschr = $_POST['FZ_online_Optionsfeld_3_Beschr'] ?? "";

//Hashwerte übernehmen
$Alle_Variablen_Hash = $_POST['Alle_Variablen_Hash'] ?? "";
$Zus_Variablen_Hash = $_POST['Zus_Variablen_Hash'] ?? "";
                     

//Hashwerte zu den Benutzereingaben generieren
$Alle_Variablen =  $FZ_ID .
                   $FZ_online_Status_Person . 
                   $nachname . 
                   $vorname .
                   $geburtsdatum . 
                   $geschlecht .
                   $religion .
                   $strasse .
                   $hausnummer .
                   $bis .
                   $buchstabe .
                   $zusatz .
                   $plz .
                   $ort .
                   $email .
                   $vorwahl .
                   $rufnummer .
                   $handy_landesvorwahl .
                   $handy_vorwahl .
                   $handy_rufnummer .
                   $fax_landesvorwahl .
                   $fax_vorwahl .
                   $fax_rufnummer .
                   $hinweis .
                   $aufmerksam .
                   $Anmeldung_Quellinfo .
                   $FZO_Anzahl .
                   $GL_Res_Titel
                   ;


$Alle_Variablen_Hash_Ueberpruefung = Funktion_SHA($Alle_Variablen, $VER_SHA_Salt);


$Zus_Variablen =  $FZ_online_Geschwisterrabatt .
                  $FZ_online_Optionsfeld_1 .
                  $FZ_online_Optionsfeld_1_Beschr .
                  $FZ_online_Optionsfeld_2 .
                  $FZ_online_Optionsfeld_2_Beschr .
                  $FZ_online_Optionsfeld_3 .
                  $FZ_online_Optionsfeld_3_Beschr
                  ;
$Zus_Variablen_Hash_Ueberpruefung = Funktion_SHA($Zus_Variablen, $VER_SHA_Salt);
                     
                        
//Hashprüfung durchführen
If ($Alle_Variablen_Hash <> $Alle_Variablen_Hash_Ueberpruefung)
   {
   ECHO "Bei der Übergabe der Daten hat es ein Problem gegeben. Bitte nutzen Sie die 'Zurück'-Funktion des Browsers und füllen Sie das Formular erneut aus!";   
   
   DIE();
   }
If ($Zus_Variablen_Hash <> $Zus_Variablen_Hash_Ueberpruefung)
   {   
   ECHO "Bei der Übergabe der Daten hat es ein Problem gegeben. Bitte nutzen Sie die 'Zurück'-Funktion des Browsers und füllen Sie das Formular erneut aus!";
   DIE();
   }




//Angaben der Freizeit und der Gruppe aus der Datenbank lesen, nicht aus dem Formular.
//Schutz gegen veränderte Formulare: Inhalt, Betreff und Empfänger der Bestätigungsmails
//dürfen nicht von außen bestimmt werden.
Conn();
$FZ_ID = (string)Eingabe_Zahl($FZ_ID);
$fz = db_abfrage("SELECT * FROM Freizeiten WHERE FZ_ID = ?", array($FZ_ID))->fetch();
If (!$fz)
   {
   Echo ("<p class=\"error_p\">Fehler! Unter der angegebenen ID wurde keine Freizeit gefunden!</p><br></body></html>");
   DIE();
   }
$FZ_Art = Funktion_Kat_Klartext(null, 2, $fz['FZ_Art']);
If ($FZ_Art == "") { $FZ_Art = (string)$fz['FZ_Art']; }
$FZ_Ort = (string)$fz['FZ_Ort'];
$FZ_Land = (string)$fz['FZ_Land'];
$FZ_Beginn = empty($fz['FZ_Beginn']) ? "" : date("d.m.Y", strtotime((string)$fz['FZ_Beginn']));
$FZ_Ende = empty($fz['FZ_Ende']) ? "" : date("d.m.Y", strtotime((string)$fz['FZ_Ende']));
$Datumstext = ($FZ_Beginn == $FZ_Ende) ? "am " . $FZ_Beginn : "vom " . $FZ_Beginn . " bis " . $FZ_Ende;
$FZ_Preis = $fz['FZ_Preis'];
$FZ_Anzahlung = $fz['FZ_Anzahlung'];
$FZ_Titel = (string)$fz['FZ_Titel'];
$FZ_Titel_Geschlecht = (string)$fz['FZ_Titel_Geschlecht'];
$FZ_Geschlecht = ($FZ_Titel_Geschlecht == "die") ? "zur" : "zum";
$FZ_online_Mail_VER = (int)$fz['FZ_online_Mail_VER'];
$FZ_online_Mail_TN = (int)$fz['FZ_online_Mail_TN'];
$FZ_online_Einzelanmeldung = (int)$fz['FZ_online_Einzelanmeldung'];
$Res_Titelnanmeldung = (int)$fz['FZ_online_Gruppenanmeldung'];
$FZ_online_Fahrgemeinschaften = (int)$fz['FZ_online_Fahrgemeinschaften'];
$FZ_online_Geschwisterrabatt_aktiv = ((int)$fz['FZ_online_Geschwisterrabatt'] == -1) ? "-1" : "";
$FZ_online_Optionsfeld_1_Beschr = ((int)$fz['FZ_online_Optionsfeld_1'] == -1) ? (string)$fz['FZ_online_Optionsfeld_1_Beschr'] : "";
$FZ_online_Optionsfeld_2_Beschr = ((int)$fz['FZ_online_Optionsfeld_2'] == -1) ? (string)$fz['FZ_online_Optionsfeld_2_Beschr'] : "";
$FZ_online_Optionsfeld_3_Beschr = ((int)$fz['FZ_online_Optionsfeld_3'] == -1) ? (string)$fz['FZ_online_Optionsfeld_3_Beschr'] : "";

//Gruppenanmeldung und Einzelanmeldung nur, wenn sie für die Freizeit freigeschaltet sind
If ($FZ_GA == "1" && $Res_Titelnanmeldung == 0)
   {
   Echo ("<p class=\"error_p\">Fehler! Bei der ausgewählten Freizeit sind nur Einzelanmeldungen möglich!</p><br></body></html>");
   DIE();
   }
If ($Res_Zugangscode <> "" && $Res_Titelnanmeldung == 0)
   {
   Echo ("<p class=\"error_p\">Fehler! Bei der ausgewählten Freizeit sind nur Einzelanmeldungen möglich!</p><br></body></html>");
   DIE();
   }
If ($FZ_GA <> "1" && $Res_Zugangscode == "" && $FZ_online_Einzelanmeldung == 0 && $FZ_online_Status_Person <> "Mitarbeiter")
   {
   Echo ("<p class=\"error_p\">Fehler! Bei der ausgewählten Freizeit sind nur Gruppenanmeldungen möglich!</p><br></body></html>");
   DIE();
   }

//Neuer Teilnehmer einer bestehenden Gruppe: Gruppe über den Zugangscode suchen
If ($FZ_GA <> "1" && $Res_Zugangscode <> "")
   {
   $gruppe = db_abfrage("SELECT * FROM Ressourcen WHERE FZ_ID = ? AND Res_Zugangscode = ?", array($FZ_ID, $Res_Zugangscode))->fetch();
   If (!$gruppe)
      {
      Echo ("<p class=\"error_p\">Fehler! Mit dem eingegebenen Code konnte keine Gruppenanmeldung gefunden werden!</p><br></body></html>");
      DIE();
      }
   $GL_Res_ID = $gruppe['Res_ID'];
   $Pers_ID = $gruppe['Pers_ID'];
   $XML_ID = $gruppe['XML_ID'];
   $GL_Res_Titel = (string)$gruppe['Res_Titel'];
   $Res_ID_intern = $gruppe['Res_ID_intern'];
   $GL_Email = (string)$gruppe['Pers_Emailadresse'];
   }
ElseIf ($FZ_GA <> "1")
   {
   //Ohne Gruppe keine Angaben eines Gruppenleiters übernehmen
   $GL_Res_ID = "";
   $Pers_ID = "";
   $XML_ID = "";
   $GL_Res_Titel = "";
   $Res_ID_intern = "";
   $GL_Email = "";
   }


//Mitarbeiter nur mit gültigem Code der Mitarbeiteranmeldung (Schutz gegen veränderte Formulare)
If ($FZ_online_Status_Person == "Mitarbeiter" && Mitarbeitercode_pruefen($FZ_ID, $ma_code) <> "ok")
   {
   Echo Funktion_Header("Mitarbeiteranmeldung") . "<p class=\"error_p\">Die Anmeldung als Mitarbeiter ist nur mit einem gültigen Code möglich. Bitte rufe das Anmeldeformular erneut auf.</p><br></body></html>";
   DIE();
   }


//Katalogwert für den Status der Person setzen
SWITCH ($FZ_online_Status_Person) 
       {
       CASE "Teilnehmer":
            $PersFZ_Status_Person = 100; 
            BREAK;
       CASE "Begleitperson":
            $PersFZ_Status_Person = 200; 
            BREAK;    
       CASE "Mitarbeiter":
            $PersFZ_Status_Person = 300; 
            BREAK;
       }


//Katalogwert für die Religion der Person setzen
SWITCH ($religion) 
       {
       CASE "EFG - Evangelisch-Freikirchliche Gemeinde":
            $Pers_Religion = 1; 
            BREAK;
       CASE "BFP - Freikirchliche Pfingstgemeinde":
            $Pers_Religion = 2; 
            BREAK;
       CASE "EMK - Evangelisch-methodistische Gemeinde":
            $Pers_Religion = 3; 
            BREAK;
       CASE "EL - Evangelisch-Lutherische Kirche":
            $Pers_Religion = 4; 
            BREAK;
       CASE "FEG - Freie evangelische Gemeinde":
            $Pers_Religion = 5; 
            BREAK;
       CASE "ICF - International Christian Fellowship":
            $Pers_Religion = 6; 
            BREAK;
       CASE "LKG - Landeskirchliche Gemeinschaft":
            $Pers_Religion = 7; 
            BREAK;
       CASE "RK - Römisch-katholische Kirche":
            $Pers_Religion = 8; 
            BREAK;
       CASE "Andere Freikirche":
            $Pers_Religion = 9; 
            BREAK;
       CASE "Andere Religion":
            $Pers_Religion = 13; 
            BREAK;
       CASE "Hinduist":
            $Pers_Religion = 10; 
            BREAK;
       CASE "Muslim":
            $Pers_Religion = 11; 
            BREAK;
       CASE "Jude":
            $Pers_Religion = 12; 
            BREAK;
       CASE "Ohne Religion":
            $Pers_Religion = 13; 
            BREAK;
       default:
            $Pers_Religion = 0; 
            BREAK;
       }



//*** Zusatzoptionen überprüfen
If ($FZO_Anzahl > 0)
   {
   //*** Die Datenprüfung war erfolgreich - jetzt die Zusatzoptionen holen
   Conn();

   $stmt = null;
   if ($FZ_online_Status_Person == "Teilnehmer") {
        $stmt = $Conn->prepare("SELECT FZO.FZO_ID, FZO.FZO_ID_Online AS FZO_ID_online, FZO.FZO_Titel, FZO.FZO_oberste_Auswahl_als_Standard FROM Freizeitoptionen AS FZO WHERE FZO.FZ_ID=:FZ_ID AND FZO.FZO_ID_Online = (SELECT MAX(F2.FZO_ID_Online) FROM Freizeitoptionen AS F2 WHERE F2.FZ_ID = FZO.FZ_ID AND F2.FZO_ID = FZO.FZO_ID) AND EXISTS (SELECT 1 FROM Ressourcen AS R WHERE R.FZO_ID = FZO.FZO_ID AND R.Res_Zielgruppe IN (1, 3, 5, 7)) ORDER BY FZO.FZO_ID;");
    } else if ($FZ_online_Status_Person == "Begleitperson") {
        $stmt = $Conn->prepare("SELECT FZO.FZO_ID, FZO.FZO_ID_Online AS FZO_ID_online, FZO.FZO_Titel, FZO.FZO_oberste_Auswahl_als_Standard FROM Freizeitoptionen AS FZO WHERE FZO.FZ_ID=:FZ_ID AND FZO.FZO_ID_Online = (SELECT MAX(F2.FZO_ID_Online) FROM Freizeitoptionen AS F2 WHERE F2.FZ_ID = FZO.FZ_ID AND F2.FZO_ID = FZO.FZO_ID) AND EXISTS (SELECT 1 FROM Ressourcen AS R WHERE R.FZO_ID = FZO.FZO_ID AND R.Res_Zielgruppe IN (2, 3, 6, 7)) ORDER BY FZO.FZO_ID;");
    } else if ($FZ_online_Status_Person == "Mitarbeiter") {
        $stmt = $Conn->prepare("SELECT FZO.FZO_ID, FZO.FZO_ID_Online AS FZO_ID_online, FZO.FZO_Titel, FZO.FZO_oberste_Auswahl_als_Standard FROM Freizeitoptionen AS FZO WHERE FZO.FZ_ID=:FZ_ID AND FZO.FZO_ID_Online = (SELECT MAX(F2.FZO_ID_Online) FROM Freizeitoptionen AS F2 WHERE F2.FZ_ID = FZO.FZ_ID AND F2.FZO_ID = FZO.FZO_ID) AND EXISTS (SELECT 1 FROM Ressourcen AS R WHERE R.FZO_ID = FZO.FZO_ID AND R.Res_Zielgruppe IN (4, 5, 6, 7)) ORDER BY FZO.FZO_ID;");
    }


   $stmt->execute(array(':FZ_ID' => $FZ_ID));
   
   $Datensätze = $stmt->rowCount();

   //Falls keine Zusatzoptionen gefunden wurde, dann abbrechen
   If ($Datensätze==0)
      {
      Echo ("<p class=\"error_p\">Fehler! Unter der angegebenen ID wurde keine Zusatzoptionen gefunden!</p><br>");
      die();
      }
 
    //Ein leeres Array für die Freizeitoptionen erstellen
   $FZO_ID = array();
   $FZO_Titel = array();
   $Res_ID = array();
   $Res_Auswahl = array();
   $Optionszaehler = 1;


   //Jetzt alle Freizeitoptionen auslesen
   WHILE($Zeile=$stmt->fetch(PDO::FETCH_ASSOC))
         {
         $FZO_ID[$Optionszaehler] = $Zeile['FZO_ID'];
         $FZO_Titel[$Optionszaehler] = $Zeile['FZO_Titel']; 
         $Res_ID[$Optionszaehler] = Eingabe_Zahl($_POST[$FZO_ID[$Optionszaehler]] ?? "");
         $Optionszaehler = $Optionszaehler + 1;
         }

   //Nicht mehr Optionen verarbeiten, als für die Freizeit tatsächlich vorhanden sind
   $FZO_Anzahl = min($FZO_Anzahl, $Optionszaehler - 1);


   // Die Bezeichnungen der übergebenen Auswahloptionen noch holen
   $stmt = $Conn->prepare("SELECT Res_Titel FROM Ressourcen WHERE Res_ID=:Res_ID;");
   FOR($y = 1; $y < $FZO_Anzahl + 1; $y++)
      {
      $stmt->execute(array(':Res_ID' => $Res_ID[$y] ?? 0));
      $Res_Auswahl[$y] = $stmt->fetchColumn();
      }
   
   }





//Systemdaten abfragen
$tagesdatum = Date("Y") . "-" . Date("m") . "-" . Date("d");
$uhrzeit = date("H:i:s");
$tagesdatum_formatiert = Date("d") . "." . Date("m") . "." . Date("Y");  
//$ipadresse = $_SERVER['REMOTE_ADDR'];
$ipadresse = "";
$browser=$_SERVER['HTTP_USER_AGENT'];

//Browserfeld bereinigen
$browser= preg_replace("/[^a-zA-Z0-9.,;: ]/"," ",$browser);



$Zufallszahl = "";
//Bei einer Gruppenanmeldung durch den Gruppenleiter eine Zufallszahl erzeugen
If ($FZ_GA=="1")
   { 
   $Zufallszahl = Funktion_Zufallscode(16);
   }


//Anrede bestimmen
If ($geschlecht=="männlich")
   {
   $anrede = "Lieber";
   $Pers_Geschlecht = 10;
   } 

If ($geschlecht=="weiblich")
   {
   $anrede = "Liebe";
   $Pers_Geschlecht = 20; 
   } 

If ($anrede=="")
   {
   $anrede = "Liebe(r)";
   $Pers_Geschlecht = 30; 
   } 
   



//Datenbankverbindung aufbauen
Conn();

 
//Zuerst prüfen, ob mit der Anmeldung bereits ein Datenbankeintrag erzeugt wurde
$stmt = $Conn->prepare("SELECT * FROM Anmeldung WHERE Anmeldung_ZC=:Anmeldung_Zufallscode");
$stmt->execute(array(':Anmeldung_Zufallscode' => $Anmeldung_Zufallscode));
$Datensätze = $stmt->rowCount();

//Falls keine Freizeit gefunden wurde, dann abbrechen
if ($Datensätze > 0) {
    echo ("<p class=\"error_p\">Fehler! Offensichtlich ist die Anmeldung bereits in der Datenbank eingetragen!</p><br><br>");
    die();
}


//Feststellen, ob ein Freizeitdokument für den Download vorhanden ist
$stmt = null;
$intAnzahl_Dokumente = 0;
$strSQL = "SELECT * FROM Dokumentenspeicher WHERE FZ_ID=:FZ_ID AND DS_Verwendungszweck=320";
$stmt = $Conn->prepare($strSQL);
$stmt->execute(array(':FZ_ID' => $FZ_ID));
$intAnzahl_Dokumente = $stmt->rowCount();

IF ($intAnzahl_Dokumente > 0)
   {
   $strDokumentedownload = "<li><b>Folgende ergänzende Informationen stehen direkt zum Download bereit:</b></li>"; 

   //Jetzt alle Freizeitdokumente auslesen
   WHILE($Zeile=$stmt->fetch(PDO::FETCH_ASSOC))
         {
         $strDateiname = $Zeile['DS_Dateiname'] . "." . $Zeile['DS_Dateiendung'];
         $strDokumentedownload = $strDokumentedownload . "<br><a href='dokument.php?id=" . (int)$Zeile['DS_ID'] . "' target='_blank' rel='noopener'>" . h($strDateiname) . "</a>";
         }
   
   }


 
   
//Den auf der Webseite angezeigten Text und SQL-String für normale Anmeldungen erstellen
if ($FZ_GA <> "1" && $Res_Zugangscode == "") {
    echo ("<br><p class=\"error_p\"><p><b>Vielen Dank für Deine Anmeldung!</b></p><br></p>");
    echo ("<ul><li>Es wurde gerade eine Bestätigungsemail an Dich versendet.<br><br></li>");
    echo ("<li>Wenn Du <b>volljährig</b> bist, erhältst Du in den nächsten 1-7 Tagen per E-Mail eine Anmeldebestätigung.<br><br></li>");
    echo ("<li>Wenn Du <b>minderjährig</b> bist, erhältst Du in den nächsten 1-7 Tagen per E-Mail eine Elternerklärung.<br><br>");
    echo ("Bei Events bringst Du die unterschriebene Elternerklärung einfach mit.<br><br>");
    echo ("Bei Freizeiten musst Du die unterschriebene Elternerklärung per Fax, Post oder eingescant als E-Mail an " . h($VER_kurz) . " zurücksenden. ");
    echo ("Einige Tage danach erhältst Du dann per E-Mail die Anmeldebestätigung.<br><br></li>");
    echo ("<li>Informationen zur Anzahlung findest Du in der Anmeldebestätigung.<br><br></li>");
    echo ("<li>Ca. 1 Woche vor Events bzw. 3-4 Wochen vor Freizeiten erhältst Du einen Teilnehmerbrief mit Informationen zur Anreise, Packliste etc.<br><br></li>");

    // Dokumentendownload ggf. berücksichtigen
    echo ($strDokumentedownload);

    echo ("</ul>");
    echo (("<p>Wenn Du Fragen hast, hilft Dir das Büroteam gerne weiter: " . h($VER_Telefon) . " bzw. <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a></p><br>"));
      
      
      
    //Link für Fahrgemeinschaften - soweit möglich       
    if ($FZ_online_Fahrgemeinschaften == -1) {
        echo (("<p>Bei Interesse an einer Fahrgemeinschaft zum Ort der Freizeit / des Events bitte ein E-Mail an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> schicken.</p><br>"));
    }
      
    $stmt = $Conn->prepare("INSERT INTO Anmeldung (Anmeldung_ZC, FZ_ID, Anmeldung_Status_Person, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Pers_Religion, " . 
            "Adr_Strasse, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Email_Adresse, " .
            "Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Handy_Landesvorwahl, Handy_Vorwahl, Handy_Rufnummer, " .
            "Fax_Landesvorwahl, Fax_Vorwahl, Fax_Rufnummer, Anmeldung_Zusatz, Anmeldung_Info_von, Anmeldung_Quellinfo, ".
            "FZO_Anzahl, Anmeldung_Datum, Anmeldung_Zeit, Anmeldung_IP, XML_Gruppe, " .
            "XML_Geschwisterrabatt, XML_Optionsfeld_1, XML_Optionsfeld_1_Beschr, XML_Optionsfeld_2, XML_Optionsfeld_2_Beschr, " .
            "XML_Optionsfeld_3, XML_Optionsfeld_3_Beschr, Anmeldung_Browser) " .
            "VALUES (:Anmeldung_Zufallscode, :FZ_ID, :FZ_online_Status_Person, 
                :nachname, :vorname, :geburtsdatum, :geschlecht, :religion,  
                :strasse, :hausnummer, :bis, :buchstabe,  
                :zusatz, :plz, :ort,  
                :email, :landesvorwahl, :vorwahl, :rufnummer,  
                :handy_landesvorwahl,  :handy_vorwahl,  :handy_rufnummer, 
                :fax_landesvorwahl, :fax_vorwahl, :fax_rufnummer, 
                :hinweis, :aufmerksam, :Anmeldung_Quellinfo, :FZO_Anzahl,  
                :tagesdatum, :uhrzeit, :ipadresse, 
                :GL_Res_Titel,  
                :FZ_online_Geschwisterrabatt, :FZ_online_Optionsfeld_1, :FZ_online_Optionsfeld_1_Beschr, 
                :FZ_online_Optionsfeld_2, :FZ_online_Optionsfeld_2_Beschr, 
                :FZ_online_Optionsfeld_3, :FZ_online_Optionsfeld_3_Beschr, :browser);");
    $Erg = $stmt->execute(array(
        ':Anmeldung_Zufallscode' => $Anmeldung_Zufallscode,
        ':FZ_ID' => $FZ_ID,
        ':FZ_online_Status_Person' => $PersFZ_Status_Person,
        ':nachname' => $nachname,
        ':vorname' => $vorname,
        ':geburtsdatum' => $geburtsdatum,
        ':geschlecht' => $Pers_Geschlecht,
        ':religion' => $Pers_Religion,
        ':strasse' => $strasse,
        ':hausnummer' => $hausnummer,
        ':bis' => $bis,
        ':buchstabe' => $buchstabe,
        ':zusatz' => $zusatz,
        ':plz' => $plz,
        ':ort' => $ort,
        ':email' => $email,
        ':landesvorwahl' => $landesvorwahl,
        ':vorwahl' => $vorwahl,
        ':rufnummer' => $rufnummer,
        ':handy_landesvorwahl' => $handy_landesvorwahl,
        ':handy_vorwahl' => $handy_vorwahl,
        ':handy_rufnummer' => $handy_rufnummer,
        ':fax_landesvorwahl' => $fax_landesvorwahl,
        ':fax_vorwahl' => $fax_vorwahl,
        ':fax_rufnummer' => $fax_rufnummer,
        ':hinweis' => $hinweis,
        ':aufmerksam' => $aufmerksam,
        ':Anmeldung_Quellinfo' => $Anmeldung_Quellinfo,
        ':FZO_Anzahl' => $FZO_Anzahl,
        ':tagesdatum' => $tagesdatum,
        ':uhrzeit' => $uhrzeit,
        ':ipadresse' => $ipadresse,
        ':GL_Res_Titel' => $GL_Res_Titel,
        ':FZ_online_Geschwisterrabatt' => $FZ_online_Geschwisterrabatt,
        ':FZ_online_Optionsfeld_1' => $FZ_online_Optionsfeld_1,
        ':FZ_online_Optionsfeld_1_Beschr' => $FZ_online_Optionsfeld_1_Beschr,
        ':FZ_online_Optionsfeld_2' => $FZ_online_Optionsfeld_2,
        ':FZ_online_Optionsfeld_2_Beschr' => $FZ_online_Optionsfeld_2_Beschr,
        ':FZ_online_Optionsfeld_3' => $FZ_online_Optionsfeld_3,
        ':FZ_online_Optionsfeld_3_Beschr' => $FZ_online_Optionsfeld_3_Beschr,
        ':browser' => $browser) );
}

//Den auf der Webseite angezeigten Text und SQL-String für neu angemeldete Gruppenmitglieder anzeigen
if ($Res_Zugangscode<>"") {  
    ECHO ("<br><p class=\"error_p\"><p><b>Vielen Dank für Deine Anmeldung als Gruppenmitglied!</b></p><br></p>");
    ECHO ("<ul><li>Es wurde gerade eine Bestätigungsemail an Deinen Gruppenleiter versendet. Wenn Deine E-Mailadresse bei der Anmeldung angegeben wurde, erhältst Du auch eine Bestätigungsmail.<br><br></li>");
    ECHO ("<li>Wenn Du <b>volljährig</b> bist, erhält Dein Gruppenleiter in den nächsten 1-7 Tagen per E-Mail eine Anmeldebestätigung.<br><br></li>");
    ECHO ("<li>Wenn Du <b>minderjährig</b> bist, erhält Dein Gruppenleiter in den nächsten 1-7 Tagen per E-Mail eine Elternerklärung.<br><br>");
    ECHO ("Bei Events gibst Du die unterschriebene Elternbestätigung schon vor der Anreise bei Deinem Gruppenleiter ab.<br><br>");
    ECHO ("Bei Freizeiten muss Dein Gruppenleiter die unterschriebene Elternerklärung per Fax, Post oder eingescant als E-Mail an " . h($VER_kurz) . " zurücksenden. ");
    ECHO ("Einige Tage danach erhältst Dein Gruppenleiter dann per E-Mail die Anmeldebestätigung.<br><br></li>");
    ECHO ("<li>Informationen zur Anzahlung stehen in der Anmeldebestätigung. Dein Gruppenleiter informiert Dich über alles Weitere.<br><br></li>");
    ECHO ("<li>Alle weiteren Informationen zur Freizeit, dem Event oder der Schulung erhält der Gruppenleiter von uns vor Beginn per E-Mail zugesandt.<br><br></li></ul>");
    ECHO (("<p>Wenn Du Fragen hast, hilft Dir das Büroteam gerne weiter: " . h($VER_Telefon) . " bzw. <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a></p><br>"));

     

    //Link für Fahrgemeinschaften - soweit möglich       
    if ($FZ_online_Fahrgemeinschaften == -1) {
        ECHO (("<p>Bei Interesse an einer Fahrgemeinschaft zum Ort der Freizeit / des Events bitte ein E-Mail an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> schicken.</p><br>"));
    }


    $stmt = $Conn->prepare("INSERT INTO Anmeldung (Anmeldung_ZC, FZ_ID, Anmeldung_Status_Person, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Pers_Religion, " . 
            "Adr_Strasse, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Email_Adresse, " .
            "Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Handy_Landesvorwahl, Handy_Vorwahl, Handy_Rufnummer, " .
            "Fax_Landesvorwahl, Fax_Vorwahl, Fax_Rufnummer, Anmeldung_Zusatz, Anmeldung_Info_von, Anmeldung_Quellinfo, FZO_Anzahl, ".
            "Anmeldung_Datum, Anmeldung_Zeit, Anmeldung_IP, XML_Gruppe, ".
            "XML_Geschwisterrabatt, XML_Optionsfeld_1, XML_Optionsfeld_1_Beschr, XML_Optionsfeld_2, XML_Optionsfeld_2_Beschr, " .
            "XML_Optionsfeld_3, XML_Optionsfeld_3_Beschr, XML_Gruppe_ID, " .
            "XML_Gruppenleiter, XML_Gruppenleiter_Code, XML_Gruppenleiter_ID, Anmeldung_Browser) " .
            "VALUES (:Anmeldung_Zufallscode, :FZ_ID, :FZ_online_Status_Person, 
                :nachname, :vorname, :geburtsdatum, :geschlecht, :religion,  
                :strasse, :hausnummer, :bis, :buchstabe,  
                :zusatz, :plz, :ort,  
                :email, :landesvorwahl,  :vorwahl,  :rufnummer,  
                :handy_landesvorwahl,  :handy_vorwahl,  :handy_rufnummer, 
                :fax_landesvorwahl,  :fax_vorwahl, :fax_rufnummer, 
                :hinweis, :aufmerksam, :Anmeldung_Quellinfo, :FZO_Anzahl, 
                :tagesdatum, :uhrzeit, :ipadresse, 
                :GL_Res_Titel,  
                :FZ_online_Geschwisterrabatt, :FZ_online_Optionsfeld_1, :FZ_online_Optionsfeld_1_Beschr, 
                :FZ_online_Optionsfeld_2, :FZ_online_Optionsfeld_2_Beschr, :FZ_online_Optionsfeld_3, :FZ_online_Optionsfeld_3_Beschr,
                :Res_ID_intern, :FZ_GA, :Res_Zugangscode, :XML_ID, :browser);");  
    $Erg = $stmt->execute(array(
        ':Anmeldung_Zufallscode' => $Anmeldung_Zufallscode,
        ':FZ_ID' => $FZ_ID,
        ':FZ_online_Status_Person' => $PersFZ_Status_Person,
        ':nachname' => $nachname,
        ':vorname' => $vorname,
        ':geburtsdatum' => $geburtsdatum,
        ':geschlecht' => $Pers_Geschlecht,
        ':religion' => $Pers_Religion,
        ':strasse' => $strasse,
        ':hausnummer' => $hausnummer,
        ':bis' => $bis,
        ':buchstabe' => $buchstabe,
        ':zusatz' => $zusatz,
        ':plz' => $plz,
        ':ort' => $ort,
        ':email' => $email,
        ':landesvorwahl' => $landesvorwahl,
        ':vorwahl' => $vorwahl,
        ':rufnummer' => $rufnummer,
        ':handy_landesvorwahl' => $handy_landesvorwahl,
        ':handy_vorwahl' => $handy_vorwahl,
        ':handy_rufnummer' => $handy_rufnummer,
        ':fax_landesvorwahl' => $fax_landesvorwahl,
        ':fax_vorwahl' => $fax_vorwahl,
        ':fax_rufnummer' => $fax_rufnummer,
        ':hinweis' => $hinweis,
        ':aufmerksam' => $aufmerksam,
        ':Anmeldung_Quellinfo' => $Anmeldung_Quellinfo,
        ':FZO_Anzahl' => $FZO_Anzahl,
        ':tagesdatum' => $tagesdatum,
        ':uhrzeit' => $uhrzeit,
        ':ipadresse' => $ipadresse,
        ':GL_Res_Titel' => $GL_Res_Titel,
        ':FZ_online_Geschwisterrabatt' => $FZ_online_Geschwisterrabatt,
        ':FZ_online_Optionsfeld_1' => $FZ_online_Optionsfeld_1,
        ':FZ_online_Optionsfeld_1_Beschr' => $FZ_online_Optionsfeld_1_Beschr,
        ':FZ_online_Optionsfeld_2' => $FZ_online_Optionsfeld_2,
        ':FZ_online_Optionsfeld_2_Beschr' => $FZ_online_Optionsfeld_2_Beschr,
        ':FZ_online_Optionsfeld_3' => $FZ_online_Optionsfeld_3,
        ':FZ_online_Optionsfeld_3_Beschr' => $FZ_online_Optionsfeld_3_Beschr,
        ':Res_ID_intern' => $Res_ID_intern,
        ':FZ_GA' => $FZ_GA,
        ':Res_Zugangscode' => $Res_Zugangscode,
        ':XML_ID' => $XML_ID,
        ':browser' => $browser));
}

      
//Den auf der Webseite angezeigten Text und SQL-String für Anmeldungen von Gruppenleitern erstellen
if ($FZ_GA == "1") {
    ECHO ("<br><p class=\"error_p\"><p><b>Vielen Dank für Deine Anmeldung als Gruppenleiter!</b></p><br></p>");
    
    ECHO ("<ul><li>Du erhältst in den nächsten Minuten ein automatisch generiertes E-Mail für Gruppenleiter zugesandt.<br><br></li>");
    ECHO ("<li>In dieser E-Mail ist der Link zur Internetseite für die Anmeldung von Teilnehmern der Gruppe enthalten.<br><br></li>");
    ECHO ("<li>Über diesen Link kannst Du direkt Teilnehmer anmelden. Der Link kann auch an die Teilnehmer weitergegeben werden, damit sie sich direkt anmelden können. ");
    ECHO ("Wenn ein von Dir angemeldeter Teilnehmer <b>volljährig</b> ist, erhältst Du als Gruppenleiter und auch der Teilnehmer in den nächsten 1-7 Tagen per E-Mail eine Anmeldebestätigung.<br><br></li>");
    ECHO ("<li>Wenn ein von Dir angemeldeter Teilnehmer <b>minderjährig</b> ist, erhältst Du als Gruppenleiter und der Teilnehmer in den nächsten 1-7 Tagen per E-Mail eine Elternerklärung. ");
    ECHO ("Bei Events geben alle minderjährigen Teilnehmer die unterschriebene Elternbestätigung bei Dir ab. Die Elternerklärungen verbleiben bei Dir als Gruppenleiter. Bitte achte darauf, was in den Elternerklärungen von den Eltern vermerkt wurde.<br><br></li>");
    ECHO ("<li>Alle weiteren Informationen zur Freizeit, dem Event oder der Schulung erhält Du als Gruppenleiter von uns vor Beginn per E-Mail zugesandt.<br><br></li></ul>");
    ECHO (("<p>Wenn Du Fragen hast, hilft Dir das Büroteam gerne weiter: " . h($VER_Telefon) . " bzw. <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a></p><br>"));

    //Link für Fahrgemeinschaften - soweit möglich       
    if ($FZ_online_Fahrgemeinschaften == -1) {
        ECHO (("<p>Bei Interesse an einer Fahrgemeinschaft zum Ort der Freizeit / des Events bitte ein E-Mail an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> schicken.</p><br>"));
    }

    $stmt = $Conn->prepare("INSERT INTO Anmeldung (Anmeldung_ZC, FZ_ID, Anmeldung_Status_Person, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Pers_Religion, " . 
            "Adr_Strasse, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Email_Adresse, " .
            "Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Handy_Landesvorwahl, Handy_Vorwahl, Handy_Rufnummer, " .
            "Fax_Landesvorwahl, Fax_Vorwahl, Fax_Rufnummer, Anmeldung_Zusatz, Anmeldung_Info_von, Anmeldung_Quellinfo, FZO_Anzahl, ".
            "Anmeldung_Datum, Anmeldung_Zeit, Anmeldung_IP, XML_Gruppe, ".
            "XML_Geschwisterrabatt, XML_Optionsfeld_1, XML_Optionsfeld_1_Beschr, XML_Optionsfeld_2, XML_Optionsfeld_2_Beschr, " .
            "XML_Optionsfeld_3, XML_Optionsfeld_3_Beschr, " .
            "XML_Gruppenleiter, XML_Gruppenleiter_Code, Anmeldung_Browser) " .
            "VALUES (:Anmeldung_Zufallscode, :FZ_ID, :FZ_online_Status_Person, 
                :nachname, :vorname, :geburtsdatum, :geschlecht, :religion,  
                :strasse, :hausnummer, :bis, :buchstabe,  
                :zusatz, :plz, :ort,  
                :email, :landesvorwahl,  :vorwahl,  :rufnummer,  
                :handy_landesvorwahl,  :handy_vorwahl,  :handy_rufnummer, 
                :fax_landesvorwahl,  :fax_vorwahl, :fax_rufnummer, 
                :hinweis, :aufmerksam, :Anmeldung_Quellinfo, :FZO_Anzahl,  
                :tagesdatum, :uhrzeit, :ipadresse, 
                :GL_Res_Titel,  
                :FZ_online_Geschwisterrabatt, :FZ_online_Optionsfeld_1, :FZ_online_Optionsfeld_1_Beschr, 
                :FZ_online_Optionsfeld_2, :FZ_online_Optionsfeld_2_Beschr, :FZ_online_Optionsfeld_3, :FZ_online_Optionsfeld_3_Beschr,
                :FZ_GA, :Zufallszahl, :browser);");
    $Erg = $stmt->execute(array(
        ':Anmeldung_Zufallscode' => $Anmeldung_Zufallscode,
        ':FZ_ID' => $FZ_ID,
        ':FZ_online_Status_Person' => $PersFZ_Status_Person,
        ':nachname' => $nachname,
        ':vorname' => $vorname,
        ':geburtsdatum' => $geburtsdatum,
        ':geschlecht' => $Pers_Geschlecht,
        ':religion' => $Pers_Religion,
        ':strasse' => $strasse,
        ':hausnummer' => $hausnummer,
        ':bis' => $bis,
        ':buchstabe' => $buchstabe,
        ':zusatz' => $zusatz,
        ':plz' => $plz,
        ':ort' => $ort,
        ':email' => $email,
        ':landesvorwahl' => $landesvorwahl,
        ':vorwahl' => $vorwahl,
        ':rufnummer' => $rufnummer,
        ':handy_landesvorwahl' => $handy_landesvorwahl,
        ':handy_vorwahl' => $handy_vorwahl,
        ':handy_rufnummer' => $handy_rufnummer,
        ':fax_landesvorwahl' => $fax_landesvorwahl,
        ':fax_vorwahl' => $fax_vorwahl,
        ':fax_rufnummer' => $fax_rufnummer,
        ':hinweis' => $hinweis,
        ':aufmerksam' => $aufmerksam,
        ':Anmeldung_Quellinfo' => $Anmeldung_Quellinfo,
        ':FZO_Anzahl' => $FZO_Anzahl,
        ':tagesdatum' => $tagesdatum,
        ':uhrzeit' => $uhrzeit,
        ':ipadresse' => $ipadresse,
        ':GL_Res_Titel' => $GL_Res_Titel,
        ':FZ_online_Geschwisterrabatt' => $FZ_online_Geschwisterrabatt,
        ':FZ_online_Optionsfeld_1' => $FZ_online_Optionsfeld_1,
        ':FZ_online_Optionsfeld_1_Beschr' => $FZ_online_Optionsfeld_1_Beschr,
        ':FZ_online_Optionsfeld_2' => $FZ_online_Optionsfeld_2,
        ':FZ_online_Optionsfeld_2_Beschr' => $FZ_online_Optionsfeld_2_Beschr,
        ':FZ_online_Optionsfeld_3' => $FZ_online_Optionsfeld_3,
        ':FZ_online_Optionsfeld_3_Beschr' => $FZ_online_Optionsfeld_3_Beschr,
        ':FZ_GA' => $FZ_GA,
        ':Zufallszahl' => $Zufallszahl,
        ':browser' => $browser));
}   
   
if ($Erg == TRUE) {
    $ID = $Conn->lastInsertId();
}

   


//Bei einer Gruppenanmeldung durch den Gruppenleiter die neue Gruppe erzeugen
if ($FZ_GA == "1") {
    $GL_Email = $email;

    //SQL-String um eine Gruppe in die Tabelle einzutragen
    $stmt = $Conn->prepare("INSERT INTO Ressourcen (Res_Eintrag_intern, Res_Nutzer_intern, FZ_ID, Pers_Emailadresse, XML_ID, Res_Zugangscode, Res_Kategorie, Res_Titel) " . 
        "VALUES (:tagesdatum, :name, :FZ_ID, :email, :ID, :Zufallszahl, 100, :GL_Res_Titel);");


    $Erg = $stmt->execute(array(
        ':tagesdatum' => $tagesdatum,
        ':name' => $vorname . ' ' . $nachname,
        ':FZ_ID' => $FZ_ID,
        ':email' => $email,
        ':ID' => $ID,
        ':Zufallszahl' => $Zufallszahl,
        ':GL_Res_Titel' => $GL_Res_Titel));

    //Das Eintragen war erfolgreich
    if ($Erg==TRUE) {
        //ID der eingetragenen Gruppe holen
        $GL_Res_ID = $Conn->lastInsertId();

        //Änderung anwenden
        $stmt = $Conn->prepare("UPDATE Anmeldung SET XML_Gruppe_ID=:GL_Res_ID WHERE Anmeldung_ID=:ID");
        $Erg = $stmt->execute(array(
                                    ':GL_Res_ID' => $GL_Res_ID, 
                                    ':ID' => $ID));

    } else {
        echo (("<p>Fehler: Die Gruppe '" . h($GL_Res_Titel) . "' konnte nicht richtig in die Datenbank eingetragen werden!<br></p>"));
    }
}

//*** Ausgewählte Zusatzoptionen in die Tabelle eintragen, soweit diese ausgewählt wurden
if ($FZO_Anzahl > 0) {
    $stmt = $Conn->prepare('INSERT INTO Anmeldung_Res (Anmeldung_ID, FZ_ID, FZO_ID, FZO_Titel, Res_ID, Res_Titel) ' .  
    'VALUES (:ID, :FZ_ID, :FZO_ID, :FZO_Titel, :Res_ID, :Res_Auswahl);');
    for ($i = 1; $i < $FZO_Anzahl + 1; $i++) {
        $Erg = $stmt->execute(array(
            ':ID' => $ID,
            ':FZ_ID' => $FZ_ID,
            ':FZO_ID' => $FZO_ID[$i],
            ':FZO_Titel' => $FZO_Titel[$i],
            ':Res_ID' => $Res_ID[$i],
            ':Res_Auswahl' => $Res_Auswahl[$i],));
    
        if ($Erg == TRUE) {
            $IDWS = $Conn->lastInsertId();
        } else {
        }
    }
}




//Das Geburtsdatum umformatieren
list($Jahr, $Monat, $Tag) = explode("-", $geburtsdatum);
$geburtsdatum_formatiert = $Tag . "." . $Monat . "." . $Jahr;



//*** Jetzt ein Email an den angemeldeten Teilnehmer oder Gruppenleiter versenden***

//Absendervariablen zusammenstellen
$sender = "$VER_mittel - Onlineanmeldung";
$sendermail = "$VER_Email";
$text = "<html><head>";


//Betreff und Textbeginn für normale Teilnehmer
If (($FZ_GA<>"1") && ($Res_Zugangscode==""))
   {
   $empfaenger = $email;
   $betreff = "Anmeldung $FZ_Geschlecht $FZ_Titel in $FZ_Ort (automatisch erstelltes Bestätigungsemail)";
   $text .= ("<title>Anmeldung " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . " in " . h($FZ_Ort) . " (automatisch erstelltes Bestätigungsemail)</title>");
   }

//Betreff und Textbeginn für Anmeldungen von Gruppenleitern
If ($FZ_GA=="1")
   {
   $empfaenger = $email;
   $betreff = "Gruppenanmeldung $FZ_Geschlecht $FZ_Titel in $FZ_Ort (automatisch erstelltes Bestätigungsemail)";
   $text .= ("<title>Gruppenanmeldung " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . " in " . h($FZ_Ort) . " (automatisch erstelltes Bestätigungsemail)</title>");
   }

//Betreff und Textbeginn für Anmeldungen eines neuen Gruppenmitgliedes durch den Gruppenleitern
If ($Res_Zugangscode<>"")
   {
   $empfaenger = $GL_Email;
   $betreff = "Neue Anmeldung eines Gruppenmitglieds $FZ_Geschlecht $FZ_Titel in $FZ_Ort (automatisch erstelltes Bestätigungsemail)";
   $text .= ("<title>Neue Anmeldung eines Gruppenmitglieds " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . " in " . h($FZ_Ort) . " (automatisch erstelltes Bestätigungsemail)</title>");
   
   If ($email<>"")
       {
       $empfaengerCC = $email;
       }
  
   }

   

//Formatierung und weitere Daten im Kopf des Quellcodes
$text .= "<style type='text/css'>
          body { background-color:#FFFFFF;
                 margin-left:10px; }
          p,li,td  { font-size:80%;
                     line-height:100%;
                     font-family:Arial,sans-serif; }
          </style>
          </head>
          <body>";



//Weiterer Text für normale Teilnehmer
If (($FZ_GA<>"1") && ($Res_Zugangscode==""))
   {
   $text .= ("<p><b>" . h($anrede) . " " . h($vorname) . ",</b></p>
             <p>mit diesem automatisch erstellten Email bestätigen wir Dir, dass Du Dich eben auf unserer Webseite " . h($VER_Webseite) . " " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . " in " . h($FZ_Ort) . " angemeldet hast.</p>
             <p>Dieses Email ist aber noch <b>keine</b> gültige Anmeldebestätigung. Diese erhältst Du in den nächsten Tagen durch unser Büro per Email zugesandt.</p>
             <p>Sollte die Anmeldung nicht durch Dich veranlasst worden sein, so schreib uns bitte so schnell wie möglich ein Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>, damit wir die Anmeldung wieder stornieren können.</p>");
   }


//Weiterer Text für Anmeldungen von Gruppenleitern
If ($FZ_GA=="1")
   {
   $text .= ("<p><b>" . h($anrede) . " " . h($vorname) . ",</b></p>
             <p>mit diesem automatisch erstellten Email bestätigen wir Dir, dass Du Dich als Gruppenleiter auf unserer Webseite " . h($VER_Webseite) . " " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . " in " . h($FZ_Ort) . " angemeldet hast.</p>
             <p>Dieses Email ist aber noch <b>keine</b> gültige Anmeldebestätigung. Diese erhältst Du in den nächsten Tagen durch unser Büro per Email zugesandt.</p>
             <p>Sollte die Anmeldung als Gruppenleiter nicht durch Dich veranlasst worden sein, so schreib uns bitte so schnell wie möglich ein Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>, damit wir die Anmeldung wieder stornieren können.</p>
             <p>Um einen neuen Teilnehmer Deiner Gruppe online anzumelden, klicke bitte auf den nachfolgenden Link:<br>");
   $text .= ("<a href='" . h($VER_Webseite_Anmeldung) . "/formular.php?fz=" . h($FZ_ID) . "&gl=" . h($Zufallszahl) . "'>" . h($VER_Webseite_Anmeldung) . "/formular.php?fz=" . h($FZ_ID) . "&gl=" . h($Zufallszahl) . "</a></p>"); 
   }


//Weiterer Text für eine neue Teilnehmeranmeldung des Gruppenleiters
If ($Res_Zugangscode<>"")
   {
   $text .= ("<p><b>Lieber Gruppenleiter,</b></p>
             <p>mit diesem automatisch erstellten Email bestätigen wir Dir, dass Du als Gruppenleiter auf unserer Webseite " . h($VER_Webseite) . " einen neuen Teilnehmer " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . " in " . h($FZ_Ort) . " angemeldet hast.</p>
             <p>Dieses Email ist aber noch <b>keine</b> gültige Anmeldebestätigung. Diese erhältst Du in den nächsten Tagen durch unser Büro per Email zugesandt.</p>
             <p>Sollte die Anmeldung des neuen Teilnehmers Deiner Gruppe nicht durch Dich veranlasst worden sein, so schreib uns bitte so schnell wie möglich ein Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>, damit wir die Anmeldung wieder stornieren können.</p>");
   }





//Angaben zur Person - für beide Anmeldearten
$text .= ("<p>Folgende Angaben wurden in unsere Datenbank eingetragen:</p>
<table width=500px border=0 cellspacing=2>
<td width='200px'></td><td width='300px'>
<tr><td>Maßnahmenart:</td><td>" . h($FZ_Art) . "</td></tr>
<tr><td>Titel:</td><td>" . h($FZ_Titel) . "</td></tr>
<tr><td>Ort:</td><td>" . h($FZ_Ort) . "</td></tr>
<tr><td>Land:</td><td>" . h($FZ_Land) . "</td></tr>
<tr><td>Beginn:</td><td>" . h($FZ_Beginn) . "</td></tr>
<tr><td>Ende:</td><td>" . h($FZ_Ende) . "</td></tr>");


If ($FZ_GA=="1")
   {
   $text .= "<tr><td>Anmeldung als:</td><td>Gruppenleiter</td></tr>";
   }
   ELSE
   {
   $text .= ("<tr><td>Anmeldung als:</td><td>" . h($FZ_online_Status_Person) . "</td></tr>");
   }

$text .= ("<tr><td>Nachname:</td><td>" . h($nachname) . "</td></tr>
<tr><td>Vorname:</td><td>" . h($vorname) . "</td></tr>
<tr><td>Geburtsdatum:</td><td>" . h($geburtsdatum_formatiert) . "</td></tr>
<tr><td>Geschlecht:</td><td>" . h($geschlecht) . "</td></tr>");

If ($religion<>"")
   {
   $text .= ("<tr><td>Religion:</td><td>" . h($religion) . "</td></tr>");
   }

$text .= ("<tr><td>Straße, Nr.:</td><td>" . h($strasse) . ", " . h($hausnummer) . " " . h($buchstabe) . "</td></tr>
<tr><td>PLZ, Ort:</td><td>" . h($plz) . ", " . h($ort) . "</td></tr>
<tr><td>Emailadresse:</td><td>" . h($email) . "</td></tr>");


//Variable Inhalte einfügen
If ($rufnummer<>"")
   {
   $text .= ("<tr><td>Telefonnummer:</td><td>" . h($landesvorwahl) . " (" . h($vorwahl) . ") " . h($rufnummer) . "</td></tr>");
   }

If ($handy_rufnummer<>"")
   {
   $text .= ("<tr><td>Handynummer:</td><td>" . h($handy_landesvorwahl) . " (" . h($handy_vorwahl) . ") " . h($handy_rufnummer) . "</td></tr>");
   }

If ($fax_rufnummer<>"")
   {
   $text .= ("<tr><td>Faxnummer:</td><td>" . h($fax_landesvorwahl) . " (" . h($fax_vorwahl) . ") " . h($fax_rufnummer) . "</td></tr>");
   }

If ($hinweis<>"")
   {
   $text .= ("<tr><td>Hinweis:</td><td>" . h($hinweis) . "</td></tr>");
   }         

If ($aufmerksam<>"")
   {
   $text .= ("<tr><td>Aufmerksam gew. durch:</td><td>" . h(Funktion_Kat_Klartext(null, 44, $aufmerksam)) . "</td></tr>");
   }

//Die Angaben zur Gruppe vom Text differenzieren 
If ($GL_Res_Titel<>"")
   {
   
   //Normale Teilnehmer
   If ($FZ_GA<>"1")
      {
      $text .= ("<tr><td>Anmeldung mit Gruppe:</td><td>" . h($GL_Res_Titel) . "</td></tr>");
      }
   
      //Gruppenleiter
      ELSE
      {
      $text .= ("<tr><td>Anmeldung der Gruppe:</td><td>" . h($GL_Res_Titel) . "</td></tr>");
      }
   }


// Falls Zusatzoptionen vorhanden sind und ausgewählt wurden, diese einfügen
If ($FZO_Anzahl>0)
   {

   FOR($i = 1; $i < $FZO_Anzahl + 1; $i++)
      {
      $text .= (("<tr><td>" . h($FZO_Titel[$i]) . ":</td><td>" . h($Res_Auswahl[$i]) . "</td></tr>"));
      }

   }


//Geschwisterrabatt und Optionsfelder der Freizeit
$text .= Zusatzfelder_Mailzeilen();


//Jetzt den restlichen Text zusammenstellen
$text .= ("<tr><td>Anmeldedatum:</td><td>" . h($tagesdatum_formatiert) . "</td></tr>
</table><br>
<p>Falls sich Deine Anschrift, E-Mailadresse oder telefonische Erreichbarkeit in der nächsten Zeit ändert, informiere uns bitte, damit wir Deinen Eintrag in unserer Datenbank entsprechend ändern können.</p>
<p>Liebe Grüße</p>
<p>Dein Team des " . h($VER_mittel) . "</p><br>
<p><b><FONT COLOR='#7FBA00'>" . h($VER_Bezeichnung) . "</font></b><br>
" . h($VER_Strasse) . "<br>
" . h($VER_PLZ_Ort) . "<br><br>
<b>T</b> " . h($VER_Telefon) . "<br>
<b>F</b> " . h($VER_Fax) . "<br><br>
<b>E</b> <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a><br>
<a href='" . h($VER_Webseite) . "'>" . h($VER_Webseite) . "</a></p></body>
");


//Mail versenden, falls die Option für die Freizeit eingestellt ist
//Mailbegrenzung: die Anmeldung bleibt gespeichert, nur die Bestätigungsmail unterbleibt
If ($FZ_online_Mail_TN==-1 && Mailversand_erlaubt())
   {
   Mail_senden($empfaenger, $betreff, $text, array("absendername" => $sender, "cc" => $empfaengerCC));
   }



//*** Jetzt das Email an den Verband versenden ***

//Empfängervariablen zusammenstellen
$empfaenger = "$VER_Email";
$sender = "$VER_mittel - Onlineanmeldung";
$sendermail = "$VER_Email";
$text = "<html><head>";


//Betreff und Textbeginn für normale Teilnehmer
If (($FZ_GA<>"1") && ($Res_Zugangscode==""))
   {
   $betreff = "Anmeldung $FZ_Geschlecht $FZ_Titel in $FZ_Ort (automatisch erstelltes Bestätigungsemail)";
   $text .= ("<title>Anmeldung " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . " in " . h($FZ_Ort) . " (automatisch erstelltes Bestätigungsemail)</title>");   
   }


//Betreff und Textbeginn für Anmeldungen von Gruppenleitern
If ($FZ_GA=="1")
   {
   $betreff = "Gruppenanmeldung $FZ_Geschlecht $FZ_Titel in $FZ_Ort (automatisch erstelltes Bestätigungsemail)";
   $text .= ("<title>Gruppenanmeldung " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . " in " . h($FZ_Ort) . " (automatisch erstelltes Bestätigungsemail)</title>");
   }


//Betreff und Textbeginn für Anmeldungen eines neuen Gruppenmitgliedes durch den Gruppenleitern
If ($Res_Zugangscode<>"")
   {
   $betreff = "Neue Anmeldung eines Gruppenmitglieds $FZ_Geschlecht $FZ_Titel in $FZ_Ort (automatisch erstelltes Bestätigungsemail)";
   $text .= ("<title>Neue Anmeldung eines Gruppenmitglieds " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . " in " . h($FZ_Ort) . " (automatisch erstelltes Bestätigungsemail)</title>");
   }



//Formatierung und weitere Daten im Kopf des Quellcodes
$text .= ("<style type='text/css'>
          body { background-color:#FFFFFF;
                 margin-left:10px; }
          p,li,td  { font-size:80%;
                     line-height:100%;
                     font-family:Arial,sans-serif; }
          </style>
          </head>
          <body>
          <p><b>Liebes Team des " . h($VER_mittel) . ",</b></p>");


   
//Weiterer Text für normale Teilnehmer
If (($FZ_GA<>"1") && ($Res_Zugangscode==""))
   {
   $text .= ("<p>Es ist eine neue Freizeitanmeldung über die Internetseite " . h($VER_Webseite) . " in die Onlinedatenbank eingetragen worden. Die Anmeldung kann in der Munus-Datenbank im Büro über die Importfunktion eingelesen werden.</p>
             <p>Folgende Angaben wurden durch den Teilnehmer in unsere Datenbank eingetragen:</p>");
   }


//Weiterer Text für Anmeldungen von Gruppenleitern
If ($FZ_GA=="1")
   {
   $text .= ("<p>Es ist eine neue Gruppenanmeldung eines Gruppenleiters über die Internetseite " . h($VER_Webseite) . " in die Onlinedatenbank eingetragen worden. Die Anmeldung kann in der Munus-Datenbank im Büro über die Importfunktion eingelesen werden.</p>
             <p>Folgende Angaben des Gruppenleiters wurden in unsere Datenbank eingetragen:</p>"); 
   }


//Weiterer Text für eine neue Teilnehmeranmeldung des Gruppenleiters
If ($Res_Zugangscode<>"")
   {
   $text .= ("<p>Es ist eine neue Teilnehmeranmeldung durch einen Gruppenleiter über die Internetseite " . h($VER_Webseite) . " in die Onlinedatenbank eingetragen worden. Die Anmeldung kann in der Munus-Datenbank im Büro über die Importfunktion eingelesen werden.</p>
             <p>Folgende Angaben des Teilnehmers wurden durch den Gruppenleiter in unsere Datenbank eingetragen:</p>"); 
   }





//Angaben zur Person - für beide Anmeldearten
$text .= ("<table width=500px border=0 cellspacing=2>
          <td width='200px'></td><td width='300px'>
          <tr><td>Maßnahmenart:</td><td>" . h($FZ_Art) . "</td></tr>
          <tr><td>Titel:</td><td>" . h($FZ_Titel) . "</td></tr>
          <tr><td>Ort:</td><td>" . h($FZ_Ort) . "</td></tr>
          <tr><td>Land:</td><td>" . h($FZ_Land) . "</td></tr>
          <tr><td>Beginn:</td><td>" . h($FZ_Beginn) . "</td></tr>
          <tr><td>Ende:</td><td>" . h($FZ_Ende) . "</td></tr>
          <tr><td>Anmeldung als:</td><td>" . h($FZ_online_Status_Person) . "</td></tr>
          <tr><td>Nachname:</td><td>" . h($nachname) . "</td></tr>
          <tr><td>Vorname:</td><td>" . h($vorname) . "</td></tr>");

If ($VER_Format_Bestätigungsmails==1)
   {
   $text .= ("<tr><td>Geburtsdatum:</td><td>" . h($geburtsdatum_formatiert) . "</td></tr>
             <tr><td>Geschlecht:</td><td>" . h($geschlecht) . "</td></tr>");
   }


          
If ($religion<>"" AND $VER_Format_Bestätigungsmails==1)
   {
   $text .= ("<tr><td>Religion:</td><td>" . h($religion) . "</td></tr>");
   }
          

If ($VER_Format_Bestätigungsmails==1)
   {
   $text .= ("<tr><td>Straße, Nr.:</td><td>" . h($strasse) . ", " . h($hausnummer) . " " . h($buchstabe) . "</td></tr>
             <tr><td>PLZ, Ort:</td><td>" . h($plz) . ", " . h($ort) . "</td></tr>
             <tr><td>Emailadresse:</td><td>" . h($email) . "</td></tr>");
   }          


//Variable Inhalte einfügen
If ($rufnummer<>"" AND $VER_Format_Bestätigungsmails==1)
   {
   $text .= ("<tr><td>Telefonnummer:</td><td>" . h($landesvorwahl) . " (" . h($vorwahl) . ") " . h($rufnummer) . "</td></tr>");
   }

If ($handy_rufnummer<>"" AND $VER_Format_Bestätigungsmails==1)
   {
   $text .= ("<tr><td>Handynummer:</td><td>" . h($handy_landesvorwahl) . " (" . h($handy_vorwahl) . ") " . h($handy_rufnummer) . "</td></tr>");
   }

If ($fax_rufnummer<>"" AND $VER_Format_Bestätigungsmails==1)
   {
   $text .= ("<tr><td>Faxnummer:</td><td>" . h($fax_landesvorwahl) . " (" . h($fax_vorwahl) . ") " . h($fax_rufnummer) . "</td></tr>");
   }

If ($hinweis<>"" AND $VER_Format_Bestätigungsmails==1)
   {
   $text .= ("<tr><td>Hinweis:</td><td>" . h($hinweis) . "</td></tr>");
   }         

If ($aufmerksam<>"" AND $VER_Format_Bestätigungsmails==1)
   {
   $text .= ("<tr><td>Aufmerksam gew. durch:</td><td>" . h(Funktion_Kat_Klartext(null, 44, $aufmerksam)) . "</td></tr>");
   }


//Die Angaben zur Gruppe bei normalen Teilnehmern
If (($FZ_GA<>"1") AND ($Res_Zugangscode=="") AND $GL_Res_Titel<>"")
   {
   $text .= ("<tr><td>Anmeldung mit Gruppe:</td><td>" . h($GL_Res_Titel) . "</td></tr>");
   }


//Die Angaben zur Gruppe einer einer Anmeldung eines Gruppenleiters
If ($FZ_GA=="1")
   {
   $text .= ("<tr><td>Anmeldung der Gruppe:</td><td>" . h($GL_Res_Titel) . "</td></tr>");
   $text .= ("<tr><td>Zugangscode / Link:</td><td><a href='" . h($VER_Webseite_Anmeldung) . "/formular.php?fz=" . h($FZ_ID) . "&gl=" . h($Zufallszahl) . "'>" . h($Zufallszahl) . "</a></td></tr>");
   }


//Die Angaben zur Gruppe bei einer Teilnehmeranmeldung durch den Gruppenleiter
If ($Res_Zugangscode<>"")
   {
   $text .= ("<tr><td>Anmeldung mit Gruppe:</td><td>" . h($GL_Res_Titel) . "</td></tr>");
   $text .= ("<tr><td>Zugangscode / Link:</td><td><a href='" . h($VER_Webseite_Anmeldung) . "/formular.php?fz=" . h($FZ_ID) . "&gl=" . h($Res_Zugangscode) . "'>" . h($Res_Zugangscode) . "</a></td></tr>"); 
   }



// Falls Zusatzoptionen vorhanden sind und ausgewählt wurden, diese einfügen
If ($FZO_Anzahl>0 AND $VER_Format_Bestätigungsmails==1)
   {

   FOR($i = 1; $i < $FZO_Anzahl + 1; $i++)
      {
      $text .= (("<tr><td>" . h($FZO_Titel[$i]) . ":</td><td>" . h($Res_Auswahl[$i]) . "</td></tr>"));
      }

   }


//Geschwisterrabatt und Optionsfelder der Freizeit
If ($VER_Format_Bestätigungsmails==1)
   {
   $text .= Zusatzfelder_Mailzeilen();
   }


//Jetzt den restlichen Text zusammenstellen
If ($VER_Format_Bestätigungsmails==1)
   {
   $text .=  ("<tr><td>Anmeldedatum:</td><td>" . h($tagesdatum_formatiert) . "</td></tr>");
   }           


//Tabelle wieder schließen
$text .=  "</table><br>";



//Die Angaben zur Benachrichtigung bei normalen Teilnehmern
If (($FZ_GA<>"1") && ($Res_Zugangscode==""))
   {
   $text .= ("<p>Dem Teilnehmer wurde bereits ein automatisch generiertes Email zugesandt, welches noch einmal die Anmeldung in der Onlinedatenbank bestätigt. In diesem Email wurde darauf hingewiesen, dass es sich <b>nicht</b> um eine Anmeldebestätigung handelt, sondern diese gesondert durch den " . h($VER_mittel) . " per Email zugeschickt wird.</p><br>");
   }


//Die Angaben zur Benachrichtigung einer einer Anmeldung eines Gruppenleiters
If ($FZ_GA=="1")
   {
   $text .= ("<p>Dem Gruppenleiter wurde bereits ein automatisch generiertes Email zugesandt, welches noch einmal die Anmeldung in der Onlinedatenbank bestätigt. In diesem Email wurde darauf hingewiesen, dass es sich <b>nicht</b> um eine Anmeldebestätigung handelt, sondern diese gesondert durch den " . h($VER_mittel) . " per Email zugeschickt wird.</p><br>");
   }


//Die Angaben zur Benachrichtigung bei einer Teilnehmeranmeldung durch den Gruppenleiter
If ($Res_Zugangscode<>"")
   {
   $text .= ("<p>Dem Gruppenleiter wurde bereits ein automatisch generiertes Email zugesandt, welches noch einmal die Anmeldung des Teilnehmers in der Onlinedatenbank bestätigt. In diesem Email wurde darauf hingewiesen, dass es sich <b>nicht</b> um eine Anmeldebestätigung handelt, sondern diese gesondert durch den " . h($VER_mittel) . " per Email zugeschickt wird. Der Teilnehmer selbst wurde noch nicht über die Anmeldung benachrichtigt.</p><br>");
   }




$text .=  ("<p>Liebe Grüße</p>
<p>" . h($VER_mittel) . " Onlinedatenbank</p><br>
<p><b><FONT COLOR='#7FBA00'>" . h($VER_Bezeichnung) . "</font></b><br>
" . h($VER_Strasse) . "<br>
" . h($VER_PLZ_Ort) . "<br><br>
<b>T</b> " . h($VER_Telefon) . "<br>
<b>F</b> " . h($VER_Fax) . "<br><br>
<b>E</b> <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a><br>
<a href='" . h($VER_Webseite) . "'>" . h($VER_Webseite) . "</a></p></body>");



//Mail versenden, falls die Option für die Freizeit eingestellt ist
If ($FZ_online_Mail_VER==-1)
   {
      Mail_senden($empfaenger, $betreff, $text, array("absendername" => $sender));
   }





//*** GGf. noch einen Zusatztext ausgeben ***

//Anmeldung eines ganz normalen Freizeitteilnehmers ohne Gruppe
If ($FZ_GA<>"1" AND $Res_Zugangscode=="")
   {
   ECHO (("<form action=formular.php?fz=" . h($FZ_ID) . " method=post>") . $zu);
   ECHO ("<input type=Submit name=submit value='Weitere Anmeldung zur gleichen Maßnahme'></FORM>" . $zu);

   ECHO (("<form action=formular.php?fz=" . h($FZ_ID) . "&AST=" . h($strasse) . "&ANR=" . h($hausnummer) . "&ABS=" . h($buchstabe) . "&APL=" . h($plz) . "&AOR=" . h($ort) . "&EMA=" . h($email) . "&TVW=" . h($vorwahl) . "&TRN=" . h($rufnummer) . "&HVW=" . h($handy_vorwahl) . "&HRN=" . h($handy_rufnummer) . " method=post>") . $zu);
   ECHO ("<input type=Submit name=submit value='Weitere Anmeldung mit gleichen Adressdaten'></FORM>" . $zu); 
   }


//Neue Gruppenanmeldung
If ($FZ_GA=="1" AND $Res_Zugangscode=="")
   {
   ECHO (("<form action=formular.php?fz=" . h($FZ_ID) . "&gl=" . h($Zufallszahl) . " method=post>") . $zu);
   ECHO ("<input type=Submit name=submit value='Weitere Anmeldung eines Gruppenmitglieds'></FORM>" . $zu);
   }


//Neue Anmeldung zu bestehender Gruppe
If ($Res_Zugangscode<>"")
   {
   ECHO (("<form action=formular.php?fz=" . h($FZ_ID) . "&gl=" . h($Res_Zugangscode) . " method=post>") . $zu);
   ECHO ("<input type=Submit name=submit value='Weitere Anmeldung eines Gruppenmitglieds'></FORM>" . $zu);
   }





/** Zeilen der Bestätigungsmails für Geschwisterrabatt und Optionsfelder (Werte maskiert) */
function Zusatzfelder_Mailzeilen(): string
{
    global $FZ_online_Geschwisterrabatt_aktiv, $FZ_online_Geschwisterrabatt;
    $zeilen = "";
    if ($FZ_online_Geschwisterrabatt_aktiv <> "") {
        $zeilen .= "<tr><td>Geschwisterrabatt:</td><td>" . ($FZ_online_Geschwisterrabatt == -1 ? "beantragt" : "nein") . "</td></tr>";
    }
    for ($i = 1; $i <= 3; $i++) {
        $beschreibung = (string)($GLOBALS["FZ_online_Optionsfeld_" . $i . "_Beschr"] ?? "");
        if ($beschreibung <> "") {
            $zeilen .= "<tr><td>" . h($beschreibung) . ":</td><td>" . h((string)($GLOBALS["FZ_online_Optionsfeld_" . $i] ?? "")) . "</td></tr>";
        }
    }
    return $zeilen;
}


//Alle Variablen löschen
foreach (array_keys($GLOBALS) as $k) unset($$k);
unset($k);


?>
<script src='script.js'></script> 
</BODY>
</HTML>

   

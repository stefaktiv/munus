<?PHP 

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";


//Ausgabevariable definieren / leeren
$Preisänderung = 0;
$Geschwisterrabatt_Hinweis = "";
$strAusgabe = '';
$zu = "\n";



//Freizeitvariablen übernehmen
$FZ_ID = $_POST['FZ_ID'] ?? "";
$FZ_Art = $_POST['FZ_Art'] ?? "";
$FZ_Ort = $_POST['FZ_Ort'] ?? "";
$FZ_Land = $_POST['FZ_Land'] ?? "";
$FZ_Alter_min = $_POST['FZ_Alter_min'] ?? "";
$FZ_Alter_max = $_POST['FZ_Alter_max'] ?? "";
$FZ_Beginn = $_POST['FZ_Beginn'] ?? "";
$FZ_Ende = $_POST['FZ_Ende'] ?? "";
$Datumstext = $_POST['Datumstext'] ?? "";
$FZ_Preis = $_POST['FZ_Preis'] ?? "";
$FZ_Frühbucherrabatt = $_POST['FZ_Frühbucherrabatt'] ?? "";
$FZ_Frühbucherrabatt_Datum = $_POST['FZ_Frühbucherrabatt_Datum'] ?? "";
$FZ_Frühbucherrabatt_Preis = $_POST['FZ_Frühbucherrabatt_Preis'] ?? "";
$FZ_Anzahlung = $_POST['FZ_Anzahlung'] ?? "";
$FZ_Mitarbeiterpreis = $_POST['FZ_Mitarbeiterpreis'] ?? "";
$FZ_TN_max = $_POST['FZ_TN_max'] ?? "";
$FZ_TN_min = $_POST['FZ_TN_min'] ?? "";
$FZ_Titel = $_POST['FZ_Titel'] ?? "";
$FZ_Titel_Geschlecht = $_POST['FZ_Titel_Geschlecht'] ?? "";
$FZ_Geschlecht = $_POST['FZ_Geschlecht'] ?? "";
//Anzahl der Freizeitoptionen nur als Ganzzahl von 0 bis 100 übernehmen
$FZO_Anzahl = min(max(Eingabe_Zahl($_POST['FZO_Anzahl'] ?? ""), 0), 100);
$FZO_Anzahl_Hash = $_POST['FZO_Anzahl_Hash'] ?? "";
$FZ_online_Mail_VER = $_POST['FZ_online_Mail_VER'] ?? "";
$FZ_online_Mail_TN = $_POST['FZ_online_Mail_TN'] ?? "";
$FZ_online_Einzelanmeldung = $_POST['FZ_online_Einzelanmeldung'] ?? "";
$FZ_online_Gruppenanmeldung = $_POST['FZ_online_Gruppenanmeldung'] ?? "";
$Res_Titelnanmeldung = $_POST['Res_Titelnanmeldung'] ?? "";
$Anmeldung_Quellinfo = $_POST['Anmeldung_Quellinfo'] ?? "";
$FZ_online_Fahrgemeinschaften = $_POST['FZ_online_Fahrgemeinschaften'] ?? "";
$FZ_online_Zusatztext_5 = $_POST['FZ_online_Zusatztext_5'] ?? "";
$FZ_online_Zusatztext_6 = $_POST['FZ_online_Zusatztext_6'] ?? "";


//Variablen der Gruppenanmeldung übernehmen 
$FZ_GA = $_POST['FZ_GA'] ?? "";
$GL_Res_ID = $_POST['GL_Res_ID'] ?? "";
$Res_ID_intern = $_POST['Res_ID_intern'] ?? "";
$Pers_ID = $_POST['Pers_ID'] ?? "";
$XML_ID = $_POST['XML_ID'] ?? "";
$GL_Res_Titel = trim((string)($_POST['GL_Res_Titel'] ?? ""));
$Res_Zugangscode = trim((string)($_POST['Res_Zugangscode'] ?? ""));
$GL_Email = trim((string)($_POST['GL_Email'] ?? ""));


//Benutzereingaben übernehmen
$FZ_online_Status_Person = $_POST['status'] ?? "";
//Code der Mitarbeiteranmeldung (nur bei Mitarbeitern, siehe formular.php)
$ma_code = Mitarbeitercode_normalisieren($_POST['ma_code'] ?? "");
$nachname = trim((string)($_POST['nachname'] ?? ""));
$vorname = trim((string)($_POST['vorname'] ?? ""));
$geburtstag = trim((string)($_POST['geburtstag'] ?? ""));
$geburtsmonat = trim((string)($_POST['geburtsmonat'] ?? ""));
$geburtsjahr = trim((string)($_POST['geburtsjahr'] ?? ""));
$geschlecht = $_POST['geschlecht'] ?? "";
$religion = $_POST['religion'] ?? "";
$strasse = trim((string)($_POST['strasse'] ?? ""));
$hausnummer = trim((string)($_POST['hausnummer'] ?? ""));
$bis = trim((string)($_POST['bis'] ?? ""));
$buchstabe = trim((string)($_POST['buchstabe'] ?? ""));
$zusatz = trim((string)($_POST['zusatz'] ?? ""));
$plz =trim((string)($_POST['plz'] ?? ""));
$ort = trim((string)($_POST['ort'] ?? ""));
$email = trim((string)($_POST['email'] ?? ""));
$landesvorwahl = $_POST['landesvorwahl'] ?? "";
$vorwahl = trim((string)($_POST['vorwahl'] ?? ""));
$rufnummer = trim((string)($_POST['rufnummer'] ?? ""));
$handy_landesvorwahl = $_POST['handy_landesvorwahl'] ?? "";
$handy_vorwahl = trim((string)($_POST['handy_vorwahl'] ?? ""));
$handy_rufnummer = trim((string)($_POST['handy_rufnummer'] ?? ""));
$fax_landesvorwahl = $_POST['fax_landesvorwahl'] ?? "";
$fax_vorwahl = trim((string)($_POST['fax_vorwahl'] ?? ""));
$fax_rufnummer = trim((string)($_POST['fax_rufnummer'] ?? ""));

//Ohne Rufnummer auch keine Landesvorwahl übernehmen. Muss vor der Prüfsumme geschehen,
//damit alle Formularschritte mit denselben Werten rechnen.
if (trim($handy_vorwahl . $handy_rufnummer) === "") { $handy_landesvorwahl = ""; }
if (trim($fax_vorwahl . $fax_rufnummer) === "") { $fax_landesvorwahl = ""; }
$hinweis = trim((string)($_POST['hinweis'] ?? ""));
$aufmerksam = (int)Eingabe_Zahl($_POST['aufmerksam'] ?? 0);   // Katalog 44 "Aufmerksam geworden durch"
$aufmerksam = ($aufmerksam > 0) ? (string)$aufmerksam : "";
$FZ_online_Geschwisterrabatt_aktiv = $_POST['FZ_online_Geschwisterrabatt_aktiv'] ?? "";
$FZ_online_Geschwisterrabatt = $_POST['FZ_online_Geschwisterrabatt'] ?? "";

$FZ_online_Optionsfeld_1 = $_POST['FZ_online_Optionsfeld_1'] ?? "";
$FZ_online_Optionsfeld_1_aktiv = $_POST['FZ_online_Optionsfeld_1_aktiv'] ?? "";
$FZ_online_Optionsfeld_1_Beschr = $_POST['FZ_online_Optionsfeld_1_Beschr'] ?? "";

$FZ_online_Optionsfeld_2 = $_POST['FZ_online_Optionsfeld_2'] ?? "";
$FZ_online_Optionsfeld_2_aktiv = $_POST['FZ_online_Optionsfeld_2_aktiv'] ?? "";
$FZ_online_Optionsfeld_2_Beschr = $_POST['FZ_online_Optionsfeld_2_Beschr'] ?? "";

$FZ_online_Optionsfeld_3 = $_POST['FZ_online_Optionsfeld_3'] ?? "";
$FZ_online_Optionsfeld_3_aktiv = $_POST['FZ_online_Optionsfeld_3_aktiv'] ?? "";
$FZ_online_Optionsfeld_3_Beschr = $_POST['FZ_online_Optionsfeld_3_Beschr'] ?? "";

//Hashwerte übernehmen
$Alle_Variablen_Hash = $_POST['Alle_Variablen_Hash'] ?? "";

//Hashwert der Anzahl der Freizeitoptionen auf Manipulationen prüfen
$FZO_Anzahl_Hash_Ueberpruefung = Funktion_SHA($FZO_Anzahl, $VER_SHA_Salt);

//Hashprüfung durchführen
If (!hash_equals($FZO_Anzahl_Hash_Ueberpruefung, (string)$FZO_Anzahl_Hash))
   {
   ECHO "Bei der Übergabe der Daten hat es ein Problem gegeben. Bitte nutzen Sie die 'Zurück'-Funktion des Browsers und füllen Sie das Formular erneut aus!";
   
   DIE();
   }


//Bereinigung des Straßennamens bei Abkürzungen
$strasse = Funktion_Straße_bereinigen($strasse, "$VER_mittel DU_122");


//Hashwerte zu den Benutzereingaben generieren
$Alle_Variablen =  $FZ_ID .
                   $FZ_online_Status_Person . 
                   $nachname . 
                   $vorname .
                   $geburtsjahr . '-' . $geburtsmonat . '-' . $geburtstag .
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

//*** Hier unterscheiden, ob Zusatzoptionen ausgewählt werden können - falls ja, dann darf der übergebene Hashwert nicht falsch sein
If ($FZO_Anzahl > 0)
   {

   $Alle_Variablen_Hash_Ueberpruefung = Funktion_SHA($Alle_Variablen, $VER_SHA_Salt);
                       
   //Hashprüfung durchführen
   If ($Alle_Variablen_Hash <> $Alle_Variablen_Hash_Ueberpruefung)
      {
      ECHO "Bei der Übergabe der Daten hat es ein Problem gegeben. Bitte nutzen Sie die 'Zurück'-Funktion des Browsers und füllen Sie das Formular erneut aus!";
      
      DIE();
      }      
   }
   ELSE
   {
   $Alle_Variablen_Hash = Funktion_SHA($Alle_Variablen, $VER_SHA_Salt);
   }

$Zus_Variablen =  $FZ_online_Geschwisterrabatt .
                  $FZ_online_Optionsfeld_1 .
                  $FZ_online_Optionsfeld_1_Beschr .
                  $FZ_online_Optionsfeld_2 .
                  $FZ_online_Optionsfeld_2_Beschr .
                  $FZ_online_Optionsfeld_3 .
                  $FZ_online_Optionsfeld_3_Beschr
                  ;
$Zus_Variablen_Hash = Funktion_SHA($Zus_Variablen, $VER_SHA_Salt);


//Geschlecht der Person bereinigen, falls falsch übergeben
IF ($geschlecht=='männlichl')
   {
   $geschlecht='männlich';
   $Anmeldung_Quellinfo = $Anmeldung_Quellinfo . '// l beim Geschlecht entfernt';
   } 
IF ($geschlecht=='weiblichl')
   {
   $geschlecht='weiblich';
   $Anmeldung_Quellinfo = $Anmeldung_Quellinfo . '// l beim Geschlecht entfernt';
   } 
IF ($geschlecht=='männlichx')
   {
   $geschlecht='männlich';
   $Anmeldung_Quellinfo = $Anmeldung_Quellinfo . '// x beim Geschlecht entfernt';
   } 
IF ($geschlecht=='weiblichx')
   {
   $geschlecht='weiblich';
   $Anmeldung_Quellinfo = $Anmeldung_Quellinfo . '// x beim Geschlecht entfernt';
   } 



//Bestimmen der richtigen Anrede der Freizeit
If ($FZ_Titel_Geschlecht == "die")
   {
   $FZ_Geschlecht = "zur";
   }
   else
   {
   $FZ_Geschlecht = "zum";
   }   


IF (isset ($_POST['FZ_online_Geschwisterrabatt'])) 
    {
    If ($_POST['FZ_online_Geschwisterrabatt'] == -1)
       {
       $FZ_online_Geschwisterrabatt=-1;   
       } 
    }

IF (isset ($_POST['FZ_online_Optionsfeld_1'])) 
   {
   If ($_POST['FZ_online_Optionsfeld_1'] == -1)
      {
      $FZ_online_Optionsfeld_1=-1;   
      }
   }
   
IF (isset ($_POST['FZ_online_Optionsfeld_2'])) 
   {
   If ($_POST['FZ_online_Optionsfeld_2'] ==-1)
      {
      $FZ_online_Optionsfeld_2=-1;   
      }
   }


//Mitarbeiter nur mit gültigem Code der Mitarbeiteranmeldung (Schutz gegen veränderte Formulare)
If ($FZ_online_Status_Person == "Mitarbeiter" && Mitarbeitercode_pruefen($FZ_ID, $ma_code) <> "ok")
   {
   Echo Funktion_Header("Mitarbeiteranmeldung") . "<p class=\"error_p\">Die Anmeldung als Mitarbeiter ist nur mit einem gültigen Code möglich. Bitte rufe das Anmeldeformular erneut auf.</p><br></body></html>";
   DIE();
   }


//Den Freizeitpreis übernehmen
If ($FZ_online_Status_Person == "Mitarbeiter")
   {
   $Preisberechnung = $FZ_Mitarbeiterpreis;
   }
   ELSE
   {
   $Preisberechnung = $FZ_Preis;   
   }




//Berechnung eines möglichen Frühbucherrabatts
If ($FZ_Frühbucherrabatt==-1 AND $FZ_online_Status_Person <> "Mitarbeiter")
   {
   $tagesdatum = Date("Y") . "-" . Date("m") . "-" . Date("d");
   
   IF ($FZ_Frühbucherrabatt_Datum>=$tagesdatum)
      {
      //Datum umkonvertieren & Datumstext bestimmen
      list($year,$month,$day) = explode("-",$FZ_Frühbucherrabatt_Datum);
      $FZ_Frühbucherrabatt_Datum_Temp = $day.".".$month.".".$year;

      $Basispreis = "<tr><td>Frühbucherpreis:</td><td>" . number_format($FZ_Frühbucherrabatt_Preis, 2, ",", ".") . (" Euro (bei Anmeldung bis " . h($FZ_Frühbucherrabatt_Datum_Temp) . ")</td></tr>") . $zu;
      $Preisberechnung = $FZ_Frühbucherrabatt_Preis;
      $Preisänderung = 1;
      }
      ELSE
      {
      $Basispreis = "<tr><td>Regulärer Preis:</td><td>" . number_format($FZ_Preis, 2, ",", ".") . " Euro</td></tr>" . $zu;
      }   
   }
   
   //Kein Frühbucherrabatt möglich, oder Person ist Mitarbeiter
   ELSE
   {
   If ($FZ_online_Status_Person == "Mitarbeiter")
      {
      $Basispreis = "<tr><td>Mitarbeiterpreis:</td><td>" . number_format($FZ_Preis, 2, ",", ".") . " Euro</td></tr>" . $zu;
      }
      ELSE
      {
      $Basispreis = "<tr><td>Regulärer Preis:</td><td>" . number_format($FZ_Preis, 2, ",", ".") . " Euro</td></tr>" . $zu;
      }
   }


//Titelzeile für den Header zusammenstellen
//Die Variable für eine neue Gruppenanmeldung ist leer
if ($FZ_GA == "1") {
    //Komplett neue Gruppenanmeldung
    $strTitel = "Gruppenanmeldung zu einer Freizeit - Prüfung der Angaben";
} elseif ($Res_Zugangscode <> "") {
    //Anmeldung zu einer bestehenden Gruppe
    if ($FZ_online_Status_Person == "Begleitperson") {
        $strTitel = "Anmeldung einer neuen Begleitperson - Gruppe: " . $GL_Res_Titel;
    } else {
        $strTitel = "Anmeldung eines neuen " . $FZ_online_Status_Person . "s - Gruppe: " . $GL_Res_Titel;
    }
} else {
    //Normale Anmeldung
    $strTitel = "Anmeldung zu einer Freizeit - Prüfung der Angaben";
}


//Jetzt den Header zusammenstellen
$strAusgabe = $strAusgabe . Funktion_Header($strTitel) . $zu;



//*** Jetzt die einzelnen Variablen prüfen ***
$fehler=FALSE;
$fehlermeldung="";



//*** Zusatzoptionen überprüfen
If ($FZO_Anzahl > 0)
   {
   
   //*** Die Datenprüfung war erfolgreich - jetzt die Zusatzoptionen holen
   Conn();

   // Die große Schleife für die Optionen öffnen
   If ($FZ_online_Status_Person == "Teilnehmer")
      {
      $stmt = $Conn->prepare("SELECT FZO.FZO_ID, FZO.FZO_ID_Online AS FZO_ID_online, FZO.FZO_Titel, FZO.FZO_oberste_Auswahl_als_Standard FROM Freizeitoptionen AS FZO WHERE FZO.FZ_ID=:fz_id AND FZO.FZO_ID_Online = (SELECT MAX(F2.FZO_ID_Online) FROM Freizeitoptionen AS F2 WHERE F2.FZ_ID = FZO.FZ_ID AND F2.FZO_ID = FZO.FZO_ID) AND EXISTS (SELECT 1 FROM Ressourcen AS R WHERE R.FZO_ID = FZO.FZO_ID AND R.Res_Zielgruppe IN (1, 3, 5, 7)) ORDER BY FZO.FZO_ID;");
      }

   If ($FZ_online_Status_Person == "Begleitperson")
      {
      $stmt = $Conn->prepare("SELECT FZO.FZO_ID, FZO.FZO_ID_Online AS FZO_ID_online, FZO.FZO_Titel, FZO.FZO_oberste_Auswahl_als_Standard FROM Freizeitoptionen AS FZO WHERE FZO.FZ_ID=:fz_id AND FZO.FZO_ID_Online = (SELECT MAX(F2.FZO_ID_Online) FROM Freizeitoptionen AS F2 WHERE F2.FZ_ID = FZO.FZ_ID AND F2.FZO_ID = FZO.FZO_ID) AND EXISTS (SELECT 1 FROM Ressourcen AS R WHERE R.FZO_ID = FZO.FZO_ID AND R.Res_Zielgruppe IN (2, 3, 6, 7)) ORDER BY FZO.FZO_ID;");
      }

   If ($FZ_online_Status_Person == "Mitarbeiter")
      {
      $stmt = $Conn->prepare("SELECT FZO.FZO_ID, FZO.FZO_ID_Online AS FZO_ID_online, FZO.FZO_Titel, FZO.FZO_oberste_Auswahl_als_Standard FROM Freizeitoptionen AS FZO WHERE FZO.FZ_ID=:fz_id AND FZO.FZO_ID_Online = (SELECT MAX(F2.FZO_ID_Online) FROM Freizeitoptionen AS F2 WHERE F2.FZ_ID = FZO.FZ_ID AND F2.FZO_ID = FZO.FZO_ID) AND EXISTS (SELECT 1 FROM Ressourcen AS R WHERE R.FZO_ID = FZO.FZO_ID AND R.Res_Zielgruppe IN (4, 5, 6, 7)) ORDER BY FZO.FZO_ID;");
      }

   
   $stmt->execute(array(':fz_id' => $FZ_ID));
   $Datensätze = $stmt->rowCount();

   //Falls keine Zusatzoptionen gefunden wurde, dann abbrechen
   If ($Datensätze==0)
      {
      $strAusgabe = $strAusgabe . "<p class=\"error_p\">Fehler! Unter der angegebenen ID wurde keine Zusatzoptionen gefunden!</p><br>" . $zu . "</BODY>" . $zu . "</HTML>" . $zu;
      Echo $strAusgabe;
      die();
      }
 
    //Ein leeres Array für die Freizeitoptionen erstellen
   $FZO_ID = array();
   $FZO_Titel = array();
   $Res_ID = array();
   $Res_Auswahl = array();
   $Res_Auswahl_Kosten = array();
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
   $stmt = $Conn->prepare("SELECT Res_Titel, Res_Buchung_Betrag FROM Ressourcen WHERE Res_ID=:res_id;");
   FOR($y = 1; $y < $FZO_Anzahl + 1; $y++)
      {
      $stmt->execute(array(':res_id' => $Res_ID[$y] ?? 0));
      $column = $stmt->fetch(PDO::FETCH_ASSOC);
      $Res_Auswahl[$y] = $column['Res_Titel'] ?? "";
      $Res_Auswahl_Kosten[$y] = $column['Res_Buchung_Betrag'] ?? 0;
      }
   }





// Pflichtfelder prüfen, ob etwas eingetragen wurde
Funktion_Nachname_prüfen($nachname);
Funktion_Vorname_prüfen($vorname);
Funktion_Geburtsjahr_prüfen($geburtsjahr);
Funktion_Geschlecht_prüfen($geschlecht);


If ($Res_Zugangscode<>"") {Funktion_Straße_prüfen_GA($strasse);}
If ($Res_Zugangscode=="") {Funktion_Straße_prüfen($strasse);}
If ($Res_Zugangscode<>"") {Funktion_Hausnummer_prüfen_GA($hausnummer);}
If ($Res_Zugangscode=="") {Funktion_Hausnummer_prüfen($hausnummer);}

Funktion_Hausnummer_bis_prüfen($bis);
Funktion_Adresszusatz_prüfen($zusatz);
Funktion_Buchstabe_prüfen($buchstabe);
   
If ($Res_Zugangscode<>"") {Funktion_PLZ_prüfen_GA($plz);}
If ($Res_Zugangscode=="") {Funktion_PLZ_prüfen($plz);}
If ($Res_Zugangscode<>"") {Funktion_Ort_prüfen_GA($ort);}
If ($Res_Zugangscode=="") {Funktion_Ort_prüfen($ort);}


Funktion_Optionsfeld_prüfen($FZ_online_Optionsfeld_1);
Funktion_Optionsfeld_prüfen($FZ_online_Optionsfeld_2);
Funktion_Optionsfeld_prüfen($FZ_online_Optionsfeld_3);
  
Funktion_Hinweistext_prüfen($hinweis);
If (mb_strlen($hinweis) > 250) {Pruefung_Fehler("Der Hinweistext darf höchstens 250 Zeichen lang sein.");}
Funktion_Gruppe_prüfen($GL_Res_Titel);      

If ($FZ_GA=="1" && EMPTY($GL_Res_Titel)) {Funktion_Gruppe_prüfen_GA($GL_Res_Titel);}


//E-Mailadresse prüfen bei Anmeldung eines neuen Gruppenmitgliedes   
If ($Res_Zugangscode<>"")
   {
   Funktion_Emailadresse_prüfen_GA($email);
   $email = ohneHeader($email);
   }


//E-Mailadresse prüfen bei regulärer Anmeldung oder Anmeldung des Gruppenleiters   
If ($Res_Zugangscode=="")
   {
   Funktion_Emailadresse_prüfen($email);
   $email = ohneHeader($email);
   }   

   
Funktion_Rufnummer_prüfen($vorwahl,$rufnummer);   
Funktion_Handy_prüfen($handy_vorwahl,$handy_rufnummer);
Funktion_Fax_prüfen($fax_vorwahl,$fax_rufnummer);
 

//Sonderprüfung bei Freizeitoptionen
If ($FZO_Anzahl > 0)
   {
   
   //Jetzt alle Zusatzoptionen einfügen   
   FOR($i = 1; $i < $FZO_Anzahl + 1; $i++)
      {
      IF (EMPTY($Res_Auswahl[$i]))
         {
         $fehlermeldung= $fehlermeldung . ("<p><p class=\"error_p\">Für die Freizeitoption " . h($FZO_Titel[$i]) . " wurde keine Auswahl getroffen!</p></p>");
         $fehler=TRUE;
         } 
      }
    
    $strAusgabe = $strAusgabe . "<br>" . $zu;  
    }




//Falls ein Fehler festgestellt wurde, dann abbrechen, sonst weiter
IF($fehler==TRUE)
   {
   $strAusgabe = $strAusgabe . "<p><p class=\"error_p\"><b><u>Fehler bei der Dateneingabe:</u></b></p></p>" . $zu . $fehlermeldung . $zu;
   $strAusgabe = $strAusgabe . "<br/><input type='button' value='Zurück' onClick='history.back();'><br/>";
   Echo $strAusgabe;
   DIE();
   }

//Hinweis daraus, dass die Anmeldung noch nicht abgeschlossen ist
$strAusgabe = $strAusgabe . "<b style='font-weight: bold; color: rgb(163,38,56)'>Die Anmeldung ist noch nicht abgeschlossen. Bitte überprüfe die untenstehenden Angaben und klicke unten auf 'Kostenpflichtig anmelden'</b><br><br>" . $zu;
                                          

//Tabelle einfügen und die eingegeben Daten wiederholen
If ($FZ_GA<>"1")
   {
   If ($Res_Zugangscode<>"")
      {
      $strAusgabe = $strAusgabe . ("<u><b>Folgende Angaben des Teilnehmers der Gruppe &#34" . h($GL_Res_Titel) . "&#34<br>werden übermittelt:</b></u><br><br>") . $zu;
      }
      ELSE
      {
      $strAusgabe = $strAusgabe . "<u><b>Folgende Angaben werden übermittelt:</b></u><br><br>" . $zu;   
      }   
   }
   ELSE
   {
   $strAusgabe = $strAusgabe . "<u><b>Folgende Angaben zum Gruppenleiter werden übermittelt:</b></u><br><br>" . $zu;
   }


//Zusatztext einfügen, falls vorhanden
If ($FZ_online_Zusatztext_5<>""){$strAusgabe = $strAusgabe . (h($FZ_online_Zusatztext_5) . "<br><br>") . $zu;}


//Freizeitdaten
$strAusgabe = $strAusgabe . "<table width=500px border=0 cellspacing=3>" . $zu;
$strAusgabe = $strAusgabe . "<td width='200px'></td><td width='300px'></td>" . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Freizeit Nr.:</td><td>" . h($FZ_ID) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Freizeit / Event:</td><td>" . h($FZ_Titel) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Ort der Freizeit:</td><td>" . h($FZ_Ort) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Beginn:</td><td>" . h($FZ_Beginn) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Ende:</td><td>" . h($FZ_Ende) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Mindestalter:</td><td>" . h($FZ_Alter_min) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Höchstalter:</td><td>" . h($FZ_Alter_max) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . "<tr><td> </td><td> </td></tr>" . $zu;
$strAusgabe = $strAusgabe . "<tr><td> </td><td> </td></tr>" . $zu;


//Teilnehmerdaten
$strAusgabe = $strAusgabe . ("<tr><td>Angemeldet als:</td><td>" . h($FZ_online_Status_Person) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Nachname:</td><td>" . h($nachname) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Vorname:</td><td>" . h($vorname) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Geburtsdatum:</td><td>" . h($geburtstag) . "." . h($geburtsmonat) . "." . h($geburtsjahr) . "</td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td>Geschlecht:</td><td>" . h($geschlecht) . "</td></tr>") . $zu;

//Variable Teilnehmerdaten
IF ($religion<>"")        {$strAusgabe = $strAusgabe . ("<tr><td>Religion:</td><td>" . h($religion) . "</td></tr>") . $zu;}
If ($strasse<>"")         {$strAusgabe = $strAusgabe . ("<tr><td>Straße, Hausnummer:</td><td>" . h($strasse) . "  " . h($hausnummer) . " " . h($buchstabe) . "</td></tr>") . $zu;}
If ($zusatz<>"")          {$strAusgabe = $strAusgabe . ("<tr><td>Adresszusatz:</td><td>" . h($zusatz) . "</td></tr>") . $zu;}
If ($ort<>"")             {$strAusgabe = $strAusgabe . ("<tr><td>PLZ, Ort:</td><td>" . h($plz) . " " . h($ort) . "</td></tr>") . $zu;}
If ($email<>"")           {$strAusgabe = $strAusgabe . ("<tr><td>Emailadresse:</td><td>" . h($email) . "</td></tr>") . $zu;}
IF ($rufnummer<>"")       {$strAusgabe = $strAusgabe . ("<tr><td>Telefon:</td><td>" . h($landesvorwahl) . " (" . h($vorwahl) . ") " . h($rufnummer) . "</td></tr>") . $zu;}
IF ($handy_rufnummer<>"") {$strAusgabe = $strAusgabe . ("<tr><td>Handy:</td><td>" . h($handy_landesvorwahl) . " (" . h($handy_vorwahl) . ") " . h($handy_rufnummer) . "</td></tr>") . $zu;}
IF ($fax_rufnummer<>"")   {$strAusgabe = $strAusgabe . ("<tr><td>Fax:</td><td>" . h($fax_landesvorwahl) . " (" . h($fax_vorwahl) . ") " . h($fax_rufnummer) . "</td></tr>") . $zu;}
IF ($hinweis<>"")         {$strAusgabe = $strAusgabe . ("<tr><td>Hinweis:</td><td>" . h($hinweis) . "</td></tr>") . $zu;}
IF ($aufmerksam<>"")      {$strAusgabe = $strAusgabe . ("<tr><td>Aufmerksam geworden durch:</td><td>" . h(Funktion_Kat_Klartext(null, 44, $aufmerksam)) . "</td></tr>") . $zu;}
   
IF ($GL_Res_Titel<>"")
   {
   If ($FZ_GA<>"1")
      {
      $strAusgabe = $strAusgabe . ("<tr><td>Anmeldung mit Gruppe:</td><td>" . h($GL_Res_Titel) . "</td></tr>") . $zu;
      }
      ELSE
      {
      $strAusgabe = $strAusgabe . ("<tr><td>Gruppenleiter der Gruppe:</td><td>" . h($GL_Res_Titel) . "</td></tr>") . $zu;
      }
   }


//Die Freitextoptionsfelder einfügen
IF ($FZ_online_Optionsfeld_1_aktiv==-1)
  {
  $strAusgabe = $strAusgabe . ("<tr><td>" . h($FZ_online_Optionsfeld_1_Beschr) . ":</td><td>" . h($FZ_online_Optionsfeld_1) . "</td></tr>") . $zu;
  }
  
IF ($FZ_online_Optionsfeld_2_aktiv==-1)
  {
  $strAusgabe = $strAusgabe . ("<tr><td>" . h($FZ_online_Optionsfeld_2_Beschr) . ":</td><td>" . h($FZ_online_Optionsfeld_2) . "</td></tr>") . $zu;
  }



//Bei der Auswahl von Zusatzoptionen, diese hier einfügen
If ($FZO_Anzahl > 0)
   {
   
   //Leerzeile in die Tabelle einfügen
   $strAusgabe = $strAusgabe . "<tr><td> </td><td> </td></tr>" . $zu;
   $strAusgabe = $strAusgabe . "<tr><td> </td><td> </td></tr>" . $zu;
   
   //Jetzt alle Zusatzoptionen einfügen   
   FOR($i = 1; $i < $FZO_Anzahl + 1; $i++)
      {
      
         // Falls Zusatzkosten oder geringere Kosten anfallen, sollen diese mit angezeigt werden
         IF ($Res_Auswahl_Kosten[$i] == 0)
            {
            $Kostenzusatz="";
            }
            ELSE
            {
            $Preisberechnung = $Preisberechnung + $Res_Auswahl_Kosten[$i];
            $Preisänderung = 1;
            
            IF ($Res_Auswahl_Kosten[$i] > 0)
               {
               $Kostenzusatz=" (+" . $Res_Auswahl_Kosten[$i] . " Euro)";
               }
               ELSE
               {
               $Kostenzusatz=" (" . $Res_Auswahl_Kosten[$i] . " Euro)";
               }                

            }

      
      $strAusgabe = $strAusgabe . ("<tr><td>" . h($i) . ". " . h($FZO_Titel[$i]) . ":</td><td>" . h($Res_Auswahl[$i])) . h($Kostenzusatz) . "</td></tr>" . $zu;
      }
    
    $strAusgabe = $strAusgabe . "<br>" . $zu;  
    }

//Das dritte Optionsfeld bezieht sich auf die Zusatzoptionen
IF ($FZ_online_Optionsfeld_3_aktiv==-1 AND $FZ_online_Optionsfeld_3<>"")
  {
  $strAusgabe = $strAusgabe . ("<tr><td>" . h($FZ_online_Optionsfeld_3_Beschr) . ":</td><td>" . h($FZ_online_Optionsfeld_3) . "</td></tr>") . $zu;
  }

//Leerzeile einfügen
$strAusgabe = $strAusgabe . "<tr><td> </td><td> </td></tr>" . $zu;
$strAusgabe = $strAusgabe . "<tr><td> </td><td> </td></tr>" . $zu;



// *** Hier kommt die Berechnung des Endpreises ***

// Mitarbeiterpreis
If ($FZ_online_Status_Person == "Mitarbeiter" AND $FZ_Mitarbeiterpreis > 0)
   {
   $strAusgabe = $strAusgabe . "<tr><td>Mitarbeiterpreis:</td><td>" . number_format($FZ_Mitarbeiterpreis, 2, ",", ".") . " Euro</td></tr>" . $zu;
   $strAusgabe = $strAusgabe . "<tr><td>Berechneter Endpreis:</td><td>" . number_format($Preisberechnung, 2, ",", ".") . " Euro</td></tr>" . $zu;
   $strAusgabe = $strAusgabe . "</table><br><br>" . $zu;
   }


// Teilnehmerpreis
If ($FZ_online_Status_Person <> "Mitarbeiter")
   {
   
   //Die Angaben zum Grundpreis eintragen
   IF ($Preisänderung == 1)
      {
      $strAusgabe = $strAusgabe . $Basispreis . $zu;
      } 

   
   IF ($FZ_online_Geschwisterrabatt_aktiv==-1)
      {
      IF ($FZ_online_Geschwisterrabatt==-1)
         {
         $strAusgabe = $strAusgabe . "<tr><td>Geschwisterrabatt: *)</td><td>beantragt</td></tr>" . $zu;
         $Geschwisterrabatt_Hinweis = "<p align='left' class='text'>*) Der Geschwisterrabatt wird erst nach Prüfung auf der Anmeldebestätigung berücksichtigt.</p>" . $zu;    
         }
      }
   
   $strAusgabe = $strAusgabe . "<tr><td>Berechneter Endpreis:</td><td>" . number_format($Preisberechnung, 2, ",", ".") . " Euro</td></tr>" . $zu;
   $strAusgabe = $strAusgabe . "</table>" . $zu;
   $strAusgabe = $strAusgabe . $Geschwisterrabatt_Hinweis . "<br><br>";
   }  




//Zusatztext einfügen, falls vorhanden
If ($FZ_online_Zusatztext_6<>""){$strAusgabe = $strAusgabe . (h($FZ_online_Zusatztext_6) . "<br><br>") . $zu;}

//Weitermachen-Button einfügen
$strAusgabe = $strAusgabe . "<form action=datenbankeintrag.php method=post>" . $zu;


//Checkbox für Datenschutzhinweis und Maßnahmenbedingungen - Hinweis Pauschalreisen    
$strAusgabe = $strAusgabe . "<table width=500px border=0 cellspacing=2 style='border:solid'>" . $zu;
$strAusgabe = $strAusgabe . "<tr><td> </td><td> </td></tr>" . $zu;

$strAusgabe = $strAusgabe . "<tr>" . $zu;
$strAusgabe = $strAusgabe . "<td style='vertical-align: top;'><input type='checkbox' name='bedingungen[]' value='bedingungen' style='float: left; margin: 0 10px 0 0;'></td>" . $zu;
$strAusgabe = $strAusgabe . "<td>Die <a href='" . h($VER_Reisebedingungen) . "' target='_blank' rel='noopener'>Maßnahmebedingungen,</a>" . $zu;
$strAusgabe = $strAusgabe . (" <a href='" . h($VER_Datenschutzerklaerung) . "' target='_blank'>Datenschutzerklärung</a>") . $zu;
$strAusgabe = $strAusgabe . " und <a href='" . h($VER_Reisebedingungen) . "' target='_blank' rel='noopener'>die Belehrung zum Infektionsschutzgesetz</a> habe ich gelesen und erkenne sie hiermit an.<br><br></td>" . $zu;
$strAusgabe = $strAusgabe . "</tr>" . $zu;

$strAusgabe = $strAusgabe . "<tr><td> </td>" . $zu;
$strAusgabe = $strAusgabe . "<td>Während der Veranstaltung werden Fotos und Videos gemacht auf denen Teilnehmer zu sehen sind. Ich bin damit einverstanden, dass das Bildmaterial für Zwecke von " . h($VER_kurz) . " verwendet wird (z.B. Flyer, Jahresprogramm, Anzeigen, Internet, soziale Medien (Instagram, Facebook, Twitter, Youtube))." . $zu; 
$strAusgabe = $strAusgabe . " Eine Kombination von Bild und Namen findet nicht ohne Rückfrage statt. Die Bilder werden sorgfältig ausgewählt. Einer Veröffentlichung kann jederzeit widersprochen werden.<br><br></td>" . $zu;
$strAusgabe = $strAusgabe . "</tr>" . $zu;

if ($VER_Pauschalreise_Veranstalter !== "") {
$strAusgabe = $strAusgabe . "<tr><td> </td>" . $zu;
$strAusgabe = $strAusgabe . "<td>Bei der Ihnen angebotenen Kombination von Reiseleistungen handelt es sich um eine Pauschalreise im Sinne der Richtlinie (EU) 2015/2302. " . $zu;
$strAusgabe = $strAusgabe . "Daher können Sie alle EU-Rechte in Anspruch nehmen, die für Pauschalreisen gelten. " . h($VER_Pauschalreise_Veranstalter) . " trägt die volle Verantwortung für die ordnungsgemäße Durchführung der gesamten Pauschalreise. " . $zu;
$strAusgabe = $strAusgabe . "Zudem verfügt " . h($VER_Pauschalreise_Absicherung) . " über die gesetzlich vorgeschriebene Absicherung für die Rückzahlung Ihrer Zahlungen und, falls der Transport in der Pauschalreise inbegriffen ist, zur Sicherstellung Ihrer Rückbeförderung im Fall seiner Insolvenz. " . $zu;
$strAusgabe = $strAusgabe . "<a href='" . h($VER_Reisebedingungen) . "' target='_blank' rel='noopener'>Weiterführende Informationen,</a> zu Ihren wichtigsten Rechten nach der Richtlinie (EU) 2015/2302.<br><br></td>" . $zu;
$strAusgabe = $strAusgabe . "</tr>" . $zu;
}

$strAusgabe = $strAusgabe . "<tr><td> </td><td> </td></tr>" . $zu;
$strAusgabe = $strAusgabe . "</table><br>" . $zu;

$strAusgabe = $strAusgabe . "<table width=500px border=0 cellspacing=2>" . $zu;

//Zurück-Button einfügen
$strAusgabe = $strAusgabe . "<tr><td><input type='button' value='Eingabe ändern' onClick='history.back();'></td>" . $zu;

//*** Verbindlich-Anmelden ***
$strAusgabe = $strAusgabe . "<td>" . $zu;


//Zufallscode für den Datenbankeintrag erzeugen
$Anmeldung_Zufallscode = Funktion_Zufallscode(16);

//Seitenvariable versteckt übergeben
$strAusgabe = $strAusgabe . "<input type='Hidden' name='Webseite' value='datenueberpruefung.php'>" . $zu;

//Freizeitvariablen versteckt übergeben  
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='freizeit' value=" . h($FZ_ID) . ">") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Art' value='" . h($FZ_Art) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Ort' value='" . h($FZ_Ort) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Land' value='" . h($FZ_Land) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Alter_min' value='" . h($FZ_Alter_min) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Alter_max' value='" . h($FZ_Alter_max) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Beginn' value='" . h($FZ_Beginn) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Ende' value='" . h($FZ_Ende) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Datumstext' value='" . h($Datumstext) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Preis' value='" . h($FZ_Preis) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Anzahlung' value='" . h($FZ_Anzahlung) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_TN_max' value='" . h($FZ_TN_max) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_TN_min' value='" . h($FZ_TN_min) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Titel' value='" . h($FZ_Titel) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Titel_Geschlecht' value='" . h($FZ_Titel_Geschlecht) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Geschlecht' value='" . h($FZ_Geschlecht) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZO_Anzahl' value='" . h($FZO_Anzahl) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Mail_VER' value='" . h($FZ_online_Mail_VER) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Mail_TN' value='" . h($FZ_online_Mail_TN) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Einzelanmeldung' value='" . h($FZ_online_Einzelanmeldung) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Res_Titelnanmeldung' value='" . h($Res_Titelnanmeldung) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_GA' value='" . h($FZ_GA) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Anmeldung_Quellinfo' value='" . h($Anmeldung_Quellinfo) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Fahrgemeinschaften' value='" . h($FZ_online_Fahrgemeinschaften) . "'>") . $zu;


//Bei der Auswahl von Zusatzoptionen, diese versteckt übergeben
If ($FZO_Anzahl > 0)
   {
   FOR($i = 1; $i < $FZO_Anzahl + 1; $i++)
      {
      $strAusgabe = $strAusgabe . ("<input type='Hidden' name='" . h($FZO_ID[$i]) . "' value='" . h($Res_ID[$i] ?? "") . "'>") . $zu;
      }
    }

//Variablen der Gruppenanmeldung versteckt übergeben
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Res_Zugangscode' value='" . h($Res_Zugangscode) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='XML_ID' value='" . h($XML_ID) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='GL_Res_ID' value='" . h($GL_Res_ID) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='GL_Res_Titel' value='" . h($GL_Res_Titel) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Res_ID_intern' value='" . h($Res_ID_intern) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Pers_ID' value='" . h($Pers_ID) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='GL_Email' value='" . h($GL_Email) . "'>") . $zu;


//Benutzervariablen versteckt übergeben
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Anmeldung_Zufallscode' value='" . h($Anmeldung_Zufallscode) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Status_Person' value='" . h($FZ_online_Status_Person) . "'>") . $zu;
If ($ma_code <> "") {$strAusgabe = $strAusgabe . ("<input type='Hidden' name='ma_code' value='" . h($ma_code) . "'>") . $zu;}
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='nachname' value='" . h($nachname) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='vorname' value='" . h($vorname) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='geburtsdatum' value='" . h($geburtsjahr) . "-" . h($geburtsmonat) . "-" . h($geburtstag) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='geschlecht' value='" . h($geschlecht) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='religion' value='" . h($religion) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='strasse' value='" . h($strasse) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='hausnummer' value='" . h($hausnummer) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='bis' value='" . h($bis) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='buchstabe' value='" . h($buchstabe) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='zusatz' value='" . h($zusatz) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='plz' value='" . h($plz) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='ort' value='" . h($ort) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='email' value='" . h($email) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='landesvorwahl' value='" . h($landesvorwahl) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='vorwahl' value='" . h($vorwahl) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='rufnummer' value='" . h($rufnummer) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='handy_landesvorwahl' value='" . h($handy_landesvorwahl) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='handy_vorwahl' value='" . h($handy_vorwahl) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='handy_rufnummer' value='" . h($handy_rufnummer) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='fax_landesvorwahl' value='" . h($fax_landesvorwahl) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='fax_vorwahl' value='" . h($fax_vorwahl) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='fax_rufnummer' value='" . h($fax_rufnummer) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='hinweis' value='" . h($hinweis) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='aufmerksam' value='" . h($aufmerksam) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Geschwisterrabatt' value='" . h($FZ_online_Geschwisterrabatt) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Geschwisterrabatt_aktiv' value='" . h($FZ_online_Geschwisterrabatt_aktiv) . "'>") . $zu;

$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_1' value='" . h($FZ_online_Optionsfeld_1) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_1_aktiv' value='" . h($FZ_online_Optionsfeld_1_aktiv) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_1_Beschr' value='" . h($FZ_online_Optionsfeld_1_Beschr) . "'>") . $zu;

$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_2' value='" . h($FZ_online_Optionsfeld_2) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_2_aktiv' value='" . h($FZ_online_Optionsfeld_2_aktiv) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_2_Beschr' value='" . h($FZ_online_Optionsfeld_2_Beschr) . "'>") . $zu;

$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_3' value='" . h($FZ_online_Optionsfeld_3) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_3_aktiv' value='" . h($FZ_online_Optionsfeld_3_aktiv) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_3_Beschr' value='" . h($FZ_online_Optionsfeld_3_Beschr) . "'>") . $zu;

//Hashwerte übergeben
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Alle_Variablen_Hash' value='" . h($Alle_Variablen_Hash) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Zus_Variablen_Hash' value='" . h($Zus_Variablen_Hash) . "'>") . $zu;
                                                          


If ($FZ_online_Status_Person=="Mitarbeiter") 
   {$strAusgabe = $strAusgabe . "<input type=Submit name=submit value='Als Mitarbeiter anmelden'>" . $zu;}
   ELSE
   {$strAusgabe = $strAusgabe . "<input type=Submit name=submit value='kostenpflichtig anmelden'>" . $zu;}


$strAusgabe = $strAusgabe . "</td></tr></table>" . $zu;
$strAusgabe = $strAusgabe . "</FORM>" . $zu;


//Testbetrieb für Entwicklung - Ausgabe der Grundlage für den Hashwert
//$strAusgabe = $strAusgabe . "<br><br>$Alle_Variablen" . $zu;

$strAusgabe = $strAusgabe . "<script src='script.js'></script>" . $zu;
//Fußzeile der HTML-Datei ausgeben
$strAusgabe = $strAusgabe . "</BODY>" . $zu;
$strAusgabe = $strAusgabe . "</HTML>" . $zu;

//Jetzt die Ausgabe starten
Echo $strAusgabe;

   
?>
<?PHP 

header('Content-Type: text/html; charset=UTF-8');


require_once __DIR__ . "/init.inc.php";


//Ausgabevariable definieren / leeren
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
$Anmeldung_Quellinfo = $_POST['Anmeldung_Quellinfo'] ?? "";
$FZ_online_Fahrgemeinschaften = $_POST['FZ_online_Fahrgemeinschaften'] ?? "";
$FZ_online_Zusatztext_3 = $_POST['FZ_online_Zusatztext_3'] ?? "";
$FZ_online_Zusatztext_4 = $_POST['FZ_online_Zusatztext_4'] ?? "";
$FZ_online_Zusatztext_5 = $_POST['FZ_online_Zusatztext_5'] ?? "";
$FZ_online_Zusatztext_6 = $_POST['FZ_online_Zusatztext_6'] ?? "";


//Variablen der Gruppenanmeldung übernehmen 
$FZ_GA = $_POST['FZ_GA'] ?? "";
$GL_Res_ID = $_POST['GL_Res_ID'] ?? "";
$Res_ID_intern = $_POST['Res_ID_intern'] ?? "";
$Pers_ID = $_POST['Pers_ID'] ?? "";
$XML_ID = $_POST['XML_ID'] ?? "";
$GL_Res_Titel = $_POST['GL_Res_Titel'] ?? "";
$Res_Zugangscode = $_POST['Res_Zugangscode'] ?? "";
$GL_Email = $_POST['GL_Email'] ?? "";



//Benutzereingaben übernehmen
$FZ_online_Status_Person = $_POST['status'] ?? "";
//Code der Mitarbeiteranmeldung (nur bei Mitarbeitern, siehe formular.php)
$ma_code = Mitarbeitercode_normalisieren($_POST['ma_code'] ?? "");
$nachname = $_POST['nachname'] ?? "";
$vorname = $_POST['vorname'] ?? "";
$geburtstag = $_POST['geburtstag'] ?? "";
$geburtsmonat = $_POST['geburtsmonat'] ?? "";
$geburtsjahr = $_POST['geburtsjahr'] ?? "";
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
$FZ_online_Geschwisterrabatt_aktiv = $_POST['FZ_online_Geschwisterrabatt_aktiv'] ?? "";

$FZ_online_Optionsfeld_1 = $_POST['FZ_online_Optionsfeld_1'] ?? "";
$FZ_online_Optionsfeld_1_aktiv = $_POST['FZ_online_Optionsfeld_1_aktiv'] ?? "";
$FZ_online_Optionsfeld_1_Beschr = $_POST['FZ_online_Optionsfeld_1_Beschr'] ?? "";

$FZ_online_Optionsfeld_2 = $_POST['FZ_online_Optionsfeld_2'] ?? "";
$FZ_online_Optionsfeld_2_aktiv = $_POST['FZ_online_Optionsfeld_2_aktiv'] ?? "";
$FZ_online_Optionsfeld_2_Beschr = $_POST['FZ_online_Optionsfeld_2_Beschr'] ?? "";

$FZ_online_Optionsfeld_3 = $_POST['FZ_online_Optionsfeld_3'] ?? "";
$FZ_online_Optionsfeld_3_aktiv = $_POST['FZ_online_Optionsfeld_3_aktiv'] ?? "";
$FZ_online_Optionsfeld_3_Beschr = $_POST['FZ_online_Optionsfeld_3_Beschr'] ?? "";




//Bestimmen der richtigen Anrede der Freizeit
If ($FZ_Titel_Geschlecht == "die")
   {
   $FZ_Geschlecht = "der";
   }
   else
   {
   $FZ_Geschlecht = "des";
   } 



$FZ_online_Geschwisterrabatt = 0;
IF (isset ($_POST['FZ_online_Geschwisterrabatt'])) 
    {
    If ($_POST['FZ_online_Geschwisterrabatt'] == -1)
       {
       $FZ_online_Geschwisterrabatt=-1;   
       } 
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


$Alle_Variablen_Hash = Funktion_SHA($Alle_Variablen, $VER_SHA_Salt);


//Hashwert der Anzahl der Freizeitoptionen auf Manipulationen prüfen
$FZO_Anzahl_Hash_Überprüfung = Funktion_SHA($FZO_Anzahl, $VER_SHA_Salt);

//Hashprüfung durchführen
If (!hash_equals($FZO_Anzahl_Hash_Überprüfung, (string)$FZO_Anzahl_Hash))
   {
   ECHO "Bei der Übergabe der Daten hat es ein Problem gegeben. Bitte nutzen Sie die 'Zurück'-Funktion des Browsers und füllen Sie das Formular erneut aus!";   
   
   DIE();
   }

   

//Titelzeile für den Header zusammenstellen
//Die Variable für eine neue Gruppenanmeldung ist leer
//Seitentitel je nach Art der Anmeldung
if ($FZ_GA == "1") {
    //Komplett neue Gruppenanmeldung
    $strTitel = "Gruppenanmeldung zu einer Freizeit - " . $VER_mittel;
} elseif ($Res_Zugangscode <> "") {
    //Anmeldung zu einer bestehenden Gruppe
    if ($FZ_online_Status_Person == "Begleitperson") {
        $strTitel = "Anmeldung einer neuen Begleitperson - Gruppe: " . $GL_Res_Titel;
    } else {
        $strTitel = "Anmeldung eines neuen " . $FZ_online_Status_Person . "s - Gruppe: " . $GL_Res_Titel;
    }
} else {
    //Normale Anmeldung
    $strTitel = "Anmeldung zu einer Freizeit - " . $VER_mittel;
}


//Jetzt den Header zusammenstellen
$strAusgabe = $strAusgabe . Funktion_Header($strTitel);

//*** Jetzt die einzelnen Variablen prüfen ***
$fehler=FALSE;
$fehlermeldung="";



// Pflichtfelder prüfen, ob etwas eingetragen wurde
Funktion_Nachname_prüfen($nachname);
Funktion_Vorname_prüfen($vorname);
Funktion_Geburtsjahr_prüfen($geburtsjahr);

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



//Falls ein Fehler festgestellt wurde, dann abbrechen, sonst weiter
IF($fehler==TRUE)
   {
   $strAusgabe= $strAusgabe . "<p><p class=\"error_p\"><b><u>Fehler bei der Dateneingabe:</u></b></p></p>" . $fehlermeldung . $zu;
   $strAusgabe= $strAusgabe . "<br/><input type='button' value='Zurück' onClick='history.back();'><br/>" . $zu;
   $strAusgabe= $strAusgabe . "</BODY></HTML>" . $zu;
   ECHO $strAusgabe;
   DIE();
   }




//*** Die Datenprüfung war erfolgreich - jetzt die Zusatzoptionen holen
Conn();

// Die große Schleife für die Optionen öffnen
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
   $strAusgabe = $strAusgabe . "<p class=\"error_p\">Fehler! Unter der angegebenen ID wurde keine Zusatzoptionen gefunden!</p><br>";
   $strAusgabe= $strAusgabe . "</BODY></HTML>";
   ECHO $strAusgabe;
   die();
   }

//Ein leeres Array für die Freizeitoptionen erstellen
$FZO_ID_online = array();
$FZO_ID = array();
$FZO_Titel = array();
$FZO_oberste_Auswahl_als_Standard = array();
$Optionszaehler = 1;


//Jetzt alle Freizeitoptionen auslesen
WHILE($Zeile=$stmt->fetch(PDO::FETCH_ASSOC))
      {
      $FZO_ID_online[$Optionszaehler] = $Zeile['FZO_ID_online'];
      $FZO_ID[$Optionszaehler] = $Zeile['FZO_ID'];
      $FZO_Titel[$Optionszaehler] = $Zeile['FZO_Titel']; 
      $FZO_oberste_Auswahl_als_Standard[$Optionszaehler] = $Zeile['FZO_oberste_Auswahl_als_Standard'];
      $Optionszaehler = $Optionszaehler + 1;
      }


//*** Ziel der Seite
$strAusgabe = $strAusgabe . "<form action='datenueberpruefung.php' method='post'>" . $zu;

//Seitenvariable versteckt übergeben
$strAusgabe = $strAusgabe . "<input type='Hidden' name='Webseite' value='zusatzoption.php'>" . $zu;
  
  
//Freizeitvariablen versteckt übergeben  
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_ID' value='" . h($FZ_ID) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Art' value='" . h($FZ_Art) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Ort' value='" . h($FZ_Ort) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Land' value='" . h($FZ_Land) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Alter_min' value='" . h($FZ_Alter_min) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Alter_max' value='" . h($FZ_Alter_max) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Beginn' value='" . h($FZ_Beginn) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Ende' value='" . h($FZ_Ende) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Datumstext' value='" . h($Datumstext) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Preis' value='" . h($FZ_Preis) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Frühbucherrabatt' value='" . h($FZ_Frühbucherrabatt) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Frühbucherrabatt_Datum' value='" . h($FZ_Frühbucherrabatt_Datum) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Frühbucherrabatt_Preis' value='" . h($FZ_Frühbucherrabatt_Preis) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Anzahlung' value='" . h($FZ_Anzahlung) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Mitarbeiterpreis' value='" . h($FZ_Mitarbeiterpreis) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_TN_max' value='" . h($FZ_TN_max) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_TN_min' value='" . h($FZ_TN_min) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Titel' value='" . h($FZ_Titel) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Titel_Geschlecht' value='" . h($FZ_Titel_Geschlecht) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Geschlecht' value='" . h($FZ_Geschlecht) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZO_Anzahl' value='" . h($FZO_Anzahl) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Mail_VER' value='" . h($FZ_online_Mail_VER) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Mail_TN' value='" . h($FZ_online_Mail_TN) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Einzelanmeldung' value='" . h($FZ_online_Einzelanmeldung) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Gruppenanmeldung' value='" . h($FZ_online_Gruppenanmeldung) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_GA' value='" . h($FZ_GA) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Anmeldung_Quellinfo' value='" . h($Anmeldung_Quellinfo) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Fahrgemeinschaften' value='" . h($FZ_online_Fahrgemeinschaften) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Zusatztext_5' value='" . h($FZ_online_Zusatztext_5) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Zusatztext_6' value='" . h($FZ_online_Zusatztext_6) . "'>"). $zu;


//Variablen der Gruppenanmeldung versteckt übergeben
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Res_Zugangscode' value='" . h($Res_Zugangscode) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='XML_ID' value='" . h($XML_ID) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='GL_Res_ID' value='" . h($GL_Res_ID) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='GL_Res_Titel' value='" . h($GL_Res_Titel) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Res_ID_intern' value='" . h($Res_ID_intern) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Pers_ID' value='" . h($Pers_ID) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='GL_Email' value='" . h($GL_Email) . "'>"). $zu;

//Variablen der Landesvorwahl versteckt übergeben


//Benutzervariablen versteckt übergeben
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='status' value='" . h($FZ_online_Status_Person) . "'>"). $zu;
If ($ma_code <> "") {$strAusgabe = $strAusgabe . ("<input type='Hidden' name='ma_code' value='" . h($ma_code) . "'>"). $zu;}
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='nachname' value='" . h($nachname) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='vorname' value='" . h($vorname) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='geburtsjahr' value='" . h($geburtsjahr) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='geburtsmonat' value='" . h($geburtsmonat) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='geburtstag' value='" . h($geburtstag) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='geschlecht' value='" . h($geschlecht) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='religion' value='" . h($religion) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='strasse' value='" . h($strasse) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='hausnummer' value='" . h($hausnummer) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='bis' value='" . h($bis) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='buchstabe' value='" . h($buchstabe) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='zusatz' value='" . h($zusatz) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='plz' value='" . h($plz) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='ort' value='" . h($ort) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='email' value='" . h($email) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='landesvorwahl' value='" . h($landesvorwahl) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='vorwahl' value='" . h($vorwahl) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='rufnummer' value='" . h($rufnummer) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='handy_landesvorwahl' value='" . h($handy_landesvorwahl) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='handy_vorwahl' value='" . h($handy_vorwahl) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='handy_rufnummer' value='" . h($handy_rufnummer) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='fax_landesvorwahl' value='" . h($fax_landesvorwahl) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='fax_vorwahl' value='" . h($fax_vorwahl) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='fax_rufnummer' value='" . h($fax_rufnummer) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='hinweis' value='" . h($hinweis) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='aufmerksam' value='" . h($aufmerksam) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Geschwisterrabatt_aktiv' value=" . h($FZ_online_Geschwisterrabatt_aktiv) . ">") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Geschwisterrabatt' value='" . h($FZ_online_Geschwisterrabatt) . "'>"). $zu;

$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_1' value='" . h($FZ_online_Optionsfeld_1) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_1_aktiv' value='" . h($FZ_online_Optionsfeld_1_aktiv) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_1_Beschr' value='" . h($FZ_online_Optionsfeld_1_Beschr) . "'>"). $zu;

$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_2' value='" . h($FZ_online_Optionsfeld_2) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_2_aktiv' value='" . h($FZ_online_Optionsfeld_2_aktiv) . "'>"). $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_2_Beschr' value='" . h($FZ_online_Optionsfeld_2_Beschr) . "'>"). $zu;

//Hashwerte übergeben
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Alle_Variablen_Hash' value='" . h($Alle_Variablen_Hash) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZO_Anzahl_Hash' value='" . h($FZO_Anzahl_Hash) . "'>") . $zu;


//Überschrift zur Seite - je nach Anzahl der Zusatzoptionen 
If($FZO_Anzahl=='1') 
   {
   $strAusgabe = $strAusgabe . ("<p align='left' class='text'>Für " . h($FZ_Titel_Geschlecht) . " " . h($FZ_Titel) . " steht noch eine Zusatzoption zur Verfügung. Bitte entscheide Dich für eine der folgenden Auswahlmöglichkeiten.<br><br>"). $zu;    
   }
   ELSE
   {
   $strAusgabe = $strAusgabe . ("<p align='left' class='text'>Für " . h($FZ_Titel_Geschlecht) . " " . h($FZ_Titel) . " stehen noch mehrere Zusatzoptionen zur Verfügung. Bitte entscheide Dich für die jeweiligen Auswahlmöglichkeiten.<br><br>"). $zu; 
   }

//Zusatztext einfügen, falls vorhanden
If ($FZ_online_Zusatztext_3<>"")
   {
   $strAusgabe = $strAusgabe . (h($FZ_online_Zusatztext_3) . "<br><br>"). $zu;
   }

 
$strAusgabe = $strAusgabe . "<!-- Tabelle einfügen --> ". $zu;
$strAusgabe = $strAusgabe . "<table width='500px' border='0' cellspacing='0'>". $zu;
$strAusgabe = $strAusgabe . "<td width='10px'></td><td width='190px'></td><td width='300'></td>". $zu;

if ($geschlecht=="männlich")
{
   $geschlechtsselektor = 'Res_nur_weiblich';
} else if ($geschlecht=="weiblich") {
   $geschlechtsselektor = 'Res_nur_maennlich';
}

if ($FZ_online_Status_Person == "Teilnehmer") {
   $stmt = $Conn->prepare("SELECT * FROM Ressourcen WHERE $geschlechtsselektor<>-1 AND FZO_ID=:FZO_ID AND Res_Zielgruppe IN (1, 3, 5, 7) ORDER BY Res_Sortierung, Res_ID");
} else if ($FZ_online_Status_Person == "Begleitperson") {
   $stmt = $Conn->prepare("SELECT * FROM Ressourcen WHERE $geschlechtsselektor<>-1 AND FZO_ID=:FZO_ID AND Res_Zielgruppe IN (2, 3, 6, 7) ORDER BY Res_Sortierung, Res_ID");
} else if ($FZ_online_Status_Person == "Mitarbeiter") {
   $stmt = $Conn->prepare("SELECT * FROM Ressourcen WHERE $geschlechtsselektor<>-1 AND FZO_ID=:FZO_ID AND Res_Zielgruppe IN (4, 5, 6, 7) ORDER BY Res_Sortierung, Res_ID");
}

//Große Schleife - pro Auswahlmöglichkeit der Freizeitoption eine Zeile einfügen
for($i = 1; $i < $FZO_Anzahl + 1; $i++)
   {
   $strAusgabe = $strAusgabe . ("<tr><td></td><td>" . h($i) . ". " . h($FZO_Titel[$i]) . ":</td><td>"). $zu;
   
   $strAusgabe = $strAusgabe . ("        <select name='" . h($FZO_ID[$i]) . "' size='1'>"). $zu;

   $strAusgabe = $strAusgabe . '<option value="-1"></option>'. $zu;
 
  
   //Kleine Schleife - jetzt die Auswahlmöglichkeiten der Zusatzoptionen einfügen
   $stmt->execute(array(':FZO_ID' => $FZO_ID[$i]));


   $Datensätze = $stmt->rowCount();

   //Falls keine Auswahlmöglichkeiten gefunden wurde, dann abbrechen
   If ($Datensätze==0)
      {
      $strAusgabe = $strAusgabe . ("<p class=\"error_p\">Fehler! Unter der angegebenen ID wurde Auswahlmöglichkeiten für die Zusatzoption $FZO_Titel[$i] gefunden!</p><br>"). $zu;
      $strAusgabe = $strAusgabe . "</BODY></HTML>". $zu;
      ECHO $strAusgabe;
      die();
      }

   //Variable für die ausgewählte Option zurücksetzen
   $intZeile = 1;


   //Jetzt alle Daten der Auswahlmöglichkeiten auslesen
   WHILE($Zeile=$stmt->fetch(PDO::FETCH_ASSOC))
         {
         
         // Falls Zusatzkosten oder geringere Kosten anfallen, sollen diese mit angezeigt werden
         IF ($Zeile['Res_Buchung_Betrag'] == 0)
            {
            $Kostenzusatz="";
            }
            ELSE
            {
            IF ($Zeile['Res_Buchung_Betrag'] > 0)
               {
               $Kostenzusatz=" (+" . $Zeile['Res_Buchung_Betrag'] . " Euro)";
               }
               ELSE
               {
               $Kostenzusatz=" (" . $Zeile['Res_Buchung_Betrag'] . " Euro)";
               }                

            }
         
         
         //Einfügen der Auswahlmöglichkeiten. Soweit es sich um die oberste handelt, ggf. gleich selektieren
         IF ($FZO_oberste_Auswahl_als_Standard[$i] ==-1 AND $intZeile==1)
            {
            $strAusgabe = $strAusgabe . "<option selected='selected' value='" . h($Zeile['Res_ID']) . "'>" . h($Zeile['Res_Titel']) . h($Kostenzusatz) . "</option>". $zu;
            }
            ELSE
            {
            $strAusgabe = $strAusgabe . "<option value='" . h($Zeile['Res_ID']) . "'>" . h($Zeile['Res_Titel']) . h($Kostenzusatz) . "</option>". $zu;
            }         
         
         
         $intZeile = $intZeile + 1;
         
         }



   $strAusgabe = $strAusgabe . "</select><br></td></tr>". $zu;
   }




// Leerzeile einfügen
$strAusgabe = $strAusgabe . "<tr><td> </td> <td></td> <td><br></td> </tr>". $zu;


// Wenn die dritte Auswahloption aktiviert wurde, dann jetzt anzeigen
If ($FZ_online_Optionsfeld_3_aktiv == -1)
   {
   $strAusgabe = $strAusgabe . ("<tr><td></td><td>" . h($FZ_online_Optionsfeld_3_Beschr) . "</td><td><input type='Text' name='FZ_online_Optionsfeld_3' MAXLENGTH=100 size=38> <br></td></tr>"). $zu;
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_3_Beschr' value='" . h($FZ_online_Optionsfeld_3_Beschr) . "'>"). $zu;
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_3_aktiv' value='" . h($FZ_online_Optionsfeld_3_aktiv) . "'>"). $zu;
   }
   Else
   {
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Optionsfeld_3' value=''>". $zu;
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Optionsfeld_3_Beschr' value=''>". $zu;
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Optionsfeld_3_aktiv' value=''>". $zu;
   }



//Zurück-Button einfügen
$strAusgabe = $strAusgabe . "<tr><td></td><td><input type='button' value='Eingabe ändern' onClick='history.back();'></td><td><input type='Submit' name='submit' value='Anmeldung fortsetzen'></td></tr></p>". $zu;


$strAusgabe = $strAusgabe . "</TABLE>". $zu;
$strAusgabe = $strAusgabe . "<br>". $zu;
$strAusgabe = $strAusgabe . "<br>". $zu;

//Zusatztext einfügen, falls vorhanden
If ($FZ_online_Zusatztext_4<>"")
   {
   $strAusgabe = $strAusgabe . (h($FZ_online_Zusatztext_4) . "<br><br>"). $zu;
   }


$strAusgabe = $strAusgabe . "</form><br>". $zu;
$strAusgabe = $strAusgabe . ("<p align='left' class='text'>Probleme mit dieser Webseite bitte an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> melden.<br></p>"). $zu;

//Testbetrieb für Entwicklung - Ausgabe der Grundlage für den Hashwert
//$strAusgabe = $strAusgabe . "<br><br>$Alle_Variablen" . $zu;
$strAusgabe = $strAusgabe . "<script src='script.js'></script>" . $zu;
$strAusgabe = $strAusgabe . "</BODY>". $zu;

$strAusgabe = $strAusgabe . "</HTML>". $zu;

//Jetzt das Ergebnis ausgeben
ECHO $strAusgabe;


?>
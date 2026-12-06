<?PHP

header('Content-Type: text/html; charset=UTF-8');


require_once __DIR__ . "/init.inc.php";

//error_reporting(0);


//Ausgabevariable definieren / leeren
$strAusgabe = '';

//Werte, die nur bei Gruppenanmeldungen bzw. im Testmodus gesetzt werden, vorbelegen
$GL_Res_ID = "";
$Res_ID_intern = "";
$Pers_ID = "";
$XML_ID = "";
$GL_Email = "";
$GL_Res_Titel = "";
$Hinweistext = "";
$zu = "\n";


//Erst einmal die ID der übergebenen Freizeit einlesen
$FZ_ID = Aufrufwert("fz");

//Soweit übergeben, die Variable für eine neue Gruppenanmeldung übernehmen
$FZ_GA = Aufrufwert("ga");

//Soweit übergeben, den Zugangscode für die Anmeldung im Rahmen einer bestimmten Gruppenanmeldung übernehmen
$Res_Zugangscode = Aufrufwert("gl");

//Soweit übergeben, die Variable für die Quellinfo übernehmen
$Anmeldung_Quellinfo = Aufrufwert("qi");

//Soweit übergeben, die Variable für Anmeldungen von Freizeitmitarbeitern übernehmen (Status Person = Mitarbeiter)
$Anmeldung_Status_Mitarbeiter = Aufrufwert("sp");

//Soweit übergeben, die Angaben zur Person gleich in die Maske übernehmen
$Pers_Nachname = Aufrufwert("PNN");
$Pers_Vorname = Aufrufwert("PVN");
$Pers_Geburtsdatum = date_parse_from_format("Ymd", Aufrufwert("PGT"));
$Pers_Geschlecht = Aufrufwert("PGS");
$Pers_Religion = Aufrufwert("PRL");
$Adr_Straße = Aufrufwert("AST");
$Adr_Nr_von = Aufrufwert("ANR");
$Adr_Buchstabe = Aufrufwert("ABS");
$Adr_Zusatz = Aufrufwert("AZS");
$Adr_PLZ = Aufrufwert("APL");
$Adr_Ort = Aufrufwert("AOR");
$Email_Adresse = Aufrufwert("EMA");
$Tel_Vorwahl = Aufrufwert("TVW");
$Tel_Rufnummer = Aufrufwert("TRN");
$Handy_Vorwahl = Aufrufwert("HVW");
$Handy_Rufnummer = Aufrufwert("HRN");
//Hinweistext vorbelegen, z.B. Notfallkontakt aus der App (docs/app.md)
$Hinweistext = Aufrufwert("HIN");

//Code der Mitarbeiteranmeldung (nur mit sp=ma; ohne gültigen Code wird er abgefragt)
$Mitarbeitercode = Mitarbeitercode_normalisieren(Aufrufwert("mc"));

if(isset($_GET['debug']))
{
    $Pers_Nachname = "Mustermann";
    $Pers_Vorname = "Max";
    $Pers_Geburtsdatum = date_parse_from_format("Ymd", "19980101");
    $Pers_Geschlecht = "männlich";
    $Adr_Straße = "Musterstraße";
    $Adr_Nr_von = "1";
    $Adr_Buchstabe = "a";
    $Adr_Zusatz = "x" ;
    $Adr_PLZ = "12345";
    $Adr_Ort = "Musterstadt";
    $Email_Adresse = "max.mustermann@example.org";
    $Tel_Vorwahl = "1234";
    $Tel_Rufnummer = "56789";
    $Handy_Vorwahl = "1234";
    $Handy_Rufnummer = "56789";
}

//Testmodus mit Daten von Max Mustermann
IF  ($Pers_Nachname=='Mustermann' AND $Pers_Vorname=='Max')
    {
    $Pers_Geburtsdatum = date_parse_from_format("Ymd", "19980101");
    $Hinweistext ='Testanmeldung - bitte löschen';
    }



// Prüfen, ob eine ID übergeben wurde - falls nicht, Fehlermeldung und Ende
IF(empty($FZ_ID))
   {
   $strAusgabe = $strAusgabe . Funktion_Header("Fehler beim Seitenaufruf");
   $strAusgabe = $strAusgabe . "<p class=\"error_p\">Fehler! Es wurde keine Freizeit-ID angegeben!</p><br></body></html>";
   Echo $strAusgabe;
   DIE();
   }


//Prüfen, ob es sich bei der ID um eine Zahl handelt - falls nicht, Fehlermeldung und Ende
IF (preg_match('/\D/', $FZ_ID))
   {
   $strAusgabe = $strAusgabe . Funktion_Header("Fehler beim Seitenaufruf");
   $strAusgabe = $strAusgabe . "<p class=\"error_p\">Fehler! Die Freizeit-ID ist keine Zahl!</p><br></body></html>";
   Echo $strAusgabe;
   DIE();
   }


//SPAM-Prüfungen
$SPAM = FALSE;

IF  (boolSpam($FZ_ID) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($FZ_GA) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Res_Zugangscode) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Anmeldung_Quellinfo) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Anmeldung_Status_Mitarbeiter) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Pers_Nachname) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Pers_Vorname) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Pers_Geschlecht) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Pers_Religion) == TRUE)
    {$SPAM = TRUE;}
    
IF  (boolSpam($Adr_Straße) == TRUE)
    {$SPAM = TRUE;}
    
IF  (boolSpam($Adr_Nr_von) == TRUE)
    {$SPAM = TRUE;}
    
IF  (boolSpam($Adr_Buchstabe) == TRUE)
    {$SPAM = TRUE;}
    
IF  (boolSpam($Adr_Zusatz) == TRUE)
    {$SPAM = TRUE;}
    
IF  (boolSpam($Adr_PLZ) == TRUE)
    {$SPAM = TRUE;}
    
IF  (boolSpam($Adr_Ort) == TRUE)
    {$SPAM = TRUE;}                        

IF  (boolSpam($Email_Adresse) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Tel_Vorwahl) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Tel_Rufnummer) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Handy_Vorwahl) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Handy_Rufnummer) == TRUE)
    {$SPAM = TRUE;}

IF  (boolSpam($Hinweistext) == TRUE)
    {$SPAM = TRUE;}



IF ($SPAM == TRUE)
    {
    $strAusgabe = $strAusgabe . Funktion_Header("Fehler beim Seitenaufruf");
    $strAusgabe = $strAusgabe . "<p class=\"error_p\">Fehler! Offensichtlich wurde Zeilenumbrüche oder andere nicht erlaubte Sonderzeichen übergeben!</p><br></body></html>";
    Echo $strAusgabe;
    DIE();
    }



//Mit der Datenbank verbinden
Conn();

//Suchstring zusammensetzen und abschicken
$stmt = $Conn->prepare("SELECT * FROM Freizeiten WHERE FZ_ID=:fz_id");
$stmt->execute(array(':fz_id' => $FZ_ID));
$Datensätze = $stmt->rowCount();


//Falls keine Freizeit gefunden wurde, dann abbrechen
If ($Datensätze==0)
    {
    $strAusgabe = $strAusgabe . Funktion_Header("Fehler beim Seitenaufruf");
    $strAusgabe = $strAusgabe . "<p class=\"error_p\">Fehler! Unter der angegebenen ID wurde keine Freizeit gefunden!</p><br></body></html>";
    Echo $strAusgabe;
    DIE();
    }


//Datenreihe auslesen
$row = $stmt->fetch(PDO::FETCH_ASSOC);

//Variablen übernehmen
$FZ_Art = $row['FZ_Art'];
$FZ_Ort = $row['FZ_Ort'];
$FZ_Land = $row['FZ_Land'];
$FZ_Alter_min = $row['FZ_Alter_min'];
$FZ_Alter_max = $row['FZ_Alter_max'];
$FZ_Beginn = $row['FZ_Beginn'];
$FZ_Ende = $row['FZ_Ende'];
$FZ_Preis = $row['FZ_Preis'];
$FZ_Frühbucherrabatt = $row['FZ_Fruehbucherrabatt'];
$FZ_Frühbucherrabatt_Datum = $row['FZ_Fruehbucherrabatt_Datum'];
$FZ_Frühbucherrabatt_Preis = $row['FZ_Fruehbucherrabatt_Preis'];
$FZ_Anzahlung = $row['FZ_Anzahlung'];
$FZ_Mitarbeiterpreis = $row['FZ_Mitarbeiterpreis'];
$FZ_TN_max = $row['FZ_TN_max'];
$FZ_TN_min = $row['FZ_TN_min'];
$FZ_Titel = $row['FZ_Titel'];
$FZ_Titel_Geschlecht  = $row['FZ_Titel_Geschlecht'];
$FZ_Leitung  = $row['FZ_Leitung'];
$FZ_Titel_Zusatz = $row['FZ_Titel_Zusatz'] ?? "";
$FZ_Status = $row['FZ_Status'] ?? null;
$FZ_Logo = $row['FZ_Logo'] ?? null;
$FZ_Anmeldeschluss = $row['FZ_Anmeldeschluss'] ?? null;
$FZ_Preis_Info = $row['FZ_Preis_Info'] ?? "";
$FZ_Leistungen = $row['FZ_Leistungen'] ?? "";
$FZ_Leistungen_extern = $row['FZ_Leistungen_extern'] ?? "";
$FZ_Geschlecht = "";
$FZ_online_Mail_VER = $row['FZ_online_Mail_VER'];
$FZ_online_Mail_TN = $row['FZ_online_Mail_TN'];
$FZ_online_Status_Person = $row['FZ_online_Status_Person'];
$FZ_online_Gruppe = $row['FZ_online_Gruppe'];
$FZ_online_Geschwisterrabatt_aktiv = $row['FZ_online_Geschwisterrabatt'];
$FZ_online_Optionsfeld_1_aktiv = $row['FZ_online_Optionsfeld_1'];
$FZ_online_Optionsfeld_1_Beschr = $row['FZ_online_Optionsfeld_1_Beschr'];
$FZ_online_Optionsfeld_2_aktiv = $row['FZ_online_Optionsfeld_2'];
$FZ_online_Optionsfeld_2_Beschr = $row['FZ_online_Optionsfeld_2_Beschr'];
$FZ_online_Optionsfeld_3_aktiv = $row['FZ_online_Optionsfeld_3'];
$FZ_online_Optionsfeld_3_Beschr = $row['FZ_online_Optionsfeld_3_Beschr'];
$FZ_online_Einzelanmeldung = $row['FZ_online_Einzelanmeldung'];
$FZ_online_Gruppenanmeldung = $row['FZ_online_Gruppenanmeldung'];
$FZ_online_Fahrgemeinschaften = $row['FZ_online_Fahrgemeinschaften'];
$FZ_online_Zusatztext_1 = $row["FZ_online_Zusatztext_1"];
$FZ_online_Zusatztext_2 = $row["FZ_online_Zusatztext_2"];
$FZ_online_Zusatztext_3 = $row["FZ_online_Zusatztext_3"];
$FZ_online_Zusatztext_4 = $row["FZ_online_Zusatztext_4"];
$FZ_online_Zusatztext_5 = $row["FZ_online_Zusatztext_5"];
$FZ_online_Zusatztext_6 = $row["FZ_online_Zusatztext_6"];

// Freizeit Art auflösen
$stmt = $Conn->prepare("SELECT Kat_Klartext FROM Katalogwerte WHERE Katalogwerte.Kat_Schluessel=2 AND Katalogwerte.Kat_Wert=:fz_art");
$stmt->execute(array(':fz_art' => $FZ_Art));
$Datensätze = $stmt->rowCount();
If ($Datensätze==1)
{
    //Datenreihe auslesen
    $row = $stmt->fetch(PDO::FETCH_ASSOC);
    //Variablen übernehmen
    $FZ_Art = $row['Kat_Klartext'];
}

//Mitarbeiteranmeldung nur mit dem Code, den die Freizeitleitung weitergibt
If ($Anmeldung_Status_Mitarbeiter == "ma")
   {
   $Codepruefung = Mitarbeitercode_pruefen($FZ_ID, $Mitarbeitercode);
   If ($Codepruefung == "kein_code")
      {
      Echo Funktion_Header("Mitarbeiteranmeldung") . "<p class=\"error_p\">Für diese Freizeit ist keine Mitarbeiteranmeldung freigeschaltet. Bitte wende dich an die Freizeitleitung.</p><br></body></html>";
      DIE();
      }
   If ($Codepruefung == "gesperrt")
      {
      Echo Funktion_Header("Mitarbeiteranmeldung") . "<p class=\"error_p\">Es wurde zu oft ein falscher Code eingegeben. Bitte versuche es in einer Stunde noch einmal.</p><br></body></html>";
      DIE();
      }
   If ($Codepruefung <> "ok")
      {
      Mitarbeitercode_abfragen($FZ_Titel, $Mitarbeitercode <> "" || Aufrufwert("mc") <> "");
      DIE();
      }
   }
   ELSE
   {
   //Andere Werte als "ma" haben keine Bedeutung
   $Anmeldung_Status_Mitarbeiter = "";
   $Mitarbeitercode = "";
   }


//Falls nur Gruppenanmeldungen erlaubt sind, es aber keine Gruppenanmeldung ist, dann abbrechen
If (($FZ_online_Einzelanmeldung==0) && ($FZ_GA<>"1") && ($Anmeldung_Status_Mitarbeiter <> "ma"))
   {
   //Jetzt noch prüfen, ob es nicht eine Teilnehmeranmeldung eines Gruppenleiters ist
   If ($Res_Zugangscode=="")
      {
      $strAusgabe = $strAusgabe . Funktion_Header("Fehler beim Seitenaufruf");
      $strAusgabe = $strAusgabe . "<p class=\"error_p\">Fehler! Bei der ausgewählten Freizeit sind nur Gruppenanmeldungen möglich!</p><br></body></html>";
      Echo $strAusgabe;
      DIE();
      }
   }


//Falls nur Einzelanmeldungen erlaubt sind, es aber eine Gruppenanmeldung ist, dann abbrechen
If (($FZ_online_Gruppenanmeldung==0) && ($FZ_GA=="1"))
   {
   $strAusgabe = $strAusgabe . Funktion_Header("Fehler beim Seitenaufruf");
   $strAusgabe = $strAusgabe . "<p class=\"error_p\">Fehler! Bei der ausgewählten Freizeit sind nur Einzelanmeldungen möglich!</p><br></body></html>";
   Echo $strAusgabe;
   DIE();
   }

   //Prüfen, ob es sich vielleicht um eine Teilnehmeranmeldung eines Gruppenleiters handelt
   ELSE
   {
   If (($FZ_online_Gruppenanmeldung==0) && ($Res_Zugangscode<>""))
      {
      $strAusgabe = $strAusgabe . Funktion_Header("Fehler beim Seitenaufruf");
      $strAusgabe = $strAusgabe . "<p class=\"error_p\">Fehler! Bei der ausgewählten Freizeit sind nur Einzelanmeldungen möglich!</p><br></body></html>";
      Echo $strAusgabe;
      DIE();
      }
   }





//Datum umkonvertieren & Datumstext bestimmen
list($year,$month,$day) = explode("-",$FZ_Beginn);
$FZ_Beginn = $day.".".$month.".".$year;

list($year,$month,$day) = explode("-",$FZ_Ende);
$FZ_Ende = $day.".".$month.".".$year;


If ($FZ_Beginn == $FZ_Ende)
   {
   $Datumstext = "am $FZ_Beginn";
   }
   ELSE
   {
   $Datumstext = "vom $FZ_Beginn bis $FZ_Ende";
   }




//Bestimmen der richtigen Anrede der Freizeit
If ($FZ_Titel_Geschlecht == "die")
   {
   $FZ_Geschlecht = "zur";
   }
   ELSE
   {
   $FZ_Geschlecht = "zum";
   }


//Variable zum Land
If ($FZ_Land == "Deutschland")
   {
   $FZ_Land_Temp = "";
   }
   ELSE
   {
   $FZ_Land_Temp = "($FZ_Land)";
   }



// Jetzt noch prüfen, ob Freizeitoptionen vorhanden sind - hierbei nach Mitarbeiter / Teilnehmer unterscheiden
If ($Anmeldung_Status_Mitarbeiter == "ma")
   {
   $stmt = $Conn->prepare("SELECT COUNT(DISTINCT FZO.FZO_ID) FROM Freizeitoptionen AS FZO WHERE FZO.FZ_ID=:fz_id AND EXISTS (SELECT 1 FROM Ressourcen AS R WHERE R.FZO_ID = FZO.FZO_ID AND R.Res_Zielgruppe IN (4, 5, 6, 7));");
   }
   ELSE
   {
   $stmt = $Conn->prepare("SELECT COUNT(DISTINCT FZO.FZO_ID) FROM Freizeitoptionen AS FZO WHERE FZO.FZ_ID=:fz_id AND EXISTS (SELECT 1 FROM Ressourcen AS R WHERE R.FZO_ID = FZO.FZO_ID AND R.Res_Zielgruppe IN (1, 2, 3, 5, 7));");
   }

$stmt->execute(array(':fz_id' => $FZ_ID));
$Freizeitoptionen = $stmt->fetchColumn();


//*** Bei der Anmeldung eines Teilnehmers durch den Gruppenleiter dessen Daten aus der Datenbank holen
If ($Res_Zugangscode<>"")

   {

   //Suchstring zusammensetzen und abschicken
   $stmt = $Conn->prepare("SELECT * FROM Ressourcen WHERE FZ_ID=:fz_id AND Res_Zugangscode=:Zugangscode");
   $stmt->execute(array(':fz_id' => $FZ_ID, ':Zugangscode' => $Res_Zugangscode));
   $Datensätze = $stmt->rowCount();

   //Falls keine Freizeit gefunden wurde, dann abbrechen
   If ($Datensätze==0)
      {
      $strAusgabe = $strAusgabe . Funktion_Header("Fehler beim Seitenaufruf");
      $strAusgabe = $strAusgabe . "<p class=\"error_p\">Fehler! Mit dem eingegebenen Code konnte keine Gruppenanmeldung gefunden werden!</p><br><br>";
      $strAusgabe = $strAusgabe . "<p class=\"error_p\">Bitte überprüfe, ob der Link vollständig eingetragen wurde. In manchen Mailprogrammen werden lange Links unterbrochen und in zwei Zeilen dargestellt. Der Link kann aber wieder zusammengesetzt werden.</p><br><br></body></html>";
      Echo $strAusgabe;
      DIE();
      }

      

   //Datenreihe auslesen
   $row = $stmt->fetch(PDO::FETCH_ASSOC);

   //Variablen der Gruppenanmeldung übernehmen
   $GL_Res_ID = $row['Res_ID'];
   $Pers_ID = $row['Pers_ID'];
   $XML_ID = $row['XML_ID'];
   $GL_Res_Titel = $row['Res_Titel'];
   $Res_ID_intern = $row['Res_ID_intern'];
   $GL_Email = $row['Pers_Emailadresse'];

   //Datenbankverbindung trennen
   DisConn();

   }




//*** Jetzt den HTML-Code der Seite zusammenstellen
//    hierbei in Einzelanmeldung, Gruppenanmeldung und Anmeldung eines neuen Gruppenteilnehmers unterscheiden  


//Titelzeile für den Header zusammenstellen
//Anmeldung eines ganz normalen Freizeitteilnehmers ohne Gruppe
If ($FZ_GA<>"1" AND $Res_Zugangscode=="")
   {
   $strTitel = "Anmeldung zu einer Freizeit - " . $VER_mittel;
   $strPflichtfeld = "*)";
   }


//Anmeldung eines neuen Gruppenleiters
If ($FZ_GA=="1" AND $Res_Zugangscode=="")
   {
   $strTitel = "Gruppenanmeldung zu einer Freizeit - " . $VER_mittel;
   $strPflichtfeld = "*)";
   }


//Neuer Teilnehmer einer bestehenden Gruppe
If ($Res_Zugangscode<>"")
   {
   $strTitel = "Anmeldung eines neuen Teilnehmers - Gruppe: $GL_Res_Titel";
   $strPflichtfeld = "";
   } 



//Jetzt den Header zusammenstellen
$strAusgabe = $strAusgabe . Funktion_Header($strTitel) . $zu;

//Anmeldung eines ganz normalen Freizeitteilnehmers ohne Gruppe
If ($FZ_GA<>"1" AND $Res_Zugangscode=="")
   {
   $strAusgabe = $strAusgabe . ("Bitte trage alle Angaben zur Anmeldung " . h($FZ_Geschlecht) . " <b>" . h($FZ_Titel) . "</b><br>") . $zu;
   $strAusgabe = $strAusgabe . (h($Datumstext) . " in " . h($FZ_Ort) . " " . h($FZ_Land_Temp) . " ein:<br><br>") . $zu;
   }


//Anmeldung eines neuen Gruppenleiters
If ($FZ_GA=="1" AND $Res_Zugangscode=="")
   {
   $strAusgabe = $strAusgabe . "<b><u><p class=\"error_p\">Diese Anmeldeseite ist nur für Gruppenleiter gedacht!!</p></u></b><br><br>" . $zu;
   $strAusgabe = $strAusgabe . ("Bitte trage alle Angaben <b>des Gruppenleiters</b> zur Anmeldung " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . "<br>") . $zu;
   $strAusgabe = $strAusgabe . (h($Datumstext) . " in " . h($FZ_Ort) . " " . h($FZ_Land_Temp) . " ein.<br><br>") . $zu;
   $strAusgabe = $strAusgabe . "(Die Anmeldung der einzelnen Teilnehmer folgt erst später)<br><br>" . $zu;
   }


//Neuer Teilnehmer einer bestehenden Gruppe
If ($FZ_GA<>"1" AND $Res_Zugangscode<>"")
   {
   $strAusgabe = $strAusgabe . ("<b><u><p class=\"error_p\">Diese Seite ist nur für die Anmeldung eines Teilnehmers der Gruppe &#34" . h($GL_Res_Titel) . "&#34 gedacht!!</p></u></b><br><br>") . $zu;
   $strAusgabe = $strAusgabe . ("Bitte trage alle Angaben des neuen <b>Teilnehmers</b> zur Anmeldung " . h($FZ_Geschlecht) . " <b>" . h($FZ_Titel) . "</b><br>") . $zu;
   $strAusgabe = $strAusgabe . (h($Datumstext) . " in " . h($FZ_Ort) . " " . h($FZ_Land_Temp) . " ein.<br><br>") . $zu;
   $strAusgabe = $strAusgabe . "Zwingend notwendig ist nur die Eingabe der Grunddaten des Teilnehmers.<br>" . $zu;
   $strAusgabe = $strAusgabe . "Es sollten aber alle bekannten Daten eingegeben werden.<br>" . $zu;
   $strAusgabe = $strAusgabe . "Insbesondere die E-Mailadresse des Teilnehmers ist bei direkten Rückfragen oder Infomails hilfreich.<br><br>" . $zu;
   }  


//Angaben zur Freizeit (in Access unter Freizeit-Details gepflegt)
$strInfo = "";
If ((string)$FZ_Titel_Zusatz<>"")
   {
   $strInfo .= "<i>" . h($FZ_Titel_Zusatz) . "</i><br>" . $zu;
   }
If ($FZ_Status !== null && (int)$FZ_Status > 0)
   {
   $strKlartext = Funktion_Kat_Klartext($Conn, 25, $FZ_Status);
   If ($strKlartext<>"") $strInfo .= "Status: " . h($strKlartext) . "<br>" . $zu;
   }
If ($FZ_Logo !== null && (int)$FZ_Logo > 0)
   {
   $strKlartext = Funktion_Kat_Klartext($Conn, 26, $FZ_Logo);
   If ($strKlartext<>"") $strInfo .= "Kategorie: " . h($strKlartext) . "<br>" . $zu;
   }
If ((string)$FZ_Leitung<>"")
   {
   $strInfo .= "Leitung: " . h($FZ_Leitung) . "<br>" . $zu;
   }
If ((string)$FZ_Leistungen<>"")
   {
   $strInfo .= "Leistungen: " . nl2br(h($FZ_Leistungen)) . "<br>" . $zu;
   }
If ((string)$FZ_Leistungen_extern<>"")
   {
   $strInfo .= "Leistungen anderer Anbieter: " . nl2br(h($FZ_Leistungen_extern)) . "<br>" . $zu;
   }
If ((string)$FZ_Preis_Info<>"")
   {
   $strInfo .= "Hinweis zum Preis: " . nl2br(h($FZ_Preis_Info)) . "<br>" . $zu;
   }
If ((string)$FZ_Anmeldeschluss<>"" && strtotime((string)$FZ_Anmeldeschluss) !== false)
   {
   $strInfo .= "Anmeldeschluss: " . h(date("d.m.Y", strtotime((string)$FZ_Anmeldeschluss))) . "<br>" . $zu;
   }
If ($strInfo<>"")
   {
   $strAusgabe = $strAusgabe . "<p class=\"fz_info\">" . $zu . $strInfo . "</p>" . $zu;
   }


//Am Ende noch den Zusatztext einfügen
If ($FZ_online_Zusatztext_1<>"")
   {
   $strAusgabe = $strAusgabe . (h($FZ_online_Zusatztext_1) . "<br><br>") . $zu;
   }



//*** Hier unterscheiden, ob Zusatzoptionen ausgewählt werden können - falls ja, dann mit eigener Seite weitermachen
If ($Freizeitoptionen > 0)
   {
   $strAusgabe = $strAusgabe . "<form action='zusatzoption.php' method='post'>" . $zu;
   }
   ELSE
   {
   $strAusgabe = $strAusgabe . "<form action='datenueberpruefung.php' method='post'>" . $zu;
   }


//Code der Mitarbeiteranmeldung versteckt übergeben (wird bei der Überprüfung erneut geprüft)
If ($Anmeldung_Status_Mitarbeiter == "ma")
   {
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='ma_code' value='" . h($Mitarbeitercode) . "'>") . $zu;
   }

//Anzahl der Freizeitoptionen versteckt übergeben
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZO_Anzahl' value='" . h($Freizeitoptionen) . "'>") . $zu;



//Freizeitvariablen versteckt übergeben
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_ID' value='" . h($FZ_ID) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Art' value='" . h($FZ_Art) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Ort' value='" . h($FZ_Ort) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Land' value='" . h($FZ_Land) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Alter_min' value='" . h($FZ_Alter_min) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Alter_max' value='" . h($FZ_Alter_max) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Beginn' value='" . h($FZ_Beginn) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Ende' value='" . h($FZ_Ende) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Datumstext' value='" . h($Datumstext) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Preis' value='" . h($FZ_Preis) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Frühbucherrabatt' value='" . h($FZ_Frühbucherrabatt) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Frühbucherrabatt_Datum' value='" . h($FZ_Frühbucherrabatt_Datum) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Frühbucherrabatt_Preis' value='" . h($FZ_Frühbucherrabatt_Preis) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Anzahlung' value='" . h($FZ_Anzahlung) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Mitarbeiterpreis' value='" . h($FZ_Mitarbeiterpreis) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_TN_max' value='" . h($FZ_TN_max) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_TN_min' value='" . h($FZ_TN_min) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Titel' value='" . h($FZ_Titel) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Titel_Geschlecht' value='" . h($FZ_Titel_Geschlecht) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_Geschlecht' value='" . h($FZ_Geschlecht) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Mail_VER' value='" . h($FZ_online_Mail_VER) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Mail_TN' value='" . h($FZ_online_Mail_TN) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Einzelanmeldung' value='" . h($FZ_online_Einzelanmeldung) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Gruppenanmeldung' value='" . h($FZ_online_Gruppenanmeldung) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_GA' value='" . h($FZ_GA) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Anmeldung_Quellinfo' value='" . h($Anmeldung_Quellinfo) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Fahrgemeinschaften' value='" . h($FZ_online_Fahrgemeinschaften) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Zusatztext_3' value='" . h($FZ_online_Zusatztext_3) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Zusatztext_4' value='" . h($FZ_online_Zusatztext_4) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Zusatztext_5' value='" . h($FZ_online_Zusatztext_5) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Zusatztext_6' value='" . h($FZ_online_Zusatztext_6) . "'>") . $zu;


//Variablen der Gruppenanmeldung versteckt übernehmen
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='GL_Res_ID' value='" . h($GL_Res_ID) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Res_ID_intern' value='" . h($Res_ID_intern) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Res_Zugangscode' value='" . h($Res_Zugangscode) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='Pers_ID' value='" . h($Pers_ID) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='XML_ID' value='" . h($XML_ID) . "'>") . $zu;
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='GL_Email' value='" . h($GL_Email) . "'>") . $zu;


//Variablen der Landesvorwahl versteckt übergeben
$strAusgabe = $strAusgabe . "<input type='Hidden' name='landesvorwahl' value='0049'>" . $zu;
$strAusgabe = $strAusgabe . "<input type='Hidden' name='handy_landesvorwahl' value='0049'>" . $zu;
$strAusgabe = $strAusgabe . "<input type='Hidden' name='fax_landesvorwahl' value='0049'>" . $zu;


//Hashwert der Anzahl der Freizeitoptionen übergeben
$FZO_Anzahl_Hash = Funktion_SHA($Freizeitoptionen, $VER_SHA_Salt);
$strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZO_Anzahl_Hash' value='" . h($FZO_Anzahl_Hash) . "'>") . $zu;




$strAusgabe = $strAusgabe . "<!-- Tabelle einfügen --> " . $zu;
$strAusgabe = $strAusgabe . "<table border='0' cellspacing='0' class='anmeldeformular'>" . $zu;
$strAusgabe = $strAusgabe . "<tbody>" . $zu;



//Status der Person abfragen, soweit dies erforderlich ist, sonst versteckt den Standartwert Teilnehmer übernehmen
If ($Anmeldung_Status_Mitarbeiter == "ma")
   {
   $strAusgabe = $strAusgabe . "<!-- Dropdown Status --> " . $zu;
   $strAusgabe = $strAusgabe . "<tr><td></td><td>Anmeldung als</td><td>" . $zu;
   $strAusgabe = $strAusgabe . "        <span class='select'>" . $zu;
   $strAusgabe = $strAusgabe . "        <select name='status' size='1'>" . $zu;
   //$strAusgabe = $strAusgabe . "        <option>Teilnehmer</option>" . $zu;
   //$strAusgabe = $strAusgabe . "        <option>Begleitperson" . $zu;
   $strAusgabe = $strAusgabe . "        <option>Mitarbeiter</option>" . $zu;
   $strAusgabe = $strAusgabe . "        </select></span><br></td></tr>" . $zu;
   }
   ELSE
   {
   If ($FZ_online_Status_Person == -1)
      {
      $strAusgabe = $strAusgabe . "<!-- Dropdown Status --> " . $zu;
      $strAusgabe = $strAusgabe . "<tr><td></td><td>Anmeldung als *)</td><td>" . $zu;
      $strAusgabe = $strAusgabe . "        <span class='select'>" . $zu;
      $strAusgabe = $strAusgabe . "        <select name='status' size='1'>" . $zu;
      $strAusgabe = $strAusgabe . "        <option>Teilnehmer</option>" . $zu;
      $strAusgabe = $strAusgabe . "        <option>Begleitperson" . $zu;
      $strAusgabe = $strAusgabe . "        </select></span><br></td></tr>" . $zu;
      }
      ELSE
      {
      $strAusgabe = $strAusgabe . "<input type='Hidden' name='status' value='Teilnehmer'>" . $zu;
      }
   }

$strAusgabe = $strAusgabe . ("<tr><td></td><td>Nachname *)</td><td><input type='Text' name='nachname' value='" . h($Pers_Nachname) . "' MAXLENGTH=50 size=38> <br></td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td></td><td>Vorname *)</td><td><input type='Text' name='vorname' value='" . h($Pers_Vorname) . "' MAXLENGTH=50 size=38> <br></td></tr>") . $zu;

// Abfrage Geburtsdatum erstellen
$strAusgabe = $strAusgabe . "<tr><td></td><td>Geburtsdatum *)</td><td>" . $zu;
// Auswahl für Geburtstag erstellen
$strAusgabe = $strAusgabe . "        <span class='select birthday_day'>" . $zu;
$strAusgabe = $strAusgabe . "        <select name='geburtstag' size='1'>" . $zu;
for ($i=1; $i <= 31; $i++) {
   $strAusgabe = $strAusgabe . "        <option value='" . sprintf("%02d", $i) . "'";
   if ($Pers_Geburtsdatum['day'] === $i) {
      $strAusgabe = $strAusgabe . " selected ";
   }
   $strAusgabe = $strAusgabe . (">" . h($i) . "</option>") . $zu;
}
$strAusgabe = $strAusgabe . "        </select>" . $zu;
$strAusgabe = $strAusgabe . "        </span>" . $zu;
$strAusgabe = $strAusgabe . "        ." . $zu;
// Auswahl für Geburtsmonat erstellen
$strAusgabe = $strAusgabe . "        <span class='select birthday_month'>" . $zu;
$strAusgabe = $strAusgabe . "        <select name='geburtsmonat' size='1'>" . $zu;
for ($i=1; $i <= 12; $i++) {
   $strAusgabe = $strAusgabe . "        <option value='" . sprintf("%02d", $i) . "'";
   if ($Pers_Geburtsdatum['month'] === $i) {
      $strAusgabe = $strAusgabe . " selected ";
   }
   $strAusgabe = $strAusgabe . (">" . h($i) . "</option>") . $zu;
}

$strAusgabe = $strAusgabe . "        </select>" . $zu;
$strAusgabe = $strAusgabe . "        </span>" . $zu;
$strAusgabe = $strAusgabe . "        ." . $zu;

if (isset($Pers_Geburtsdatum['year'])) {
   $strAusgabe = $strAusgabe . "        <span class='birthday_year'><input type='Text' name='geburtsjahr' size=4 MAXLENGTH=4 size=10 value='" . h($Pers_Geburtsdatum['year']) . "'></span><br></td></tr>" . $zu;
} else {
   $strAusgabe = $strAusgabe . "        <span class='birthday_year'><input type='Text' name='geburtsjahr' size=4 MAXLENGTH=4 size=10 placeholder='Jahr'></span><br></td></tr>" . $zu;    
}



//Das Dropdown für die Auswahl des Geschlechts befüllen
$strAusgabe = $strAusgabe . "<!-- Dropdown Geschlecht --> " . $zu;
$strAusgabe = $strAusgabe . "<tr><td></td><td>Geschlecht *)</td><td class='select'>" . $zu;
$strAusgabe = $strAusgabe . "<select name='geschlecht' size='1'>" . $zu;

//Falls das Geschlecht der Person übergeben wurde, Vorauswahl treffen
If ($Pers_Geschlecht=="männlich")
   {
   $strAusgabe = $strAusgabe . "<option selected='selected' value='männlich'>männlich</option>" . $zu;
   $strAusgabe = $strAusgabe . "<option>weiblich</option>" . $zu;
   }
   ELSE
   If ($Pers_Geschlecht=="weiblich")
      {
      $strAusgabe = $strAusgabe . "<option>männlich</option>" . $zu;
      $strAusgabe = $strAusgabe . "<option selected='selected' value='weiblich'>weiblich</option>" . $zu;
      }
      ELSE
      {
      $strAusgabe = $strAusgabe . "<option>männlich</option>" . $zu;
      $strAusgabe = $strAusgabe . "<option>weiblich</option>" . $zu;
      }   

$strAusgabe = $strAusgabe . "</select><br></td></tr>" . $zu;




If ($VER_Religionsabfrage==0)
   {
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='religion' value=''>" . $zu;
   }
   ELSE
   {
   $strAusgabe = $strAusgabe . "<!-- Dropdown Religion --> " . $zu;
   $strAusgabe = $strAusgabe . "<tr><td></td><td>Religion / Gemeinde</td><td>" . $zu;
   $strAusgabe = $strAusgabe . "        <span class='select'>" . $zu;
   $strAusgabe = $strAusgabe . "        <select name='religion' size='1'>" . $zu;
   //Vorauswahl, falls die Religion übergeben wurde (z.B. aus der App); Liste: Religionsliste()
   foreach (Religionsliste() as $Religion_Eintrag)
      {
      $Religion_Auswahl = ($Religion_Eintrag <> "" && $Religion_Eintrag == $Pers_Religion) ? " selected='selected'" : "";
      $strAusgabe = $strAusgabe . "        <option" . $Religion_Auswahl . ">" . h($Religion_Eintrag) . "</option>" . $zu;
      }
   $strAusgabe = $strAusgabe . "        </select></span><br></td></tr>" . $zu;
}


$strAusgabe .= ("<tr><td></td><td>Straße, Nummer *)</td><td><table><tbody><tr><td><input type='Text' name='strasse' value='" . h($Adr_Straße) . "' maxlength='100' size='38'></td><td><input type='Text' value='" . h($Adr_Nr_von) . "' maxlength='5' size='5' name='hausnummer'></td></tr></tbody></table></td></tr>");
$strAusgabe = $strAusgabe . ("<tr><td></td><td>ggf. Buchstabe</td><td><input type='Text' name='buchstabe' value='" . h($Adr_Buchstabe) . "' MAXLENGTH=1 size=5> <br></td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td></td><td>ggf. Adresszusatz</td><td><input type='Text' name='zusatz' value='" . h($Adr_Zusatz) . "' MAXLENGTH=50 size=38> <br></td></tr>") . $zu;
$strAusgabe .= ("<tr><td></td><td>PLZ, Ort  *)</td><td><table><tbody><tr><td><input type='Text' maxlength='5' size='5' value='" . h($Adr_PLZ) . "' name='plz'></td><td><input type='Text' name='ort' value='" . h($Adr_Ort) . "' size='38' maxlength='50'></td></tr></tbody></table></td></tr>");
$strAusgabe = $strAusgabe . ("<tr><td></td><td>Emailadresse  " . h($strPflichtfeld) . "</td><td><input type='Text' name='email' value='" . h($Email_Adresse) . "' MAXLENGTH=100 size=38> <br></td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td></td><td>Telefon Vorwahl</td><td><input type='Text' name='vorwahl' value='" . h($Tel_Vorwahl) . "' MAXLENGTH=6> <br></td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td></td><td>Telefon Rufnummer</td><td><input type='Text' name='rufnummer' value='" . h($Tel_Rufnummer) . "' MAXLENGTH=10> <br></td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td></td><td>Handy Vorwahl</td><td><input type='Text' name='handy_vorwahl' value='" . h($Handy_Vorwahl) . "' MAXLENGTH=6> <br></td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td></td><td>Handy Rufnummer</td><td><input type='Text' name='handy_rufnummer' value='" . h($Handy_Rufnummer) . "' MAXLENGTH=10> <br></td></tr>") . $zu;
$strAusgabe = $strAusgabe . ("<tr><td></td><td>Hinweise, Sonstiges **)</td><td><input type='Text' name='hinweis' MAXLENGTH=250 size=38 value='" . h($Hinweistext) . "'> <br></td></tr>") . $zu;

//Auswahl, wie der Teilnehmer auf das Angebot aufmerksam wurde: Katalog 44 "Aufmerksam geworden durch"
//(wird in der Katalogverwaltung gepflegt und mit den übrigen Katalogwerten online gestellt)
$Aufmerksam_Liste = Funktion_Katalog(44);
if (count($Aufmerksam_Liste) > 0)
   {
   $strAusgabe = $strAusgabe . "<tr><td></td><td>Aufmerksam geworden durch</td><td>" . $zu;
   $strAusgabe = $strAusgabe . "        <span class='select'>" . $zu;
   $strAusgabe = $strAusgabe . "        <select name='aufmerksam' size='1'>" . $zu;
   $strAusgabe = $strAusgabe . "        <option value=''></option>" . $zu;
   foreach ($Aufmerksam_Liste as $Kat_Wert => $Kat_Klartext)
      {
      $strAusgabe = $strAusgabe . "        <option value='" . (int)$Kat_Wert . "'>" . h($Kat_Klartext) . "</option>" . $zu;
      }
   $strAusgabe = $strAusgabe . "        </select></span><br></td></tr>" . $zu;
   }


//Jetzt die optionalen Felder einfügen, falls die jeweilige Option ausgewählt ist

//Wenn die Gruppenfunktion aktiviert ist, weitere Schritte prüfen
If ($FZ_online_Gruppe == -1)

   //Es handelt sich nicht um eine ganz neue Gruppe
   {
   If ($FZ_GA<>"1")

       //Ein Zugangscode für eine bestehende Gruppe wurde übergeben
       {
       If ($Res_Zugangscode<>"")
           {
           $strAusgabe = $strAusgabe . ("<tr><td></td><td>Anmeldung mit Gruppe *)</td><td><input type='Text' name='GL_Res_Titel' value='" . h($GL_Res_Titel) . "' readonly='readonly' MAXLENGTH=100 size=38> <br></td></tr>") . $zu;
           }
           ELSE
           {
           $strAusgabe = $strAusgabe . "<input type='Hidden' name='GL_Res_Titel' value=''>" . $zu;
           }
       }

       //Es handelt sich um eine ganz neue Gruppe
       ELSE
       {
       $strAusgabe = $strAusgabe . "<tr><td></td><td>Anmeldung der Gruppe *)</td><td><input type='Text' name='GL_Res_Titel' MAXLENGTH=100 size=38> <br></td></tr>" . $zu;
       }
   }

   //Die Gruppenfunktion ist nicht aktiviert (bei einem gültigen Gruppencode den Gruppennamen trotzdem weitergeben)
   ELSE
   {
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='GL_Res_Titel' value='" . h($GL_Res_Titel) . "'>") . $zu;
   }


If ($FZ_online_Optionsfeld_1_aktiv == -1)
   {
   $strAusgabe = $strAusgabe . ("<tr><td></td><td>" . h($FZ_online_Optionsfeld_1_Beschr) . "</td><td><input type='Text' name='FZ_online_Optionsfeld_1' MAXLENGTH=100 size=38> <br></td></tr>") . $zu;
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_1_Beschr' value='" . h($FZ_online_Optionsfeld_1_Beschr) . "'>") . $zu;
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_1_aktiv' value='" . h($FZ_online_Optionsfeld_1_aktiv) . "'>") . $zu;
   }
   Else
   {
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Optionsfeld_1' value=''>" . $zu;
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Optionsfeld_1_Beschr' value=''>" . $zu;
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Optionsfeld_1_aktiv' value=''>" . $zu;
   }


If ($FZ_online_Optionsfeld_2_aktiv == -1)
   {
   $strAusgabe = $strAusgabe . ("<tr><td></td><td>" . h($FZ_online_Optionsfeld_2_Beschr) . "</td><td><input type='Text' name='FZ_online_Optionsfeld_2' MAXLENGTH=100 size=38> <br></td></tr>") . $zu;
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_2_Beschr' value='" . h($FZ_online_Optionsfeld_2_Beschr) . "'>") . $zu;
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_2_aktiv' value='" . h($FZ_online_Optionsfeld_2_aktiv) . "'>") . $zu;
   }
   Else
   {
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Optionsfeld_2' value=''>" . $zu;
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Optionsfeld_2_Beschr' value=''>" . $zu;
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Optionsfeld_2_aktiv' value=''>" . $zu;
   }


// Die Werte des dritten Optionsfeldes werden versteckt übergeben
If ($FZ_online_Optionsfeld_3_aktiv == -1)
   {
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_3_aktiv' value='" . h($FZ_online_Optionsfeld_3_aktiv) . "'>") . $zu;
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_3_Beschr' value='" . h($FZ_online_Optionsfeld_3_Beschr) . "'>") . $zu;
   }
   Else
   {
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Optionsfeld_3_aktiv' value='" . h($FZ_online_Optionsfeld_3_aktiv) . "'>") . $zu;
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Optionsfeld_3_Beschr' value=''>" . $zu;
   }





If ($FZ_online_Geschwisterrabatt_aktiv == -1)
   {
   $strAusgabe = $strAusgabe . "<tr><td></td><td>Geschwisterrabatt (<a href='rabatte.php' target='_blank'>info</a>)</td><td><input type='checkbox' name='FZ_online_Geschwisterrabatt' value=-1> <br></td></tr>" . $zu;
   $strAusgabe = $strAusgabe . ("<input type='Hidden' name='FZ_online_Geschwisterrabatt_aktiv' value=" . h($FZ_online_Geschwisterrabatt_aktiv) . ">") . $zu;
   }
   Else
   {
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Geschwisterrabatt' value=''>" . $zu;
   $strAusgabe = $strAusgabe . "<input type='Hidden' name='FZ_online_Geschwisterrabatt_aktiv' value=''>" . $zu;
   }


$strAusgabe = $strAusgabe . "</tbody>" . $zu;
$strAusgabe = $strAusgabe . "</table>" . $zu;
$strAusgabe = $strAusgabe . "<br>" . $zu;


//Hinweistexte
$strAusgabe = $strAusgabe . "* Die mit * markierten Felder müssen ausgefüllt werden<br>" . $zu;
$strAusgabe = $strAusgabe . "** Wünsche zur Zimmerbelegung bei Freizeiten können nicht immer berücksichtigt werden.<br><br>" . $zu;

//Zusatztext einfügen, falls vorhanden
If ($FZ_online_Zusatztext_2<>"")
   {
   $strAusgabe = $strAusgabe . (h($FZ_online_Zusatztext_2) . "<br><br>") . $zu;
   }

$strAusgabe = $strAusgabe . "<br>" . $zu;
$strAusgabe = $strAusgabe . "<input type='Submit' name='submit' value='Anmeldung fortsetzen'>" . $zu;

$strAusgabe = $strAusgabe . "</form><br>" . $zu;
$strAusgabe = $strAusgabe . "<a href='" . h($VER_Reisebedingungen) . "' target='_blank' rel='noopener'>Maßnahmebedingungen und Belehrung zum Infektionsschutzgesetz</a><br>" . $zu;
$strAusgabe = $strAusgabe . ("Probleme mit dieser Webseite bitte an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> melden.<br>") . $zu;

$strAusgabe = $strAusgabe . "<script src='script.js'></script>" . $zu;
$strAusgabe = $strAusgabe . "</BODY>" . $zu;
$strAusgabe = $strAusgabe . "</HTML>" . $zu;

ECHO $strAusgabe;


?>

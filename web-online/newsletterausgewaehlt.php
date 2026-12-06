<?PHP 

header('Content-Type: text/html; charset=UTF-8');

//error_reporting(0);

require_once __DIR__ . "/init.inc.php";



//Vorbelegungen
$fehler = FALSE;
$Ausgabetext = "";
$NL_Liste = "";

//Übergebene Variablen übernehmen
$VER_ID = Eingabe_Zahl($_POST['VER_ID'] ?? "", (int)$VER_ID);   // ohne Angabe: eigene Organisation
$Newsletterzaehler = min(max(Eingabe_Zahl($_POST['Newsletterzaehler'] ?? ""), 0), 100);
$Emailadresse = $_POST['email'] ?? "";

//Die übergebene E-Mailadresse überprüfen & bereinigen
Funktion_Emailadresse_prüfen($Emailadresse);
$Emailadresse = ohneHeader($Emailadresse);


//Systemdaten abfragen
$tagesdatum = Date("Y") . "-" . Date("m") . "-" . Date("d");
$uhrzeit = date("H:i:s");
$tagesdatum_formatiert = Date("d") . "." . Date("m") . "." . Date("Y");  
$ipadresse = $_SERVER['REMOTE_ADDR']; 
$browser=$_SERVER['HTTP_USER_AGENT'];


//Absendervariablen für den E-Mailversand zusammenstellen
$sender = "$VER_mittel - Onlineanmeldung";
$sendermail = "$VER_Email";
$text = "<html><head>";


//Bestätigungscode mit sicherem Zufall erzeugen
$Zufallszahl = Funktion_Zufallscode(16);



//Ein leeres Array für die Newsletter erstellen
$NL_ID_Bezeichnung = array();
$NL_ID = array();

//Einen Zähler für die ausgewählten Werte erstellen
$AnzahlAusgewählteAbos = 0;

//Titel der HTML-Seite einfügen
$strTitel = "Eingegebene Werte überprüfen";

//Jetzt den Header zusammenstellen
echo Funktion_Header($strTitel);

//Auslesen der Variable, ob alle Werte gelöscht werden sollen
IF (isset($_POST['AlleAbosLoeschen'])  && $_POST['AlleAbosLoeschen'] == '1')
      {
      $AlleAbosLoeschen = 1;
      }
      ELSE
      {
      $AlleAbosLoeschen = 0;
      }



//Die übergebenen Werte auslesen
foreach ((array)($_POST['NL_ID'] ?? array()) as $NL_ID[$AnzahlAusgewählteAbos]) 
         {
         
      //Prüfen, ob gleichzeitig alle Abos gelöscht werden sollen - falls ja, aussteigen
      IF ($AlleAbosLoeschen==1)
          {
          $fehlermeldung= $fehlermeldung . "<p class=\"error_p\">Du hast ein Newsletterabo und 'Alle Abos löschen' gleichzeitig gewählt. Bitte überprüfe die Angaben und entscheide Dich für eine Variante!</p>";
          $fehler=TRUE;
          }
          ELSE
          {
          $AnzahlAusgewählteAbos = $AnzahlAusgewählteAbos + 1; 
          }
          }


//Prüfen, ob überhaupt eine Auswahl erfolgte
IF ($AnzahlAusgewählteAbos == 0 && $AlleAbosLoeschen==0)
    {
    $fehlermeldung= $fehlermeldung . "<p class=\"error_p\">Du keine Auswahl getroffen. Bitte überprüfe die Angaben und entscheide Dich für eine Variante!</p>";
    $fehler=TRUE;    
    }


IF($fehler==TRUE)
   {
   $fehlermeldung= "<p class=\"error_p\">Fehler bei der Dateneingabe:</p>" . $fehlermeldung;
   ECHO $fehlermeldung;
   ECHO("<br/><input type='button' value='Zurück' onClick='history.back();'><br/>");
   Echo "</p></body>";
   Echo "</html>";
   DIE();
   }

//Datenbankverbindung aufbauen
Conn();

//Mailbegrenzung: zu viele Anfragen von dieser Adresse abweisen (es folgt eine Bestätigungsmail)
If (!Mailversand_erlaubt())
   {
   Echo Mailbegrenzung_Hinweis();
   DIE();
   }

//*** Es sollen alle Abos gelöscht werden
if ($AlleAbosLoeschen == 1)
{

    //Zuerst alle vorherigen Einträge der E-Mailadresse löschen
    $stmt = $Conn->prepare('DELETE FROM Newsletterabos WHERE Email_Adresse=:Emailadresse');  

    $Erg = $stmt->execute(array(':Emailadresse' => $Emailadresse));

    if ($Erg == FALSE) {
        Echo ("<p class=\"error_p\">Datenbankfehler - bitte kontaktiere den " . h($VER_mittel) . ".</p>");
        Echo "</p></body>";
        Echo "</html>";
        die();
    }

    //Jetzt den aktuellen Eintrag für die Löschung setzen
    $stmt = $Conn->prepare('INSERT INTO Newsletterabos (NL_ID, VER_ID, Email_Adresse, NLA_ZC, NLA_Datum, NLA_Zeit, NLA_IP, NLA_Browser) ' .
            'VALUES (0, :VER_ID, :Emailadresse, :Zufallszahl, :tagesdatum, :uhrzeit, :ipadresse, :browser);');    

    $Erg = $stmt->execute(array(
        ':VER_ID' => $VER_ID,
        ':Emailadresse' => $Emailadresse,
        ':Zufallszahl' => $Zufallszahl,
        ':tagesdatum' => $tagesdatum,
        ':uhrzeit' => $uhrzeit,
        ':ipadresse' => $ipadresse,
        ':browser' => $browser));

    if ($Erg == FALSE) {
        Echo ("<p class=\"error_p\">Datenbankfehler - bitte kontaktiere den " . h($VER_mittel) . ".</p>");
        Echo "</p></body>";
        Echo "</html>";
        die();
    }

    $Ausgabetext = "<font color=#FF0000>Alle Abos löschen wurde erfolgreich in die Datenbank eingetragen</font><br>";

    //Die Überschrift der Bestätigungsmail festlegen
    $betreff = "$VER_mittel - Alle Newsletterabos löschen (automatisch erstelltes Bestätigungsemail)";
    $text .= ("<title>" . h($VER_mittel) . " - Alle Newsletterabos löschen (automatisch erstelltes Bestätigungsemail)</title>");
//*** Es sollen Abos eingetragen werden - diese jetzt einzeln abarbeiten
} else {
    
    //Die Überschrift der Rückgabe festlegen 
    $Ausgabetext = $Ausgabetext . ("Folgende Newsletterabos wurden für Deine E-Mailadresse <b>" . h($Emailadresse) . "</b> zur Übertragung in unsere Datenbank vorgemerkt:<br><br></p><ul>");
    
    //Die Überschrift der Bestätigungsmail festlegen
    $betreff = "$VER_mittel - Auswahl von Newsletterabos (automatisch erstelltes Bestätigungsemail)";
    $text .= ("<title>" . h($VER_mittel) . " - Auswahl von Newsletterabos (automatisch erstelltes Bestätigungsemail)</title>");
    
    //Zuerst alle vorherigen Einträge der E-Mailadresse löschen
    $stmt = $Conn->prepare('DELETE FROM Newsletterabos WHERE Email_Adresse=:Emailadresse');  
    
    $Erg = $stmt->execute(array(':Emailadresse' => $Emailadresse));
   
    if ($Erg == FALSE) {
        Echo ("<p class=\"error_p\">Datenbankfehler - bitte kontaktiere den " . h($VER_mittel) . ".</p>");
        Echo "</p></body>";
        Echo "</html>";
        die();
    }
    
    $stmt = $Conn->prepare('INSERT INTO Newsletterabos (NL_ID, VER_ID, Email_Adresse, NLA_ZC, NLA_Datum, NLA_Zeit, NLA_IP, NLA_Browser) ' .
        'VALUES (:NL_ID, :VER_ID, :Emailadresse, :Zufallszahl, :tagesdatum, :uhrzeit, :ipadresse, :browser);');
    $stmtTitelHolen = $Conn->prepare('SELECT * FROM Newsletter WHERE NL_ID=:NL_ID');
    //Durchlaufschleife - alle Abos einzeln eintragen
    foreach ((array)($_POST['NL_ID'] ?? array()) as $NL_ID[$AnzahlAusgewählteAbos]) {
        $Erg = $stmt->execute(array(
            ':NL_ID' => $NL_ID[$AnzahlAusgewählteAbos],
            ':VER_ID' => $VER_ID,
            ':Emailadresse' => $Emailadresse,
            ':Zufallszahl' => $Zufallszahl,
            ':tagesdatum' => $tagesdatum,
            ':uhrzeit' => $uhrzeit,
            ':ipadresse' => $ipadresse,
            ':browser' => $browser));

        if ($Erg == FALSE) {
            Echo ("<p class=\"error_p\">Datenbankfehler - bitte kontaktiere den " . h($VER_mittel) . ".</p>");
            Echo "</p></body>";
            Echo "</html>";
            die();
        }
        
        //Den Newslettertitel holen
        $resultID = $stmtTitelHolen->execute(array(':NL_ID' => $NL_ID[$AnzahlAusgewählteAbos]));
        $row = $stmtTitelHolen->fetch(PDO::FETCH_ASSOC);
        $NL_Titel = $row['NL_Titel'];
        $NL_Liste = $NL_Liste .  "<li>" . h($NL_Titel) . "</li><br>";
    }
    $Ausgabetext = $Ausgabetext . $NL_Liste . "</ul><br>";
}
    

//Hinweistext zum Abschluss
$Ausgabetext = $Ausgabetext . "<p><font color=#FF0000><b>Wichtiger Hinweis:</b></font><br><br>Wir haben eine E-Mail mit einem Bestätigungslink an die von Dir angegebene Adresse verschickt. ";
$Ausgabetext = $Ausgabetext . "Erst wenn Du den Bestätigungslink anklickst wissen wir sicher, dass die E-Mailadresse nicht missbräuchlich angegeben wurde.<br><br>";
$Ausgabetext = $Ausgabetext . "Solange der Link nicht angeklickt wurde, werden die eingebenen Abos also nicht für Dich aktiviert oder die Löschung vorhandener Abos vollzogen!<br><br>";
$Ausgabetext = $Ausgabetext . "Sollte innerhalb der nächsten Minuten keine E-Mail bei Dir eingehen, dann überprüfe bitte nochmal die auf dieser Webseite angegebene E-Mailadresse oder den SPAM-Ordner Deines E-Mailprogramms. ";
$Ausgabetext = $Ausgabetext . ("Sollte wirklich keine Bestätigungsmail angekommen sein, so kontaktiere bitte den " . h($VER_mittel) . "<br></p>");

DisConn();





//Formatierung und weitere Daten im Kopf des Quellcodes der Bestätigungsmail
$text .= ("<style type='text/css'>
          body { background-color:#FFFFFF;
                 margin-left:10px; }
          p,li,td  { font-size:80%;
                     line-height:100%;
                     font-family:Arial,sans-serif; }
          </style>
          </head>
          <body>
          <p><b>Lieber Besucher der Webseite des " . h($VER_mittel) . ",</b></p>");


//Den eigentlichen Text der E-Mail zusammenstellen
If ($AlleAbosLoeschen == 1)
   {
   $text .= ("<p>Du hast auf unserer Webseite " . h($VER_Webseite) . " vermerkt, dass Deine E-Mailadresse " . h($Emailadresse) . " aus allen Newsletterabos ausgetragen werden soll. ");    
   $text .= "Das ist natürlich jederzeit möglich. </p>"; 
   }
   ELSE
   {
   $text .= ("<p>wir freuen uns, dass Du Dich für die Arbeit des " . h($VER_mittel) . " interessierst und Dich auf unserer " . h($VER_Webseite) . " für folgende Newsletterabos angemeldet hast:<br><br><ul>");    
   $text .= $NL_Liste . "</ul></p>";
   }


$text .= "<p>Wir wollen aber sichergehen, dass keine E-Mailadressen missbräuchlich für Newsletter von uns an- oder ";
$text .= "abgemeldet werden. Aus diesem Grund bitten wir Dich, den nachfolgenden Bestätigungslink anzuklicken und damit den Erhalt dieser E-Mail zu bestätigten. ";
$text .= "Nur so können wir uns sicher sein, dass die E-Mailadresse auch wirklich von Dir ist:<br><br>";
$text .= ("<a href='" . h($VER_Webseite_Anmeldung) . "/newsletterabobestaetigen.php?BC=" . h($Zufallszahl) . "'>" . h($VER_Webseite_Anmeldung) . "/newsletterabobestaetigen.php?BC=" . h($Zufallszahl) . "</a><br><br>");
$text .=  "<b>Hinweis: </b>";
$text .=  ("Im Rahmen der Bürozeiten werden alle online neu eingetragenen Änderungswünsche durch Mitarbeiter des " . h($VER_mittel) . " ");
$text .=  ("in die eigentliche Datenbank des " . h($VER_mittel) . " übertragen. Erst dann können die Änderungen für zukünftige Newsletterversendungen berücksichtigt werden. In Einzelfällen kann es zu ");
$text .=  "Überschneidungen kommen - d.h. ggf. bekommst Du noch keinen Newsletter oder trotz Löschungswunsch dennoch einen weiteren Newsletter, weil die Änderung noch nicht in die Offline-Datenbank ";
$text .=  "übertragen wurde.<br><br>";



//Fußzeile der E-Mail bestimmen
$text .=  ("<p>Viele Grüße</p>
           <p>" . h($VER_mittel) . " Onlinedatenbank</p><br>
           <p>Erreichbarkeit:<br>
           " . h($VER_lang) . "<br>
           " . h($VER_Strasse) . "<br>
           " . h($VER_PLZ_Ort) . "<br>
           Tel.: " . h($VER_Telefon) . "<br>
           Fax.: " . h($VER_Fax) . "<br>
           Email: <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a><br>
           Webseite: " . h($VER_Webseite) . "</p><br>
           </body>");


//Jetzt die E-Mail verschicken - BCC an den Verband
Mail_senden($Emailadresse, $betreff, $text, array("absendername" => $sender, "bcc" => $VER_Email));




Echo $Ausgabetext;

Echo h($sender);

Echo "</p></body>";
Echo "</html>";

?>
<?PHP 

header('Content-Type: text/html; charset=UTF-8');


require_once __DIR__ . "/init.inc.php";



//Benutzereingaben übernehmen
$email = $_POST['email'] ?? "";
$emailwh = $_POST['emailwh'] ?? "";

//Systemdaten abfragen
$tagesdatum = Date("Y") . "-" . Date("m") . "-" . Date("d");
$uhrzeit = date("H:i:s");
$tagesdatum_formatiert = Date("d") . "." . Date("m") . "." . Date("Y");  
$ipadresse = $_SERVER['REMOTE_ADDR']; 
$browser=$_SERVER['HTTP_USER_AGENT'];

//Browserfeld bereinigen
$browser= preg_replace("/[^a-zA-Z0-9.,;: ]/"," ",$browser);






//Kopfzeile der HTML-Datei ausgeben
//*** Jetzt den HTML-Code der Seite zusammenstellen
Echo "<html>";
Echo "<head>";
Echo "<meta http-equiv='content-type' content='text/html; charset=UTF-8'>";
Echo ("<title>E-Mailadresse für Newsletter des " . h($VER_mittel) . " sperren</title>");
Echo "<style type='text/css'>";
Echo "body { background-color:#FFFFFF; margin-left:10px; }";
Echo "h1 { font-size:100%;";
Echo "color:#FF0000;";
Echo "font-style:italic;";
Echo "border-bottom:solid thin black; }";
Echo "p,li,td  { font-size:80%;";
Echo "line-height:100%;";
Echo "font-family:Arial,sans-serif; }";
Echo "</style>";
Echo "</head>";

Echo "<body>";
Echo "<FONT FACE='Arial'>";
Echo "<FONT SIZE=2>";
Echo "<br>";



//*** Jetzt die einzelnen Variablen prüfen ***
$fehler=FALSE;
$fehlermeldung="";



//Prüfung, ob die beiden E-Mailadressen übereinstimmen
IF (trim((string)$email) !== trim((string)$emailwh))
   {
   $fehlermeldung= $fehlermeldung . "<font color=#FF0000>Die E-Mailadresse stimmt nicht mit der wiederholten E-Mailadresse überein<br></font>";
   $fehler=TRUE;
   } 


//E-Mailadresse prüfen (Pflichtfeld, Sonderzeichen, Schreibweise, Mailserver)
$email = trim((string)$email);
Funktion_Emailadresse_prüfen($email);




//Falls ein Fehler festgestellt wurde, dann abbrechen, sonst weiter
IF($fehler==TRUE)
   {
   $fehlermeldung= "<font color=#FF0000><b><u>Fehler bei der Dateneingabe:</u></b></font><br><br>" . $fehlermeldung;
   ECHO $fehlermeldung;
   ECHO("<br/><input type='button' value='Zurück' onClick='history.back();'><br/>");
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

//Vorherige Einträge für die gleiche E-Mailadresse löschen
$stmt = $Conn->prepare('DELETE FROM Newslettersperre WHERE NLS_Email_Adresse = :email AND NLS_synchronisiert<>-1');

$Erg = $stmt->execute(array(':email' => $email));

if ($Erg == FALSE) {
   ECHO ("<font color=#FF0000><b>Fehler bei der Speicherung der Newslettersperre!</b><br><br><br></font>");
   ECHO ("</BODY>");
   ECHO ("</HTML>");
   Die();   
}



//SQL-String zusammensetzen
$stmt = $Conn->prepare('INSERT INTO Newslettersperre (NLS_Email_Adresse, NLS_Datum, NLS_Zeit, NLS_IP) ' .
        'VALUES (:email, :tagesdatum, :uhrzeit, :ipadresse);');
//Werte eintragen lassen
$Erg = $stmt->execute(array(':email' => $email, ':tagesdatum' => $tagesdatum, ':uhrzeit' => $uhrzeit, ':ipadresse' => $ipadresse));

if ($Erg == FALSE) {
    ECHO ("<font color=#FF0000><b>Fehler bei der Speicherung der Newslettersperre!</b><br><br><br></font>");
    ECHO ("</BODY>");
    ECHO ("</HTML>");
    Die();   
}





//Hinweistext ausgeben
ECHO ("<font color=#FF0000><b>Die Newslettersperre wurde erfolgreich gespeichert!</b><br><br><br></font>");
ECHO ("<b>Hinweis:</b><br>");
//ECHO ("Der Wunsch auf Sperrung einer E-Mailadresse für zukünftige Newsletter des $VER_mittel ist zunächst Online zwischengespeichert. ");
//ECHO ("In regelmäßigen Abständen werden die Einträge in die Offlinedatenbank des $VER_mittel importiert. ");
//ECHO ("Die Newslettersperre wird erst in diesem Augenblick aktiv. ");
//ECHO ("In Ausnahmefällen ist es daher möglich, dass trotz der online eingetragenen Sperre noch ein Newsletter zugestellt wird.<br><br>");
ECHO (("Um Missbrauch zu verhindern wurde automatisch ein Bestätigungsmail erzeugt und an die gesperrte E-Mailadresse <b>" . h($email) . "</b> versandt. "));
ECHO ("Das E-Mail enthält noch einmal alle hier angezeigten Informationen zur Newslettersperre.<br><br>");
ECHO (("Bitte beachten Sie, dass natürlich nur E-Mailadressen gesperrt werden können, die bereits in der Datenbank des " . h($VER_mittel) . " eingetragen sind.<br><br>"));
ECHO (("Sollte trotz eingetragener Newslettersperre noch eine ungewollte Zusendung erfolgen, so wird gebeten ein E-Mail an die Adresse <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> zu senden.<br>"));
ECHO (("Falls dieses Formular mehrfach aufgerufen werden musste oder falsch angezeigt wurde, schreiben Sie uns bitte ein E-Mail an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a><br>"));


//Fußzeile der HTML-Datei ausgeben
ECHO ("</BODY>");
ECHO ("</HTML>");






//*** Jetzt ein Email an die gesperrte E-Mailadresse senden

//Absendervariablen zusammenstellen
$sender = "$VER_mittel - Newslettersperre";
$sendermail = "$VER_Email";
$text = "<html><head>";
$empfaenger = $email;
$betreff = "Newslettersperre für die E-Mailadresse $email (automatisch erstelltes Bestätigungsemail)";
$text .= ("<title>Newslettersperre für die E-Mailadresse " . h($email) . " (automatisch erstelltes Bestätigungsemail)</title>");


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


$text .= "<p><b>Hallo,</b></p>";
$text .= ("<p>Du erhälst diese automatisch generierte E-Mail als Bestätigung für die gespeicherte Newslettersperre für E-Mails des " . h($VER_mittel) . ".</p>");
$text .= ("<p>Soweit Du die Newslettersperre nicht selbst veranlasst hast oder Du doch wieder Newsletter des " . h($VER_mittel) . " erhalten willst, schreibe bitte eine E-Mail an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>.</p>");
//$text .= "<p>Bitte beachte, dass die Newslettersperre erst nach dem nächsten Import der Einträge in unsere Offline-Datenbank wirksam wird.</p>";
//$text .= "<p>In Ausnahmefällen ist es daher möglich, dass trotz der online eingetragenen Sperre noch ein Newsletter zugestellt wird.</p><br>";
$text .= "<p>Viele Grüße</p>";
$text .= ("<p>Dein Team des " . h($VER_mittel) . "</p><br>");
$text .= "<p><u>Erreichbarkeit:</u><br>";
$text .= (h($VER_lang) . "<br>");
$text .= (h($VER_Strasse) . "<br>");
$text .= (h($VER_PLZ_Ort) . "<br>");
$text .= ("Tel.: " . h($VER_Telefon) . "<br>");
$text .= ("Fax.: " . h($VER_Fax) . "<br>");
$text .= ("Email: <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a><br>");
$text .= ("Webseite: " . h($VER_Webseite) . "</p><br>");
$text .= "</body>";




//Mail versenden
Mail_senden($empfaenger, $betreff, $text, array("absendername" => $sender));






   
?>
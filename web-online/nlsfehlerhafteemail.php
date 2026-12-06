<?PHP 

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";



//Erst einmal pruefen, ob der Zugangscode richtig ist


If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Sperrungen_Fehler", -1, "Falscher Zugangscode!<br>Der Zugriff auf die Schnittstelle für fehlerhafte Newslettersperren wurde verweigert!");
   die();
   }
   
   
//Übergebene Variable holen
$NLS_ID = $_POST["NLS_ID"] ?? "";



//Mit der Datenbank verbinden
Conn();

//Suchstring zusammensetzen und abschicken
$stmt = $Conn->prepare('SELECT * FROM Newslettersperre WHERE NLS_ID=:NLS_ID');
$stmt->execute(array(':NLS_ID' => $NLS_ID));
$Datensätze = $stmt->rowCount();

//Falls keine passende Newslettersperre gefunden wurde, dann abbrechen
If ($Datensätze==0)
   {
   Echo Funktion_XML_Ausgabe_Einzelwert("Sperrungen_Fehler", -2, "Unter der angegebenen ID wurde keine Newslettersperre gefunden!");
   DisConn();
   die();
   }


//Datenreihe auslesen
$row = $stmt->fetch(PDO::FETCH_ASSOC);


//Variablen übernehmen
$Email_Adresse = $row['NLS_Email_Adresse'];




//*** Jetzt ein Email an die gesperrte E-Mailadresse senden

//Absendervariablen zusammenstellen
$sender = "$VER_mittel - Newslettersperre";
$sendermail = "$VER_Email";
$text = "<html><head>";
$empfaenger = $Email_Adresse;
$betreff = "Newslettersperre für die E-Mailadresse $Email_Adresse (Fehler bei der Bearbeitung)";
$text .= "<title>Newslettersperre für die E-Mailadresse " . h($Email_Adresse) . " (Fehler bei der Bearbeitung)</title>";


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
$text .= "<p>Du erhältst diese automatisch generierte E-Mail, da Du vor kurzem für die E-Mailadresse " . h($Email_Adresse) . " eine Newslettersperre für alle Zusendungen des $VER_mittel auf unserer Webseite eingetragen hast.</p>";
$text .= "<p>Die eingetragene E-Mailadresse " . h($Email_Adresse) . " ist aber gar nicht in der Datenbank des $VER_mittel gespeichert. Daher konnte auch keine Newslettersperre erfolgen.</p>";
$text .= "<p>Solltest Du noch weitere E-Mail-Adressen haben die in Frage kommen, kannst Du unter $VER_NLS_Link die entsprechende Adresse austragen.</p>";
$text .= "<p>Viele Grüße</p>";
$text .= "<p>Dein Team des $VER_mittel</p><br>";
$text .= "<p><u>Erreichbarkeit:</u><br>";
$text .= "$VER_lang<br>";
$text .= "$VER_Strasse<br>";
$text .= "$VER_PLZ_Ort<br>";
$text .= "Tel.: $VER_Telefon<br>";
$text .= "Fax.: $VER_Fax<br>";
$text .= "Email: <a href='mailto:$VER_Email'>$VER_Email</a><br>";
$text .= "Webseite: $VER_Webseite</p><br>";
$text .= "</body>";




//Mail versenden
Mail_senden($empfaenger, $betreff, $text, array("absendername" => $sender, "bcc" => $VER_Email));




//Abfrage zusammenstellen
$stmt = $Conn->prepare('UPDATE Newslettersperre SET NLS_Fehlermail=-1 WHERE NLS_ID=:NLS_ID');
$stmt->execute(array(':NLS_ID' => $NLS_ID));
$Datensätze = $stmt->rowCount();


//Erfolgsmeldung ausgeben und Verbindung zur Datenbank trennen 
Echo Funktion_XML_Ausgabe_Einzelwert("Sperrungen_Fehler", 1, "Die E-Mail an die gesperrte Adresse wurde erfolgreich verschickt!");
DisConn();


?>
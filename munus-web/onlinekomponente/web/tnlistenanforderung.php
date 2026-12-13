<?PHP 

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";




//Kopf der Ausgabeseite erstellen
Echo "<html>";
Echo "<head>";
Echo "<meta http-equiv='content-type' content='text/html; charset=UTF-8'>";
Echo "<title>Anforderung einer Teilnehmer- Mitarbeiterliste</title>";
Echo "<style type='text/css'>";
Echo "body { background-color:#FFFFFF; margin-left:10px; }";
Echo "* { color:black; }";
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




//Erst einmal die Variablen holen
$FZ_ID = Eingabe_Zahl($_GET["FID"] ?? "");
$Pers_ID = Eingabe_Zahl($_GET["PID"] ?? "");
$Email_ID = Eingabe_Zahl($_GET["EID"] ?? "");
$FZ_online_MA_ZC = trim((string)($_GET["ZC"] ?? ""));
$TLA_Listenart = trim((string)($_GET["LA"] ?? ""));
if (!preg_match('/^[A-Za-z0-9]{0,10}$/', $TLA_Listenart)) { $TLA_Listenart = ""; }
$ipadresse = $_SERVER['REMOTE_ADDR']; 
$tagesdatum = Date("Y") . "-" . Date("m") . "-" . Date("d");
$uhrzeit = date("H:i:s");
$tagesdatum_formatiert = Date("d") . "." . Date("m") . "." . Date("Y");  


//Übernommene Variablen prüfen
If ($FZ_ID <= 0)
   {
   Echo ("<b><font color=#FF0000>Fehler! Es wurde keine ID einer Freizeit mit dem Link übergeben!</font></b><br><br>");
   Echo ("Bitte überprüfe, ob der Link vollständig und korrekt in den Browser übernommen wurde!<br><br>");
   Echo (("Ist dies der Fall, so handelt es sich um einen Programmfehler. 
         Bitte schicke in diesem Fall ein kurzes Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>.<br><br></body></html>"));
   die();
   }

If (!preg_match('/^[A-Za-z0-9]{4,64}$/', $FZ_online_MA_ZC))
   {
   Echo ("<b><font color=#FF0000>Fehler! Es wurde kein Code für die Anforderung der Teilnehmerliste für die Freizeit mit dem Link übergeben!</font></b><br><br>");
   Echo ("Bitte überprüfe, ob der Link vollständig und korrekt in den Browser übernommen wurde!<br><br>");
   Echo (("Ist dies der Fall, so handelt es sich um einen Programmfehler. 
         Bitte schicke in diesem Fall ein kurzes Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>.<br><br></body></html>"));
   die();
   }


//Mit der Datenbank verbinden
Conn();


//Erst einmal überprüfen, ob die Freizeit online eingetragen ist
$stmt = $Conn->prepare("SELECT * FROM Freizeiten WHERE FZ_ID=:fz_id");
$stmt->execute(array(':fz_id' => $FZ_ID));
$Datensätze = $stmt->rowCount();

//Falls keine Freizeit gefunden wurde, dann abbrechen
If ($Datensätze==0)
   {
   Echo (("<b><font color=#FF0000>Fehler! Es wurde keine Freizeit mit der ID " . h($FZ_ID) . " in der Onlinedatenbank gefunden!</font></b><br><br>"));
   Echo (("Möglicherweise wurde die Freizeit bereits aus der Onlinedatenbank entfernt. 
          In diesem Fall können die Teilnehmerlisten nicht direkt online angefordert werden.  
          Bitte schicke ein kurzes Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> - 
          Du erhältst dann die gewünschten Listen so schnell wie möglich.<br><br></body></html>"));
   DisConn();
   die();
   }


//Datenreihe auslesen
$row = $stmt->fetch(PDO::FETCH_ASSOC);

//Variablen übernehmen
$FZ_online_MA_ZC_temp = $row['FZ_online_MA_ZC'];
$FZ_Titel = $row['FZ_Titel'];
$FZ_Titel_Geschlecht = $row['FZ_Titel_Geschlecht'];
$FZ_Ort = $row['FZ_Ort'];


//Bestimmen der richtigen Anrede der Freizeit
If ($FZ_Titel_Geschlecht == "die")
   {
   $FZ_Geschlecht = "für die";
   }
   else
   {
   $FZ_Geschlecht = "für das";
   }   




//Prüfen, ob der Zugangscode richtig war
If ((string)$FZ_online_MA_ZC_temp === "" || !hash_equals((string)$FZ_online_MA_ZC_temp, $FZ_online_MA_ZC))
   {
   Echo ("<b><font color=#FF0000>Der mit dem Link übergebene Zugangscode stimmt nicht mit dem Code in der Datenbank überein!</font></b><br><br>");
   Echo ("Bitte überprüfe, ob der Link vollständig und korrekt in den Browser übernommen wurde!<br><br>");
   Echo (("Ist dies der Fall, so handelt es sich um einen Programmfehler. 
         Bitte schicke in diesem Fall ein kurzes Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>.<br><br></body></html>"));
   die;   
   }

//Abfrage zusammenstellen
$stmt = $Conn->prepare('DELETE FROM Teilnehmerlistenanforderung WHERE FZ_ID=:FZ_ID AND TLA_Listenart=:TLA_Listenart AND FZ_online_MA_ZC=:FZ_online_MA_ZC AND TLA_synchronisiert=0');
$stmt->execute(array(':FZ_ID' => $FZ_ID, ':TLA_Listenart' => $TLA_Listenart, ':FZ_online_MA_ZC' => $FZ_online_MA_ZC));
$Datensätze = $stmt->rowCount();


//Abfrage zusammenstellen
$stmt = $Conn->prepare('INSERT INTO Teilnehmerlistenanforderung (FZ_ID, Pers_ID, Email_ID, FZ_online_MA_ZC, TLA_Listenart, TLA_Datum, TLA_Zeit, TLA_IP) VALUES ' .
'(:FZ_ID, :Pers_ID, :Email_ID, :FZ_online_MA_ZC, :TLA_Listenart, :tagesdatum, :uhrzeit, :ipadresse);');
$stmt->execute(array(':FZ_ID' => $FZ_ID, ':Pers_ID' => $Pers_ID, ':Email_ID' => $Email_ID, ':FZ_online_MA_ZC' => $FZ_online_MA_ZC, ':TLA_Listenart' => $TLA_Listenart, ':tagesdatum' => $tagesdatum, ':uhrzeit' => $uhrzeit, ':ipadresse' => $ipadresse));
$Datensätze = $stmt->rowCount();

If ($Datensätze==0)
   {
   Echo (("<b><font color=#FF0000>###Fehler!###</font></b><br><br>
          Bitte überprüfen, ob der Link vollständig und korrekt in den Browser übernommen wurde!<br><br>
          Ist dies der Fall, so handelt es sich um einen internen Programmfehler. 
          Bitte schicke in diesem Fall ein kurzes Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>.<br><br></body></html>"));
   }
If ($Datensätze==1)
   {
   Echo (("<b>+++ Die Anforderung der Teilnehmerliste " . h($FZ_Geschlecht) . " " . h($FZ_Titel) . " in " . h($FZ_Ort) . " wurde vermerkt  +++<br><br></b>
         Beim nächsten Datenimport durch den " . h($VER_mittel) . " werden alle Anforderungen bearbeitet und die Listen anschließend automatisch per E-Mail übersandt. Dies kann unter Umständen einige Tage dauern.<br><br> 
         Falls Du noch Fragen hast oder die Teilnehmerliste in einigen Tagen noch nicht zugesandt wurde, kannst Du gerne eine E-Mail an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> 
         schicken.<br><br>
         Dein Team des " . h($VER_mittel) . "</body></html>"));
   }
   
If ($Datensätze>1)
   {
   Echo (("<b><font color=#FF0000>###Fehler!###</font></b><br><br>
          Bitte überprüfen, ob der Link vollständig und korrekt in den Browser übernommen wurde!<br><br>
          Ist dies der Fall, so handelt es sich um einen internen Programmfehler. 
          Bitte schicke in diesem Fall ein kurzes Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>.<br><br></body></html>"));
   }


//Verbindung zur Datenbank trennen 
DisConn();
?>
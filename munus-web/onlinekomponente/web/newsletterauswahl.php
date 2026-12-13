<?PHP 

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";



//Ggf. übergebene Verbands-ID übernehmen
$VER_ID = $_GET["verid"] ?? "";

//Variablen deklarieren
$strTitel = "";


//Titel der HTML-Seite einfügen
$strTitel = "Newsletterabos auswählen";

//Jetzt den Header zusammenstellen
echo Funktion_Header($strTitel);

//*** Jetzt die verfügbaren Newsletterabos holen
Conn();

//Suchstring je nach übergebener Verbands-ID zusammensetzen und abschicken
If ($VER_ID=="")
   {
   $stmt = $Conn->prepare("SELECT * FROM Newsletter ORDER BY NL_ID");
   $stmt->execute();
   }
   ELSE
   {
   $stmt = $Conn->prepare("SELECT * FROM Newsletter WHERE VER_ID=:VER_ID ORDER BY NL_ID");
   $stmt->execute(array(':VER_ID' => $VER_ID));
   }


$Datensätze = $stmt->rowCount();

//Falls keine Newsletter gefunden wurde, dann abbrechen
If ($Datensätze==0)
   {
   Echo ("<font color=#FF0000>Fehler! Es wurden keine Newsletterabos gefunden!</font><br>");
   die();
   }

//Ein leeres Array für die Newsletter erstellen
$NL_ID_intern = array();
$NL_ID = array();
$NL_Titel = array();
$NL_Beschreibung = array();
$Newsletterzaehler = 1;


//Jetzt alle Workshopdaten auslesen
WHILE($Zeile=$stmt->fetch(PDO::FETCH_ASSOC))
      {
      $NL_ID_intern[$Newsletterzaehler] = $Zeile['NL_ID_intern'];
      $NL_ID[$Newsletterzaehler] = $Zeile['NL_ID'];
      $NL_Titel[$Newsletterzaehler] = $Zeile['NL_Titel'];
      $NL_Beschreibung[$Newsletterzaehler] = $Zeile['NL_Beschreibung'];
      $Newsletterzaehler = $Newsletterzaehler + 1;
      }



//*** Ziel der Seite
Echo "<form action='newsletterausgewaehlt.php' method='post'>";
  
    
//Variablen versteckt übergeben    
Echo ("<input type='Hidden' name='VER_ID' value='" . h($VER_ID) . "'>");
Echo ("<input type='Hidden' name='Newsletterzaehler' value='" . h($Newsletterzaehler) . "'>");


//Text vor der Liste der verfügbaren Newsletter
Echo ("<p align='left' class='text'>Nachfolgend werden alle Newsletter des " . h($VER_mittel) . " angezeigt, die abonniert werden können. ");
Echo "Bitte kreuze alle Newsletter an, die Du zukünftig erhalten willst. Natürlich musst Du auch Deine E-Mailadresse in das Feld darunter schreiben, "; 
Echo "damit wir wissen, wohin die Newsletter verschickt werden sollen.</p>";
Echo "<p align='left' class='text'> Wenn Du alle Newsletterabos löschen willst, dann klicke einfach 'Alle Abos löschen' an.<br><br>";
 
Echo "<!-- Tabelle einfügen --> ";
Echo "<table width='500px' border='0' cellspacing='0'>";
Echo "<td width='10px'></td><td width='400px'></td><td width='10px'></td><td width='2px'></td>";

//Farbe festlegen
$Farbe = "#FFFFFF";

//Pro auswählbaren Newsletter eine Zeile einfügen
for($i = 1; $i < $Newsletterzaehler; $i++)
   {
   Echo ("<tr bgcolor=" . h($Farbe) . "><td>" . h($i) . ".</td><td><b>" . h($NL_Titel[$i]) . "</b></td><td><input type='checkbox' name='NL_ID[]' value='" . h($NL_ID[$i]) . "'><br></td>");
   Echo ("<td><input type='Hidden' name='" . h($i) . "' value='" . h($NL_ID[$i]) . "'></td></tr>");
   
   If ($Farbe == "#FFFFFF")
      {
      $Farbe = "#BFBFBF";
      }
      ELSE
      {
      $Farbe = "#FFFFFF";
      }
   }


//Leerzeilen, E-Mailadresse und Löschmöglichkeit
Echo ("<tr bgcolor=" . h($Farbe) . "><td> </td><td><font color=" . h($Farbe) . ">.</font></td><td></td><td></td></tr>");
Echo "<tr><td> </td><td><font color=#FFFFFF>.</font></td><td></td><td></td></tr>";
Echo "<tr><td> </td><td><font color=#FFFFFF>.</font></td><td></td><td></td></tr>";
Echo "<tr><td></td><td><font color=#FF0000>Alle Abos löschen</font></td><td><input type='checkbox' name='AlleAbosLoeschen' value='1'> <br></td></tr>";
Echo "<tr><td> </td><td><font color=#FFFFFF>.</font></td><td></td><td></td></tr>";
Echo "<tr><td> </td><td><font color=#FFFFFF>.</font></td><td></td><td></td></tr>";
Echo "<tr><td> </td><td><b>E-Mailadresse:</b></td><td></td><td></td></tr>";
Echo "<tr><td> </td><td><input type='Text' name='email' MAXLENGTH=100 size=38></td><td></td><td></td></tr>";
Echo "<tr><td> </td><td><font color=#FFFFFF>.</font></td><td></td><td></td></tr>";


//Weiter-Button einfügen
Echo "<tr><td></td><td></td><td><input type='Submit' name='submit' value='Auswahl absenden'></td></tr></p>";


Echo "</table>";
Echo "<br>";
Echo "<br>";

Echo "</form><br>";

Echo "<p align='left' class='text'><b><u>Hinweis:</b></u> Neben festen Newsletterabos zu bestimmten Themen verschicken wir auch allgemeine Newsletter an (ehem.) Teilnehmer unserer Schulungen, Events und Freizeiten "; 
Echo "sowie an Gemeindemitarbeiter. Wenn Du Deine E-Mailadresse für diese Newsletter sperren willst, kannst Du das <a href='newslettersperre.php'>hier</a> tun.</p>";

Echo ("<p align='left' class='text'>Probleme mit dieser Webeseite bitte an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> melden.<br></p>");

Echo "</FONT>";
Echo "</FONT>";
Echo "</body>";

Echo "</html>";

?>
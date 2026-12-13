<?PHP 

header('Content-Type: text/html; charset=UTF-8');


require_once __DIR__ . "/init.inc.php";







//Erst einmal ggf. übergebene E-Mailadressen auslesen
$Email_Adresse = $_GET["ea"] ?? "";



//*** Jetzt den HTML-Code der Seite zusammenstellen
Echo "<html>";
Echo "<head>";
Echo "<meta http-equiv='content-type' content='text/html; charset=UTF-8'>";
Echo ("<title>E-Mailadresse für Newsletter des " . h($VER_mittel) . " sperren</title>");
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
Echo "<br>";
Echo ("Bitte tragen Sie hier Ihre E-Mailadresse ein, die für zukünftige Newsletterzusendungen des " . h($VER_mittel) . " gesperrt werden soll.<br>");
Echo ("Es können nur E-Mailadressen gesperrt werden, die in der Datenbank des " . h($VER_mittel) . " bereits eingetragen sind.<br><br><br>");
Echo "<form action='nlseintragen.php' method='post'>";
Echo "<!-- Tabelle einfügen --> ";
Echo "<table width='500px' border='0' cellspacing='0'>";
Echo "<td width='10px'></td><td width='190px'></td><td width='300'></td>";


// Je nachdem, ob eine E-Mailadresse übergeben wurde oder nicht, Feld vorbefüllen
If ($Email_Adresse=="")
   {
   Echo "<tr><td> </td><td>E-Mailadresse:</td><td><input type='Text' name='email' MAXLENGTH=100 size=38> <br></td></tr>";
   Echo "<tr><td> </td><td>Wiederholung E-Mailadresse:</td><td><input type='Text' name='emailwh' MAXLENGTH=100 size=38> <br><br></td></tr>";
   }
   
   ELSE
   {
   Echo ("<tr><td> </td><td>E-Mailadresse:</td><td><input type='Text' name='email' MAXLENGTH=100 size=38 value='" . h($Email_Adresse) . "'> <br></td></tr>");
   Echo ("<tr><td> </td><td>Wiederholung E-Mailadresse:</td><td><input type='Text' name='emailwh' MAXLENGTH=100 size=38 value='" . h($Email_Adresse) . "'> <br><br></td></tr>");
   }


Echo "</table>";
Echo "<br>";

Echo "<br>";
Echo "<br>";
Echo "<br>";
Echo "<input type='Submit' name='submit' value='Newslettersperre eintragen'>";

Echo "</form><br>";
Echo ("Probleme mit dieser Webeseite bitte an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> melden.<br>");

Echo "</FONT>";
Echo "</FONT>";
Echo "</body>";

Echo "</html>";

?>

<?PHP 

header('Content-Type: text/html; charset=UTF-8');


require_once __DIR__ . "/init.inc.php";


//Erst einmal die Variablen holen
$PersFZ_ID = Eingabe_Zahl($_GET["PersFZ_ID"] ?? "");
$zugangscode = trim((string)($_GET["ZC"] ?? ""));
$ipadresse = $_SERVER['REMOTE_ADDR']; 
$tagesdatum = Date("Y") . "-" . Date("m") . "-" . Date("d");
$uhrzeit = date("H:i:s");
$tagesdatum_formatiert = Date("d") . "." . Date("m") . "." . Date("Y");  


//Variablen prüfen
If ($PersFZ_ID <= 0)
   {
   echo Funktion_Header("Fehler beim Seitenaufruf");
   Echo ("<p>Es wurde keine ID einer Freizeitanmeldung angegeben!<br><br>");
   Echo ("Bitte überprüfen, ob der Link vollständig und korrekt in den Browser übernommen wurde!<br><br>");
   Echo (("Ist dies der Fall, so handelt es sich um einen Programmfehler. 
         Bitte schicke in diesem Fall ein kurzes Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> 
         und bestätige damit den Erhalt der Teilnehmerbestätigung.<br><br></p></body></html>"));
   die();
   }

If (!preg_match('/^[A-Za-z0-9]{4,64}$/', $zugangscode))
   {
   echo Funktion_Header("Fehler beim Seitenaufruf");
   Echo ("<p>Es wurde kein Code für die Bestätigung der Freizeitanmeldung angegeben!<br><br>");
   Echo ("Bitte überprüfen, ob der Link vollständig und korrekt in den Browser übernommen wurde!<br><br>");
   Echo (("Ist dies der Fall, so handelt es sich um einen Programmfehler. 
         Bitte schicke in diesem Fall ein kurzes Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> 
         und bestätige damit den Erhalt der Teilnehmerbestätigung.<br><br></p></body></html>"));
   die();
   }




//Datenbankverbindung aufbauen
Conn();

//Abfrage zusammenstellen
$stmt = $Conn->prepare('UPDATE Anmeldebestaetigung SET AB_bestaetigt=-1, AB_bestaetigt_Datum=:tagesdatum, AB_bestaetigt_Zeit=:uhrzeit, AB_bestaetigt_IP=:ipadresse  WHERE PersFZ_ID=:PersFZ_ID AND AB_ZC=:zugangscode');
$stmt->execute(array(':tagesdatum' => $tagesdatum, ':uhrzeit' => $uhrzeit, ':ipadresse' => $ipadresse, ':PersFZ_ID' => $PersFZ_ID, ':zugangscode' => $zugangscode));
$Datensätze = $stmt->rowCount();


echo Funktion_Header("Bestätigungslink aufrufen");


If ($Datensätze==0)
   {
   Echo (("<p>###Fehler!###<br><br>
          Bitte überprüfen, ob der Link vollständig und korrekt in den Browser übernommen wurde!<br><br>
          Ist dies der Fall, so handelt es sich um einen internen Programmfehler. 
          Bitte schicke in diesem Fall ein kurzes Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> 
          und bestätige damit den Erhalt der Teilnehmerbestätigung.<br><br></p>"));
   }
If ($Datensätze==1)
   {
   Echo (("<p>+++ Vielen Dank, dass Du den Erhalt der Teilnahmebestätigung bestätigt hast! +++<br><br>
         Falls Du noch Fragen hast, kannst Du gerne ein Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> 
         schicken.<br><br>
         Dein Team des " . h($VER_mittel) . "</p>
         "));
   }
If ($Datensätze>1)
   {
   Echo (("<p>---Fehler!---<br><br>
          Bitte überprüfen, ob der Link vollständig und korrekt in den Browser übernommen wurde!<br><br>
          Ist dies der Fall, so handelt es sich um einen internen Programmfehler. 
          Bitte schicke in diesem Fall ein kurzes Email an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> 
          und bestätige damit den Erhalt der Teilnehmerbestätigung.<br><br></p>"));
   }


Echo "</body>";
Echo "</html>";


//Verbindung zur Datenbank trennen 
DisConn();
?>
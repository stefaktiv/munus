<?PHP 

require_once __DIR__ . "/init.inc.php";




//Erst einmal prüfen, ob der Aufruf gültig signiert ist (siehe zugang.inc.php)
$Vorname = trim((string)($_GET["V"] ?? ""));
$Nachname = trim((string)($_GET["N"] ?? ""));
$GM_importiert_durch = $Vorname . " " . $Nachname;
$GM_importiert_am = Date("Y") . "-" . Date("m") . "-" . Date("d");

If (!Zugang_gueltig($VER_HMAC_Schluessel))
   {
   Echo ("Falscher Zugangscode!<br>Der Zugriff auf die Seite wurde verweigert!");
   die();
   }


//Die Anmeldung-ID übernehmen
$GM_ID = Eingabe_Zahl($_GET["ID"] ?? "");

If ($GM_ID <= 0)
   {
   Echo ("Es wurde keine Anmeldung-ID angegeben!");
   die();
   }


//Datenbankverbindung aufbauen
Conn();


//Zuerst die vorher importierten Datensätze löschen, soweit diese vor mehr als 7 Tagen importiert wurden
$Datum=date('Y-m-d');
$Datum_arr=explode('-',$Datum);
$Datum2=Date("Y-m-d",mktime(0,0,0,$Datum_arr[1],$Datum_arr[2]-7,$Datum_arr[0]));
$stmt = $Conn->prepare("DELETE FROM Gemeindemitarbeiter WHERE GM_importiert = -1 AND GM_importiert_am<:Datum2");
$stmt->execute(array(':Datum2' => $Datum2));

//Abfrage zusammenstellen
$stmt = $Conn->prepare("UPDATE Gemeindemitarbeiter SET GM_importiert=-1, GM_importiert_durch=:GM_importiert_durch, GM_importiert_am=:GM_importiert_am WHERE GM_ID=:GM_ID");
$stmt->execute(array(':GM_importiert_durch' => $GM_importiert_durch, ':GM_importiert_am' => $GM_importiert_am, ':GM_ID' => $GM_ID));
$Datensätze = $stmt->rowCount();

header("Content-Type: text/xml; charset=UTF-8");
$ok = ($Datensätze == 1);
echo "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<Gemeindemitarbeiter>\n";
echo "\t<Rueckmeldung>" . ($ok ? 1 : -1) . "</Rueckmeldung>\n";
echo "\t<Rueckmeldung_Klartext>" . ($ok ? "Die Rückmeldung wurde als übernommen markiert."
    : ($Datensätze == 0 ? "Keine Rückmeldung mit dieser ID gefunden." : "Mehr als eine Rückmeldung mit dieser ID gefunden.")) . "</Rueckmeldung_Klartext>\n";
echo "</Gemeindemitarbeiter>\n";

//Verbindung zur Datenbank trennen 
DisConn();
?>
<?PHP
/**
 * Bestätigungslink aus einer Mail der Verwaltung (Munus 2, Stufe A4): vermerkt, dass die Mail
 * angekommen ist. Gespeichert werden nur Datum und Uhrzeit, keine IP-Adresse.
 */

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";

$PersFZ_ID = Eingabe_Zahl($_GET["PersFZ_ID"] ?? "");
$zugangscode = trim((string)($_GET["ZC"] ?? ""));

$kontakt = "Bitte prüfen, ob der Link vollständig in den Browser übernommen wurde. Hilft das nicht, "
         . "genügt eine kurze E-Mail an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>.";

echo Funktion_Header("Empfang bestätigen");

If ($PersFZ_ID <= 0 || !preg_match('/^[A-Za-z0-9]{4,64}$/', $zugangscode))
   {
   Echo "<p class=\"error_p\">Der Link ist unvollständig.</p><p>" . $kontakt . "</p></body></html>";
   die();
   }

Conn();

$stmt = $Conn->prepare("UPDATE Anmeldebestaetigung SET AB_bestaetigt = -1, AB_bestaetigt_Datum = CURDATE(), AB_bestaetigt_Zeit = CURTIME(), " .
                       "AB_bestaetigt_IP = '' WHERE PersFZ_ID = :ID AND AB_ZC = :ZC");
$stmt->execute(array(':ID' => $PersFZ_ID, ':ZC' => $zugangscode));
$gefunden = $stmt->rowCount() > 0;
If (!$gefunden)
   {
   // Ein zweiter Klick ändert nichts mehr (rowCount ist dann 0); der Link gilt trotzdem.
   $gefunden = (int)db_abfrage("SELECT COUNT(*) FROM Anmeldebestaetigung WHERE PersFZ_ID = ? AND AB_ZC = ?", array($PersFZ_ID, $zugangscode))->fetchColumn() > 0;
   }

If ($gefunden)
   {
   Echo "<p><b>Vielen Dank!</b> Der Empfang ist bestätigt.</p>"
      . "<p>Bei Fragen hilft eine E-Mail an <a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> weiter.</p>"
      . "<p>" . h($VER_mittel) . "</p>";
   }
Else
   {
   Echo "<p class=\"error_p\">Der Link ist nicht (mehr) gültig.</p><p>" . $kontakt . "</p>";
   }

Echo "</body></html>";

DisConn();

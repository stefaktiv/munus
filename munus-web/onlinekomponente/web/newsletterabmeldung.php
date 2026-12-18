<?PHP
/**
 * Abmeldung von allen Newslettern mit einem Klick (RFC 8058). Jeder Newsletter aus der Verwaltung
 * enthält einen signierten Link auf diese Seite und die Kopfzeilen „List-Unsubscribe“ und
 * „List-Unsubscribe-Post“.
 *
 * - Aufruf des Links (GET): zeigt nur die Schaltfläche „Abmelden“ und ändert nichts, weil
 *   Virenscanner und Vorschauen Links in Mails von selbst aufrufen.
 * - Schaltfläche oder Mailprogramm (POST, Inhalt „List-Unsubscribe=One-Click“): trägt die Sperre
 *   ein, ohne weitere Eingabe und ohne Bestätigungsmail. Die Verwaltung holt sie mit den übrigen
 *   Newslettersperren ab.
 *
 * Gespeichert werden Mailadresse, Datum und Uhrzeit, keine IP-Adresse.
 */

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";

$email = trim((string)($_GET["ea"] ?? ""));
$signatur = strtolower(trim((string)($_GET["s"] ?? "")));

$kontakt = "Bitte prüfen Sie, ob der Link vollständig in den Browser übernommen wurde. Sie können Ihre "
         . "Adresse auch <a href='newslettersperre.php'>über dieses Formular</a> sperren oder eine kurze E-Mail an "
         . "<a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a> schreiben.";

echo Funktion_Header("Vom Newsletter abmelden");

If (!Newsletterabmeldung_gueltig($email, $signatur))
   {
   http_response_code(400);
   Echo "<p class=\"error_p\">Der Abmeldelink ist unvollständig oder ungültig.</p><p>" . $kontakt . "</p></body></html>";
   die();
   }

If (($_SERVER["REQUEST_METHOD"] ?? "GET") !== "POST")
   {
   $ziel = "newsletterabmeldung.php?" . http_build_query(array("ea" => $email, "s" => $signatur), "", "&", PHP_QUERY_RFC3986);
   Echo "<p>Mit einem Klick auf „Abmelden“ erhält die E-Mail-Adresse <b>" . h($email) . "</b> künftig keine Newsletter des "
      . h($VER_mittel) . " mehr.</p>"
      . "<form action='" . h($ziel) . "' method='post'>"
      . "<input type='hidden' name='List-Unsubscribe' value='One-Click'>"
      . "<input type='submit' value='Abmelden'>"
      . "</form></body></html>";
   die();
   }

Conn();

// Frühere, noch nicht abgeholte Sperren derselben Adresse ersetzen; ein zweiter Klick schadet nicht.
db_abfrage("DELETE FROM Newslettersperre WHERE NLS_Email_Adresse = ? AND NLS_synchronisiert <> -1", array($email));
db_abfrage("INSERT INTO Newslettersperre (NLS_Email_Adresse, NLS_Datum, NLS_Zeit, NLS_IP) VALUES (?, CURDATE(), CURTIME(), '')", array($email));

Echo "<p><b>Sie sind abgemeldet.</b> Die E-Mail-Adresse <b>" . h($email) . "</b> erhält künftig keine Newsletter des "
   . h($VER_mittel) . " mehr. In seltenen Fällen kann noch ein bereits geplanter Newsletter ankommen.</p>"
   . "<p>Wenn Sie doch wieder Newsletter erhalten möchten oder Fragen haben, genügt eine E-Mail an "
   . "<a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>.</p>"
   . "</body></html>";

DisConn();

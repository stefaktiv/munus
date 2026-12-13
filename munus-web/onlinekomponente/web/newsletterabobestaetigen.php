<?PHP 

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";



//Übergebene Variablen übernehmen
$BC = $_GET['BC'] ?? "";


//Titel der HTML-Seite einfügen
$strTitel = "Newsletterabo bestätigen";

//Jetzt den Header zusammenstellen
echo Funktion_Header($strTitel);


//Jetzt noch die übergebene Variable prüfen
if (!preg_match('/^[A-Z0-9]{7,32}$/', (string)$BC)) {
    Echo "<p class=\"error_p\">Der übergebene Bestätigungscode ist entweder zu kurz oder zu lang. Bitte überprüfe den Link mit dem Text in der verschickten E-Mail. ";
    Echo ("Sollte das Problem dadurch nicht gelöst werden, so wende Dich bitte an den " . h($VER_mittel) . ".</p>");
    Echo "</p></body>";
    Echo "</html>";
    DIE();
}

//Datenbankverbindung aufbauen
Conn();

//*** Zusammenstellen der Änderung
$stmt = $Conn->prepare('UPDATE Newsletterabos SET NLA_bestaetigt=1 WHERE NLA_ZC=:BC AND NLA_bestaetigt=0');  
$Erg = $stmt->execute(array(':BC' => $BC));

//Prüfen ob die Durchführung erfolgreich war
if ($Erg==FALSE) {
    Echo ("<p class=\"error_p\">Datenbankfehler - bitte kontaktiere den " . h($VER_mittel) . ".</p>");
    Echo "</p></body>";
    Echo "</html>";
    DIE();
} else {
    if ($stmt->rowCount() > 0) {
        Echo "<p class=\"error_p\">Die Änderung der Newsletterabos wurde erfolgreich bestätigt.</p><br><br>";
        Echo "<p><b>Hinweis:</b> ";
        Echo ("Im Rahmen der Bürozeiten werden alle online neu eingetragenen Änderungswünsche durch Mitarbeiter des " . h($VER_mittel) . " ");
        Echo ("in die eigentliche Datenbank des " . h($VER_mittel) . " übertragen. Erst dann können die Änderungen für zukünftige Newsletterversendungen berücksichtigt werden. In Einzelfällen kann es zu ");
        Echo "Überschneidungen kommen - d.h. ggf. bekommst Du noch keinen Newsletter oder trotz Löschungswunsch dennoch einen weiteren Newsletter, weil die Änderung noch nicht in die Offline-Datenbank ";
        Echo "übertragen wurde.<br><br>";
        Echo "</p></body>";
        Echo "</html>";
        DIE();
    } else {
        Echo "<p class=\"error_p\">Es wurden keine Änderungen gespeichert - ggf. wurden die Änderungen bereits bestätigt. Eine erneute Bestätigung ist dann nicht notwendig.</p>";
        Echo "</p></body>";
        Echo "</html>";
        DIE();
    }   
}
?>

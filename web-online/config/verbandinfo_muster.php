<?php
/*****************************************************************************
 * Vorlage für config/verbandinfo.php - Einstellungen der Organisation
 *
 * Kopieren, in verbandinfo.php umbenennen und echte Werte eintragen.
 * verbandinfo.php steht in der .gitignore und darf nie ins Repository, weil sie
 * geheime Schlüssel und das SMTP-Passwort enthält.
 *****************************************************************************/

// --- Organisation ----------------------------------------------------------
$VER_ID          = 1;
$VER_lang        = "Musterjugendverband e.V.";
$VER_mittel      = "Musterjugendverband";
$VER_kurz        = "MJV";
$VER_Bezeichnung = "Muster";
$VER_Strasse     = "Musterstraße 7a";
$VER_PLZ         = "77777";
$VER_Ort         = "Musterstadt";
$VER_PLZ_Ort     = "77777 Musterstadt";
$VER_Telefon     = "(0777) 1234 5678";
$VER_Fax         = "";
$VER_Email           = "info@example.org";
$VER_Email_Kassierer = "kasse@example.org";

// --- Adressen der Onlinekomponente -----------------------------------------
$VER_Webseite              = "https://www.example.org";
$VER_Webseite_Anmeldung    = "https://anmeldung.example.org";   // Adresse dieses Verzeichnisses, ohne "/" am Ende
$VER_PersGmd_Link          = $VER_Webseite_Anmeldung . "/persgmdrueckmeldung.php?ha=";
$VER_NLS_Link              = $VER_Webseite_Anmeldung . "/newslettersperre.php";
$VER_Datenschutzerklaerung = "https://www.example.org/datenschutz";
$VER_Reisebedingungen      = "https://www.example.org/reisebedingungen";   // Teilnahme-/Reisebedingungen
$VER_Impressum             = "https://www.example.org/impressum";          // erscheint im Fuß jeder Seite; "" = kein Link
// Quelltext-Link im Fuß jeder Seite (AGPL-3.0). Wer Munus verändert und betreibt, trägt hier
// die Adresse seines eigenen, veränderten Quelltexts ein.
$VER_Quelltext             = "https://github.com/stefaktiv/munus";

// --- Datenschutz -----------------------------------------------------------
// Eigene Datenschutzerklärung: Adresse oben in $VER_Datenschutzerklaerung eintragen.
// Leer ("") = das Muster datenschutz.php dieser Onlinekomponente wird verlinkt; es nutzt die
// Angaben der Organisation und die folgenden Werte. Das Muster vor dem Einsatz prüfen und
// anpassen (keine Rechtsberatung; kirchliche Träger: ggf. DSG-EKD oder KDG).
$VER_Vertreter               = "Max Mustermann (1. Vorsitzender)";   // vertretungsberechtigt
$VER_Datenschutzbeauftragter = "";   // Name und Kontakt, falls bestellt
$VER_Aufsichtsbehoerde       = "";   // zuständige Aufsichtsbehörde mit Anschrift
$VER_Datenschutz_Zusatz      = "";   // eigene Ergänzungen (z. B. Hoster, weitere Zwecke)
$VER_Datenschutz_Stand       = "";   // z. B. "01.01.2027"

// Hinweis auf Pauschalreisen nach Richtlinie (EU) 2015/2302 im Anmeldeformular.
// Veranstalter = wer die Verantwortung trägt; Absicherung = wer die Insolvenzabsicherung hat.
// Leerer Veranstalter = Hinweis wird nicht angezeigt.
$VER_Pauschalreise_Veranstalter = "der Musterjugendverband e.V.";
$VER_Pauschalreise_Absicherung  = "der Musterjugendverband e.V.";

// --- Verhalten -------------------------------------------------------------
// Katalogschlüssel (Kat_Schluessel) für Aufgaben von Gemeindemitarbeitern, wie in der
// Access-Datenbank vergeben (Munus-Standard: 35 und 36). 0 = nicht eingerichtet: Aufgaben
// können dann nur als Freitext angegeben werden.
$VER_Kat_PGMA_Art      = 35;  // Art der Mitarbeit (z.B. ehrenamtlich, hauptamtlich)
$VER_Kat_PGMA_Funktion = 36;  // Funktion/Aufgabe (z.B. Jugendarbeit, Musik, Technik)

$VER_Religionsabfrage         = 1;   // 1 = Religion im Anmeldeformular abfragen
$VER_Format_Bestätigungsmails = 1;   // 1 = ausführliche Bestätigungsmails
$VER_Email_DNS_Pruefung       = true; // E-Mail-Adressen auf vorhandenen Mailserver (DNS) prüfen

// --- App „Munus Freizeitanmeldung“ (docs/app.md) ------------------------------
// Freizeitarten (Katalog 2, Kat_Wert), bei denen die App Notfallkontakt und
// Erziehungsberechtigte im Hinweisfeld mitschickt (Munus-Standard: 1000 = Freizeit).
$VER_App_Zusatzangaben_Arten = array(1000);
// true nur auf der EINEN zentralen Onlinekomponente, die die Verbandsliste für die
// App führt (verbandsliste.php, Upload aus der Zentraldatei über Access).
$VER_Verbandsliste_zentral = false;

// --- Sicherheit: Schlüssel für die signierten Aufrufe aus Access -------------
// 64 zufällige Zeichen, z.B. erzeugt mit: php -r "echo bin2hex(random_bytes(32));"
// Gilt für alle Schnittstellen. Denselben Wert in der Access-Datenbank eintragen:
// Datenbankmenü, Reiter Verband, Feld HMAC-Schlüssel (docs/zugang-hmac.md).
$VER_HMAC_Schluessel  = "HIER_ZUFAELLIGEN_SCHLUESSEL_EINTRAGEN";
$VER_HMAC_nur_HTTPS   = true;    // nur für lokale Tests auf false setzen

// Geheimer Wert für Prüfsummen in den Anmeldeformularen (ebenfalls zufällig, 64 Zeichen)
$VER_SHA_Salt = "HIER_ZWEITEN_ZUFAELLIGEN_WERT_EINTRAGEN";

// --- Mailversand (SMTP) ----------------------------------------------------
$VER_SMTP_Host       = "smtp.example.org";
$VER_SMTP_Port       = 587;           // 587 = STARTTLS, 465 = SSL/TLS
$VER_SMTP_Sicherheit = "tls";         // "tls" (STARTTLS) oder "ssl"
$VER_SMTP_Benutzer   = "anmeldung@example.org";
$VER_SMTP_Passwort   = "SMTP_PASSWORT";
$VER_SMTP_Absender   = "anmeldung@example.org";   // muss zum SMTP-Konto passen

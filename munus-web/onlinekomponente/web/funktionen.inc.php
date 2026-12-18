<?php
/*****************************************************************************
 * Gemeinsame Hilfsfunktionen der Onlinekomponente
 * (wird über init.inc.php eingebunden)
 *****************************************************************************/


// ---------------------------------------------------------------------------
// Allgemeines
// ---------------------------------------------------------------------------

/** true, wenn der Text Zeilenumbrüche enthält (Hinweis auf Missbrauch für Spam) */
function boolSpam($strText): bool
{
    return (bool)preg_match('/[\r\n]/', (string)$strText);
}

/** Entfernt Mail-Kopfzeilen und Zeilenumbrüche aus Eingaben, die in Mails einfließen */
function ohneHeader($strWert): string
{
    $wert = str_replace(array("\r", "\n", "\0"), " ", (string)$strWert);
    return preg_replace("/(content-type:|bcc:|cc:|to:|from:)/i", "", $wert);
}

/**
 * Zufälliger Code für Links (Gruppenanmeldung, Bestätigungen u.a.).
 * random_int nutzt den kryptografisch sicheren Zufallsgenerator des Systems.
 * Zeichenvorrat ohne verwechselbare Zeichen (kein I, O, 0).
 */
function Funktion_Zufallscode(int $intLaenge = 16): string
{
    $zeichen = "ABCDEFGHJKLMNPQRSTUVWXYZ123456789";
    $code = "";
    for ($i = 0; $i < $intLaenge; $i++) {
        $code .= $zeichen[random_int(0, strlen($zeichen) - 1)];
    }
    return $code;
}

/** Abkürzungen am Ende eines Straßennamens ausschreiben ("Hauptstr." -> "Hauptstraße") */
function Funktion_Straße_bereinigen($strasse, $context = null): string
{
    $strasse = trim((string)$strasse);
    $ersetzungen = array("str." => "straße", "Str." => "Straße", "str" => "straße", "Str" => "Straße",
                         "pl." => "platz", "Pl." => "Platz");
    foreach ($ersetzungen as $kurz => $lang) {
        if (substr($strasse, -strlen($kurz)) === $kurz) {
            $strasse = substr($strasse, 0, -strlen($kurz)) . $lang;
        }
    }
    return $strasse;
}

/** Kopf einer HTML-Seite */
/** Adresse des Stylesheets mit Änderungsdatum, damit Browser nach dem Hochladen die neue Fassung laden */
function Stylesheet_Adresse(): string
{
    $zeit = @filemtime(__DIR__ . "/style.css");
    return "style.css" . ($zeit ? "?v=" . $zeit : "");
}

function Funktion_Header($strTitel): string
{
    return "<!DOCTYPE html>\n"
         . "<html lang='de'>\n"
         . "<head>\n"
         . "<meta charset='UTF-8'>\n"
         . "<meta name='viewport' content='width=device-width, initial-scale=1'>\n"
         . "<title>" . h($strTitel) . "</title>\n"
         . "<link rel='stylesheet' type='text/css' href='" . Stylesheet_Adresse() . "'>\n"
         . "</head>\n"
         . "<body>\n"
         . "<span id='scrollIntoView'></span>\n";
}

/**
 * Fußzeile für alle Seiten: Impressum und Datenschutzerklärung des Betreibers sowie der
 * Hinweis auf den Quelltext (AGPL-3.0, Abschnitt 13: Wer eine veränderte Fassung betreibt,
 * trägt in $VER_Quelltext die Adresse seines eigenen Quelltexts ein).
 */
function Seitenfuss(): string
{
    global $VER_Impressum, $VER_Datenschutzerklaerung, $VER_Quelltext;
    $teile = array();
    if ($VER_Impressum !== "") {
        $teile[] = "<a href='" . h($VER_Impressum) . "' target='_blank' rel='noopener'>Impressum</a>";
    }
    $teile[] = "<a href='" . h($VER_Datenschutzerklaerung) . "' target='_blank' rel='noopener'>Datenschutz</a>";
    $munus = "Munus, freie Software (AGPL-3.0)";
    if ($VER_Quelltext !== "") {
        $munus .= ": <a href='" . h($VER_Quelltext) . "' target='_blank' rel='noopener'>Quelltext</a>";
    }
    $teile[] = $munus;
    return "<p class='fusszeile'>" . implode(" · ", $teile) . "</p>\n";
}

/**
 * Rückruf für ob_start (init.inc.php): setzt die Fußzeile vor das letzte </body> einer
 * HTML-Seite. Andere Ausgaben (XML, JSON, Dateien) bleiben unverändert.
 */
function Seitenfuss_einfuegen(string $ausgabe): string
{
    foreach (headers_list() as $kopf) {
        if (stripos($kopf, "Content-Type:") === 0 && stripos($kopf, "text/html") === false) {
            return $ausgabe;
        }
    }
    $pos = strripos($ausgabe, "</body>");
    if ($pos === false || stripos($ausgabe, "class='fusszeile'") !== false) {
        return $ausgabe;
    }
    return substr($ausgabe, 0, $pos) . Seitenfuss() . substr($ausgabe, $pos);
}

/**
 * Signatur des Abmeldelinks eines Newsletters (Abmeldung mit einem Klick). Munus bildet sie mit
 * demselben Schlüssel ($VER_HMAC_Schluessel); die feste Vorsilbe trennt sie von den Signaturen
 * der Schnittstelle.
 */
function Newsletterabmeldung_Signatur(string $email): string
{
    global $VER_HMAC_Schluessel;
    return hash_hmac("sha256", "newsletterabmeldung|" . mb_strtolower(trim($email)), (string)$VER_HMAC_Schluessel);
}

/** Passt die Signatur zur Mailadresse? (zeitkonstanter Vergleich) */
function Newsletterabmeldung_gueltig(string $email, string $signatur): bool
{
    return trim($email) !== "" && strlen($email) <= 255 && preg_match('/^[0-9a-f]{64}$/', $signatur) === 1
        && hash_equals(Newsletterabmeldung_Signatur($email), $signatur);
}

/**
 * Prüfsumme über Formularwerte, um Manipulationen zwischen den Formularschritten
 * zu erkennen (HMAC mit dem geheimen Wert $VER_SHA_Salt).
 */
function Funktion_SHA($str, $salt): string
{
    $str = str_replace(array(" ", "\t"), "", (string)$str);
    return hash_hmac("sha256", $str, (string)$salt);
}

/** Einzelne Rückmeldung an die Access-Datenbank als XML */
function Funktion_XML_Ausgabe_Einzelwert($strHauptknoten, $intRueckmeldung_Wert, $strRueckmeldung_Text, $intID = 0): string
{
    $knoten = preg_replace('/[^\p{L}\p{N}_]/u', '', (string)$strHauptknoten);
    return "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n"
         . "<" . $knoten . ">\n"
         . "\t<Rueckmeldung>" . XML_Text($intRueckmeldung_Wert) . "</Rueckmeldung>\n"
         . "\t<Rueckmeldung_Klartext>" . XML_Text($strRueckmeldung_Text) . "</Rueckmeldung_Klartext>\n"
         . "\t<Rueckmeldung_ID>" . XML_Text($intID) . "</Rueckmeldung_ID>\n"
         . "</" . $knoten . ">\n";
}

/** Klartext eines Katalogwertes (Kat_Schluessel = Art des Katalogs) */
function Funktion_Kat_Klartext($Conn, $Kat_Schluessel, $Kat_Wert): string
{
    $stmt = db_abfrage("SELECT Kat_Klartext FROM Katalogwerte WHERE Kat_Schluessel = ? AND Kat_Wert = ?",
                       array((int)$Kat_Schluessel, (int)$Kat_Wert));
    $klartext = $stmt->fetchColumn();
    return ($klartext === false) ? "" : (string)$klartext;
}

/** Alle Katalogwerte eines Schlüssels als Liste Wert => Klartext */
function Funktion_Katalog($Kat_Schluessel): array
{
    $liste = array();
    $stmt = db_abfrage("SELECT Kat_Wert, Kat_Klartext FROM Katalogwerte WHERE Kat_Schluessel = ? AND Kat_inaktuell = 0 ORDER BY Kat_Wert, Kat_Klartext",
                       array((int)$Kat_Schluessel));
    while ($zeile = $stmt->fetch()) {
        $liste[(int)$zeile['Kat_Wert']] = (string)$zeile['Kat_Klartext'];
    }
    return $liste;
}

/**
 * Anzahl der Datensätze, deren Spalte $strSpalte den Wert $wert hat.
 * (Ersetzt die frühere Fassung, die eine Bedingung als Text übernahm.)
 */
function Prod_DCount($Conn, $strSpalte, $strTabelle, $wert): int
{
    return db_anzahl((string)$strTabelle, db_name((string)$strSpalte) . " = ?", array($wert));
}

/** Ganzzahl aus einer Eingabe (leere oder ungültige Eingabe ergibt $standard) */
function Eingabe_Zahl($wert, int $standard = 0): int
{
    if (is_int($wert)) {
        return $wert;
    }
    $wert = trim((string)$wert);
    return preg_match('/^-?[0-9]{1,18}$/', $wert) ? (int)$wert : $standard;
}

/**
 * Dezimalzahl aus einer Eingabe (Betrag). Akzeptiert Komma oder Punkt als
 * Dezimalzeichen ("199,50", "199.50", "1.299,50"); leer/ungültig = $standard.
 */
function Eingabe_Dezimal($wert, float $standard = 0.0): float
{
    $wert = str_replace(array(" ", "\u{00A0}", "€"), "", trim((string)$wert));
    if (preg_match('/^-?[0-9]{1,3}(\.[0-9]{3})+(,[0-9]+)?$/', $wert)) {
        $wert = str_replace(array(".", ","), array("", "."), $wert);   // 1.299,50
    } elseif (preg_match('/^-?[0-9]{1,3}(,[0-9]{3})+(\.[0-9]+)?$/', $wert)) {
        $wert = str_replace(",", "", $wert);                           // 1,299.50
    } else {
        $wert = str_replace(",", ".", $wert);                          // 199,50
    }
    return is_numeric($wert) ? (float)$wert : $standard;
}

/** Datum aus einer Eingabe als JJJJ-MM-TT oder null (für leere/ungültige Eingaben) */
function Eingabe_Datum($wert): ?string
{
    $wert = trim((string)$wert);
    if (preg_match('/^(\d{4})-(\d{1,2})-(\d{1,2})/', $wert, $t) && checkdate((int)$t[2], (int)$t[3], (int)$t[1]) && (int)$t[1] > 1000) {
        return sprintf("%04d-%02d-%02d", $t[1], $t[2], $t[3]);
    }
    if (preg_match('/^(\d{1,2})\.(\d{1,2})\.(\d{4})/', $wert, $t) && checkdate((int)$t[2], (int)$t[1], (int)$t[3])) {
        return sprintf("%04d-%02d-%02d", $t[3], $t[2], $t[1]);
    }
    return null;
}

/** Datum mit Uhrzeit als JJJJ-MM-TT HH:MM:SS oder null; ohne Uhrzeit gilt 00:00:00 */
function Eingabe_Datumzeit($wert): ?string
{
    $datum = Eingabe_Datum($wert);
    if ($datum === null) {
        return null;
    }
    if (preg_match('/(\d{1,2}):(\d{2})(?::(\d{2}))?\s*$/', trim((string)$wert), $z) && (int)$z[1] < 24 && (int)$z[2] < 60) {
        return sprintf("%s %02d:%02d:%02d", $datum, $z[1], $z[2], $z[3] ?? 0);
    }
    return $datum . " 00:00:00";
}


// ---------------------------------------------------------------------------
// Prüfung von Formulareingaben
// Fehler werden in den globalen Variablen $fehlermeldung (HTML) und $fehler gesammelt.
// ---------------------------------------------------------------------------

/** Zeichen, die in Formularfeldern nicht erlaubt sind */
const MUNUS_VERBOTENE_ZEICHEN = "/[&=§!%?<>\\x00-\\x1F]/u";

function Pruefung_Fehler(string $text): void
{
    global $fehlermeldung, $fehler;
    $fehlermeldung .= "<p class=\"error_p\">" . $text . "</p>";
    $fehler = true;
}

/** Allgemeine Prüfung: Pflichtfeld und verbotene Sonderzeichen */
function Pruefung_Text($wert, bool $pflicht, string $feld): bool
{
    $wert = trim((string)$wert);
    if ($pflicht && $wert === "") {
        Pruefung_Fehler("Bitte " . h($feld) . " angeben.");
        return false;
    }
    if (preg_match(MUNUS_VERBOTENE_ZEICHEN, $wert)) {
        Pruefung_Fehler("Das Feld „" . h($feld) . "“ enthält ein nicht erlaubtes Sonderzeichen (&amp; = § ! % ? &lt; &gt;).");
        return false;
    }
    return true;
}

/** Prüfung: nur Ziffern */
function Pruefung_Ziffern($wert, bool $pflicht, string $feld): bool
{
    if (!Pruefung_Text($wert, $pflicht, $feld)) {
        return false;
    }
    $wert = trim((string)$wert);
    if ($wert !== "" && !preg_match('/^[0-9]+$/', $wert)) {
        Pruefung_Fehler("Das Feld „" . h($feld) . "“ darf nur Ziffern enthalten (eingegeben wurde: " . h($wert) . ").");
        return false;
    }
    return true;
}

function Funktion_Nachname_prüfen($nachname)          { Pruefung_Text($nachname, true, "den Nachnamen"); }
function Funktion_Vorname_prüfen($vorname)            { Pruefung_Text($vorname, true, "den Vornamen"); }
function Funktion_Geschlecht_prüfen($geschlecht)      { Pruefung_Text($geschlecht, true, "das Geschlecht"); }
function Funktion_Straße_prüfen($strasse)             { Pruefung_Text($strasse, true, "die Straße"); }
function Funktion_Straße_prüfen_GA($strasse)          { Pruefung_Text($strasse, false, "Straße"); }
function Funktion_Hausnummer_prüfen($hausnummer)      { Pruefung_Ziffern($hausnummer, true, "die Hausnummer"); }
function Funktion_Hausnummer_prüfen_GA($hausnummer)   { Pruefung_Ziffern($hausnummer, false, "Hausnummer"); }
function Funktion_Hausnummer_bis_prüfen($bis)         { Pruefung_Ziffern($bis, false, "Hausnummer bis"); }
function Funktion_Adresszusatz_prüfen($zusatz)        { Pruefung_Text($zusatz, false, "Adresszusatz"); }
function Funktion_Buchstabe_prüfen($buchstabe)        { Pruefung_Text($buchstabe, false, "Buchstabe der Hausnummer"); }
function Funktion_PLZ_prüfen($plz)                    { Pruefung_Text($plz, true, "die Postleitzahl"); }
function Funktion_PLZ_prüfen_GA($plz)                 { Pruefung_Text($plz, false, "Postleitzahl"); }
function Funktion_Ort_prüfen($ort)                    { Pruefung_Text($ort, true, "den Ort"); }
function Funktion_Ort_prüfen_GA($ort)                 { Pruefung_Text($ort, false, "Ort"); }
function Funktion_Hinweistext_prüfen($hinweis)        { Pruefung_Text($hinweis, false, "Hinweistext"); }
function Funktion_Optionsfeld_prüfen($Optionsfeld)    { Pruefung_Text($Optionsfeld, false, "Zusatztext"); }
function Funktion_Gruppe_prüfen($GL_Res_Titel)        { Pruefung_Text($GL_Res_Titel, false, "Gruppe"); }

function Funktion_Gruppe_prüfen_GA()
{
    Pruefung_Fehler("Bei einer Gruppenanmeldung muss im Feld „Gruppe“ der Name der Gruppe eingetragen sein.");
}

function Funktion_Geburtsjahr_prüfen($geburtsjahr)
{
    if (!Pruefung_Ziffern($geburtsjahr, true, "das Geburtsjahr")) {
        return;
    }
    $jahr = (int)$geburtsjahr;
    if ($jahr < (int)date("Y") - 120) {
        Pruefung_Fehler("Das eingegebene Geburtsjahr ist unplausibel (eingegeben wurde: " . h($geburtsjahr) . ").");
    } elseif ($jahr > (int)date("Y")) {
        Pruefung_Fehler("Das eingegebene Geburtsjahr liegt in der Zukunft (eingegeben wurde: " . h($geburtsjahr) . ").");
    }
}

/** Prüft Form und Erreichbarkeit (MX- oder A-Eintrag) einer E-Mail-Adresse */
function Pruefung_Emailadresse($email, bool $pflicht): void
{
    $email = trim((string)$email);
    if ($email === "") {
        if ($pflicht) {
            Pruefung_Fehler("Bitte eine E-Mail-Adresse angeben.");
        }
        return;
    }
    $teile  = explode("@", $email);
    $domain = (count($teile) === 2) ? $teile[1] : "";
    $domain_ascii = ($domain !== "" && function_exists("idn_to_ascii")) ? (idn_to_ascii($domain, IDNA_DEFAULT, INTL_IDNA_VARIANT_UTS46) ?: $domain) : $domain;
    $pruefadresse = $teile[0] . "@" . $domain_ascii;

    if (boolSpam($email) || filter_var($pruefadresse, FILTER_VALIDATE_EMAIL) === false) {
        Pruefung_Fehler("Die eingegebene E-Mail-Adresse ist ungültig (eingegeben wurde: " . h($email) . ").");
        return;
    }
    if (($GLOBALS["VER_Email_DNS_Pruefung"] ?? true) && !checkdnsrr($domain_ascii, "MX") && !checkdnsrr($domain_ascii, "A")) {
        Pruefung_Fehler("Für die E-Mail-Adresse wurde kein Mailserver gefunden. Bitte prüfe die Schreibweise (eingegeben wurde: " . h($email) . ").");
    }
}

function Funktion_Emailadresse_prüfen($email)    { Pruefung_Emailadresse($email, true); }
function Funktion_Emailadresse_prüfen_GA($email) { Pruefung_Emailadresse($email, false); }

/** Vorwahl und Rufnummer gemeinsam prüfen; $art z.B. "Telefonnummer" */
function Pruefung_Rufnummer($vorwahl, $rufnummer, string $art, string $landesvorwahl_variable): void
{
    $vorwahl   = trim((string)$vorwahl);
    $rufnummer = trim((string)$rufnummer);
    if ($vorwahl === "" && $rufnummer === "") {
        // ohne Nummer auch keine Landesvorwahl speichern
        $GLOBALS[$landesvorwahl_variable] = "";
        return;
    }
    if ($vorwahl === "") {
        Pruefung_Fehler("Es wurde eine " . h($art) . ", aber keine Vorwahl eingetragen.");
        return;
    }
    if ($rufnummer === "") {
        Pruefung_Fehler("Es wurde eine Vorwahl, aber keine " . h($art) . " eingetragen.");
        return;
    }
    Pruefung_Ziffern($vorwahl, true, "Vorwahl der " . $art);
    Pruefung_Ziffern($rufnummer, true, $art);
}

function Funktion_Rufnummer_prüfen($vorwahl, $rufnummer)         { Pruefung_Rufnummer($vorwahl, $rufnummer, "Telefonnummer", "landesvorwahl"); }
function Funktion_Handy_prüfen($handy_vorwahl, $handy_rufnummer) { Pruefung_Rufnummer($handy_vorwahl, $handy_rufnummer, "Handynummer", "handy_landesvorwahl"); }
function Funktion_Fax_prüfen($fax_vorwahl, $fax_rufnummer)       { Pruefung_Rufnummer($fax_vorwahl, $fax_rufnummer, "Faxnummer", "fax_landesvorwahl"); }



/*****************************************************************************
 * App und Mitarbeiteranmeldung (docs/app.md)
 *****************************************************************************/

/**
 * Wert aus dem Seitenaufruf: zuerst aus POST (Aufruf aus der App), sonst aus der
 * Adresse (GET, Aufruf über einen Link wie bisher). Listen werden ignoriert.
 */
function Aufrufwert(string $name): string
{
    $wert = $_POST[$name] ?? $_GET[$name] ?? "";
    return is_array($wert) ? "" : (string)$wert;
}

/** Code der Mitarbeiteranmeldung vereinheitlichen: Großbuchstaben, ohne Leer- und Trennzeichen */
function Mitarbeitercode_normalisieren($code): string
{
    if (is_array($code)) {
        return "";
    }
    $code = strtoupper(preg_replace('/[\s\-_.]/u', '', (string)$code));
    return preg_match('/^[A-Z0-9]{4,16}$/', $code) ? $code : "";
}

/**
 * Prüft den Code der Mitarbeiteranmeldung für eine Freizeit.
 * Rückgabe: "ok", "kein_code" (Freizeit hat keinen Code, Mitarbeiteranmeldung gesperrt),
 * "falsch" oder "gesperrt" (zu viele Fehlversuche von dieser Adresse).
 */
function Mitarbeitercode_pruefen($FZ_ID, $code): string
{
    $hinterlegt = (string)db_abfrage("SELECT FZ_online_MA_Code FROM Freizeiten WHERE FZ_ID = ?", array((int)$FZ_ID))->fetchColumn();
    if ($hinterlegt === "") {
        return "kein_code";
    }
    if (Fehlversuche_gesperrt("Mitarbeitercode")) {
        return "gesperrt";
    }
    $code = Mitarbeitercode_normalisieren($code);
    if ($code !== "" && hash_equals($hinterlegt, $code)) {
        return "ok";
    }
    if ($code !== "") {
        Fehlversuch_merken("Mitarbeitercode");
    }
    return "falsch";
}

const MUNUS_FEHLVERSUCHE_MAX      = 10;     // erlaubte Fehlversuche je Adresse ...
const MUNUS_FEHLVERSUCHE_ZEITRAUM = 3600;   // ... in diesem Zeitraum (Sekunden)

/** Schlüssel für die Fehlversuche: Prüfsumme der IP-Adresse (die Adresse selbst wird nicht gespeichert) */
function Fehlversuch_Schluessel(): string
{
    global $VER_SHA_Salt;
    return hash_hmac("sha256", (string)($_SERVER['REMOTE_ADDR'] ?? ""), (string)$VER_SHA_Salt);
}

function Fehlversuche_gesperrt(string $art, int $max = MUNUS_FEHLVERSUCHE_MAX): bool
{
    db_abfrage("DELETE FROM Fehlversuche WHERE FV_Zeit < ?", array(time() - MUNUS_FEHLVERSUCHE_ZEITRAUM));
    $anzahl = (int)db_abfrage("SELECT COUNT(*) FROM Fehlversuche WHERE FV_Art = ? AND FV_Schluessel = ?",
                              array($art, Fehlversuch_Schluessel()))->fetchColumn();
    return $anzahl >= $max;
}

function Fehlversuch_merken(string $art): void
{
    db_abfrage("INSERT INTO Fehlversuche (FV_Art, FV_Schluessel, FV_Zeit) VALUES (?, ?, ?)",
               array($art, Fehlversuch_Schluessel(), time()));
}

/** Mails aus öffentlichen Formularen je Absenderadresse und Zeitraum (Schutz gegen das Überfluten fremder Adressen) */
const MUNUS_MAILS_MAX = 30;

/**
 * Prüft die Mailbegrenzung und zählt den Versand mit. Rückgabe false: In diesem Zeitraum
 * wurden von dieser Adresse schon zu viele Mails ausgelöst, die Mail unterbleibt.
 */
function Mailversand_erlaubt(): bool
{
    if (Fehlversuche_gesperrt("Mailversand", MUNUS_MAILS_MAX)) {
        error_log("munus: Mailbegrenzung erreicht, Mail aus öffentlichem Formular nicht verschickt");
        return false;
    }
    Fehlversuch_merken("Mailversand");
    return true;
}

/** Hinweis für die Webseite, wenn die Mailbegrenzung erreicht ist */
function Mailbegrenzung_Hinweis(): string
{
    return "<p class=\"error_p\">Von Deinem Anschluss wurden in kurzer Zeit sehr viele Anfragen verschickt. "
         . "Bitte versuche es in einer Stunde noch einmal.</p></body></html>";
}

/** Öffentliche JSON-Ausgabe für die App (lesbar von jeder Herkunft, kurz zwischenspeicherbar) */
function JSON_Ausgabe(array $daten, int $status = 200): void
{
    http_response_code($status);
    header("Content-Type: application/json; charset=UTF-8");
    header("Access-Control-Allow-Origin: *");
    header("Cache-Control: public, max-age=300");
    header("X-Content-Type-Options: nosniff");
    echo json_encode($daten, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

/** Adresse prüfen: nur https://… (bei lokalen Tests auch http://) ohne Zugangsdaten, ohne "/" am Ende */
function Adresse_pruefen($url): string
{
    global $VER_HMAC_nur_HTTPS;
    $url = rtrim(trim(is_array($url) ? "" : (string)$url), "/");
    $teile = parse_url($url);
    if ($url === "" || $teile === false || empty($teile['host']) || isset($teile['user']) || isset($teile['pass'])
        || isset($teile['query']) || isset($teile['fragment'])) {
        return "";
    }
    $schema = strtolower((string)($teile['scheme'] ?? ""));
    if ($schema !== "https" && !($schema === "http" && $VER_HMAC_nur_HTTPS === false)) {
        return "";
    }
    return $url;
}

/**
 * Auswahl „Religion / Gemeinde“ im Anmeldeformular (leere Einträge = Trennlinie).
 * Der erste Eintrag ist die Vorauswahl. Die App erhält die Liste über freizeitliste.php.
 */
function Religionsliste(): array
{
    return array(
        "EFG - Evangelisch-Freikirchliche Gemeinde",
        "",
        "BFP - Freikirchliche Pfingstgemeinde",
        "EMK - Evangelisch-methodistische Gemeinde",
        "EL - Evangelisch-Lutherische Kirche",
        "FEG - Freie evangelische Gemeinde",
        "ICF - International Christian Fellowship",
        "LKG - Landeskirchliche Gemeinschaft",
        "RK - Römisch-katholische Kirche",
        "Andere Freikirche",
        "",
        "Andere Religion",
        "Hinduist",
        "Muslim",
        "Jude",
        "",
        "Ohne Religion",
    );
}

/**
 * Seite zur Eingabe des Codes der Mitarbeiteranmeldung. Alle übergebenen Werte
 * (Freizeit, Angaben zur Person) werden versteckt weitergereicht.
 */
function Mitarbeitercode_abfragen(string $FZ_Titel, bool $falsch): void
{
    $felder = array("fz", "sp", "qi", "ga", "gl", "PNN", "PVN", "PGT", "PGS", "PRL", "AST", "ANR", "ABS",
                    "AZS", "APL", "AOR", "EMA", "TVW", "TRN", "HVW", "HRN", "HIN");
    $html = Funktion_Header("Mitarbeiteranmeldung");
    $html .= "<h2>Mitarbeiteranmeldung: " . h($FZ_Titel) . "</h2>\n";
    if ($falsch) {
        $html .= "<p class=\"error_p\">Der Code ist nicht richtig. Bitte prüfe deine Eingabe.</p>\n";
    }
    $html .= "<p>Die Anmeldung als Mitarbeiter ist nur mit dem Code möglich, den du von der Freizeitleitung bekommen hast.</p>\n";
    $html .= "<form action='formular.php' method='post'>\n";
    foreach ($felder as $feld) {
        $wert = Aufrufwert($feld);
        if ($wert !== "") {
            $html .= "<input type='hidden' name='" . h($feld) . "' value='" . h($wert) . "'>\n";
        }
    }
    // Der Code hat höchstens 16 Zeichen: Feld und Schaltfläche nicht über die ganze Seitenbreite ziehen
    $html .= "<p><label>Code: <input type='text' name='mc' maxlength='20' size='12' autocomplete='off' autocapitalize='characters' autofocus"
           . " style='max-width:14em'></label></p>\n";
    $html .= "<p><input type='submit' value='Weiter' style='max-width:14em'></p>\n</form>\n</body></html>";
    echo $html;
}

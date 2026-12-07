<?php
/*****************************************************************************
 * Datenschutzerklärung der Onlinekomponente (Muster nach DSGVO)
 *
 * Die Seite beschreibt, was die Onlinekomponente von Munus tatsächlich verarbeitet.
 * Name, Anschrift und Kontakt des Verantwortlichen kommen aus config/verbandinfo.php
 * ($VER_lang, $VER_Strasse, $VER_PLZ_Ort, $VER_Email, $VER_Vertreter,
 * $VER_Datenschutzbeauftragter, $VER_Aufsichtsbehoerde, $VER_Datenschutz_Zusatz).
 *
 * WICHTIG für den Betreiber: Dies ist ein unverbindliches Muster, keine Rechtsberatung.
 * Vor dem Einsatz prüfen und anpassen, insbesondere:
 * - Hoster und weitere Dienstleister (Auftragsverarbeiter),
 * - Speicherfristen in der eigenen Verwaltung,
 * - kirchliche Träger: Statt der DSGVO gilt ggf. das Datenschutzgesetz der Kirche
 *   (z. B. DSG-EKD oder KDG) mit eigener Aufsichtsbehörde.
 * Wer eine eigene Datenschutzerklärung hat, trägt deren Adresse in
 * $VER_Datenschutzerklaerung ein; diese Seite wird dann nicht verlinkt.
 *****************************************************************************/

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";

$name     = h($VER_lang);
$kurz     = h($VER_mittel);
$mail     = "<a href='mailto:" . h($VER_Email) . "'>" . h($VER_Email) . "</a>";
$anschrift = $name . "<br>" . h($VER_Strasse) . "<br>" . h($VER_PLZ_Ort);
if ($VER_Telefon !== "") { $anschrift .= "<br>Telefon: " . h($VER_Telefon); }
$anschrift .= "<br>E-Mail: " . $mail;

$s  = Funktion_Header($VER_kurz . " - Datenschutzerklärung");
$s .= "<h2>Datenschutzerklärung</h2>\n";
$s .= "<p>Diese Erklärung informiert nach Art. 13 und 14 der Datenschutz-Grundverordnung (DSGVO) darüber, welche personenbezogenen Daten "
    . $kurz . " auf diesen Seiten (Anmeldungen, Newsletter, Rückmeldungen) verarbeitet, zu welchem Zweck und welche Rechte Sie haben.</p>\n";

// 1. Verantwortlicher
$s .= "<h3>1. Verantwortlicher</h3>\n<p>" . $anschrift . "</p>\n";
if ($VER_Vertreter !== "") {
    $s .= "<p>Vertreten durch: " . h($VER_Vertreter) . "</p>\n";
}
if ($VER_Datenschutzbeauftragter !== "") {
    $s .= "<p>Datenschutzbeauftragter: " . nl2br(h($VER_Datenschutzbeauftragter)) . "</p>\n";
}

// 2. Aufruf der Seiten
$s .= "<h3>2. Aufruf dieser Seiten</h3>\n"
    . "<p>Beim Aufruf dieser Seiten verarbeitet der Webserver technisch notwendige Angaben (IP-Adresse, Datum und Uhrzeit, aufgerufene Seite, "
    . "Browserkennung). Je nach Einstellung des Hosters werden sie in Protokolldateien gespeichert und nach kurzer Zeit gelöscht. "
    . "Sie dienen dem sicheren und störungsfreien Betrieb (Art. 6 Abs. 1 lit. f DSGVO).</p>\n"
    . "<p>Zum Schutz vor Missbrauch werden fehlgeschlagene Codeeingaben und ausgelöste E-Mails kurzzeitig gezählt. Dabei wird nicht die "
    . "IP-Adresse selbst gespeichert, sondern nur eine Prüfsumme davon; die Einträge werden nach spätestens einer Stunde gelöscht "
    . "(Art. 6 Abs. 1 lit. f DSGVO).</p>\n"
    . "<p>Diese Seiten setzen keine Cookies, binden keine Dienste Dritter ein (z. B. Schriften, Karten, Statistik) und werten Ihr "
    . "Nutzungsverhalten nicht aus.</p>\n";

// 3. Anmeldung zu Veranstaltungen
$s .= "<h3>3. Anmeldung zu Freizeiten und Veranstaltungen</h3>\n"
    . "<p>Für eine Anmeldung verarbeiten wir die Angaben aus dem Formular:</p>\n<ul>"
    . "<li>Name, Vorname, Geschlecht und Geburtsdatum,</li>"
    . "<li>Anschrift und E-Mail-Adresse,</li>"
    . "<li>Telefon-, Handy- und Faxnummer (freiwillig),</li>"
    . "<li>Gemeinde- bzw. Religionszugehörigkeit (freiwillig, sofern abgefragt),</li>"
    . "<li>gewählte Gruppe, Optionen und Hinweise,</li>"
    . "<li>Datum, Uhrzeit und Browserkennung der Anmeldung.</li></ul>\n"
    . "<p>Zweck ist die Durchführung der Veranstaltung: Platzvergabe, Bestätigung, Rechnung, Zahlungsabwicklung, Organisation vor Ort "
    . "und die Aufsicht über die Teilnehmer. Rechtsgrundlage ist Art. 6 Abs. 1 lit. b DSGVO (Vertrag bzw. Vertragsanbahnung). "
    . "Die freiwillige Angabe der Religions- oder Gemeindezugehörigkeit verarbeiten wir mit Ihrer Einwilligung "
    . "(Art. 9 Abs. 2 lit. a DSGVO).</p>\n"
    . "<p>Bestätigen Sie eine Anmeldung oder eine Teilnehmerbestätigung über einen Link aus einer E-Mail, speichern wir Datum, Uhrzeit "
    . "und IP-Adresse dieser Bestätigung als Nachweis (Art. 6 Abs. 1 lit. f DSGVO).</p>\n"
    . "<p>Angaben zur Gesundheit (z. B. Allergien, Medikamente, Schwimmfähigkeit), die wir vor einer Freizeit gesondert erfragen, "
    . "verarbeiten wir nur mit ausdrücklicher Einwilligung (Art. 9 Abs. 2 lit. a DSGVO), bei Minderjährigen der Erziehungsberechtigten. "
    . "Sie erhalten nur die Mitarbeiter der jeweiligen Freizeit, soweit sie sie für die Betreuung brauchen.</p>\n"
    . "<p>Ohne die Pflichtangaben (mit * markiert) ist eine Anmeldung nicht möglich.</p>\n";

// 4. Fotos
$s .= "<h3>4. Fotos und Videos</h3>\n"
    . "<p>Bilder von Teilnehmern veröffentlichen wir nur mit Einwilligung (Art. 6 Abs. 1 lit. a DSGVO). Sie können der Veröffentlichung "
    . "jederzeit mit Wirkung für die Zukunft widersprechen bzw. die Einwilligung widerrufen, z. B. per E-Mail an " . $mail . ".</p>\n";

// 5. Newsletter
$s .= "<h3>5. Newsletter</h3>\n"
    . "<p>Newsletter erhalten Sie nur, wenn Sie sie bestellt haben. Nach der Bestellung schicken wir eine E-Mail mit einem "
    . "Bestätigungslink; erst mit der Bestätigung beginnt der Versand (Double-Opt-in). Als Nachweis speichern wir E-Mail-Adresse, "
    . "gewählte Newsletter, Datum, Uhrzeit, IP-Adresse und Browserkennung der Bestellung. Rechtsgrundlage ist Ihre Einwilligung "
    . "(Art. 6 Abs. 1 lit. a DSGVO). Sie können Newsletter jederzeit über den Link in jedem Newsletter";
if ($VER_NLS_Link !== "") {
    $s .= ", über <a href='" . h($VER_NLS_Link) . "'>diese Seite</a>";
}
$s .= " oder per E-Mail an " . $mail . " abbestellen.</p>\n";

// 6. Gemeindemitarbeiter
$s .= "<h3>6. Mitarbeiter in Gemeinden</h3>\n"
    . "<p>Gemeinden melden uns ihre Mitarbeiter in der Kinder- und Jugendarbeit, damit wir sie informieren, beraten und zu "
    . "Veranstaltungen einladen können. Gespeichert werden Name, Kontaktdaten, Gemeinde und Aufgaben. Von Zeit zu Zeit bitten wir "
    . "per E-Mail um eine Prüfung der Angaben über einen persönlichen Link; dabei speichern wir Datum, Uhrzeit und IP-Adresse der "
    . "Rückmeldung. Rechtsgrundlage ist Art. 6 Abs. 1 lit. f DSGVO (Zusammenarbeit mit den Gemeinden), bei Angaben zur "
    . "Gemeindezugehörigkeit Art. 9 Abs. 2 lit. d DSGVO.</p>\n";

// 7. Empfänger
$s .= "<h3>7. Empfänger</h3>\n"
    . "<p>Die Daten werden auf dem Webserver unseres Hosters gespeichert, der sie in unserem Auftrag verarbeitet (Art. 28 DSGVO), "
    . "und in unsere Verwaltungsdatenbank übernommen. E-Mails versenden wir über unseren Mailserver. Eine Weitergabe an Dritte "
    . "erfolgt nur, soweit sie für die Veranstaltung nötig ist (z. B. Unterkunft, Versicherung) oder wir gesetzlich dazu verpflichtet "
    . "sind. Daten werden nicht verkauft und nicht in Länder außerhalb der EU bzw. des EWR übermittelt.</p>\n";

// 8. Speicherdauer
$s .= "<h3>8. Speicherdauer</h3>\n"
    . "<p>Diese Seiten sind nur ein Zwischenspeicher: Anmeldungen, Rückmeldungen und Newsletter-Änderungen werden in unsere "
    . "Verwaltungsdatenbank übernommen und danach hier gelöscht. Dort speichern wir die Daten so lange, wie sie für den jeweiligen "
    . "Zweck nötig sind. Buchungs- und Rechnungsdaten bewahren wir nach den steuerlichen Vorschriften bis zu zehn Jahre auf "
    . "(§ 147 Abgabenordnung). Newsletter-Daten löschen wir nach der Abbestellung; den Nachweis der Einwilligung bewahren wir "
    . "so lange auf, wie er rechtlich benötigt wird.</p>\n";

// 9. Rechte
$s .= "<h3>9. Ihre Rechte</h3>\n"
    . "<p>Sie haben das Recht auf Auskunft (Art. 15 DSGVO), Berichtigung (Art. 16), Löschung (Art. 17), Einschränkung der "
    . "Verarbeitung (Art. 18), Datenübertragbarkeit (Art. 20) und Widerspruch gegen Verarbeitungen auf Grundlage von "
    . "Art. 6 Abs. 1 lit. f DSGVO (Art. 21). Eine Einwilligung können Sie jederzeit mit Wirkung für die Zukunft widerrufen "
    . "(Art. 7 Abs. 3 DSGVO). Wenden Sie sich dazu an " . $mail . ".</p>\n"
    . "<p>Sie können sich außerdem bei einer Datenschutz-Aufsichtsbehörde beschweren (Art. 77 DSGVO)";
if ($VER_Aufsichtsbehoerde !== "") {
    $s .= ", zuständig ist: " . nl2br(h($VER_Aufsichtsbehoerde));
}
$s .= ".</p>\n"
    . "<p>Eine automatisierte Entscheidungsfindung einschließlich Profiling findet nicht statt.</p>\n";

// Eigene Ergänzungen des Betreibers
if ($VER_Datenschutz_Zusatz !== "") {
    $s .= "<h3>10. Weitere Hinweise</h3>\n<p>" . nl2br(h($VER_Datenschutz_Zusatz)) . "</p>\n";
}

if ($VER_Datenschutz_Stand !== "") {
    $s .= "<p>Stand: " . h($VER_Datenschutz_Stand) . "</p>\n";
}
$s .= "</body>\n</html>\n";

echo $s;

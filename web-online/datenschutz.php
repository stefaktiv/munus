<?PHP 

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";

//Kopfzeile der HTML-Datei ausgeben
Echo ("<HTML>");
Echo ("<HEAD>");
Echo ("<meta http-equiv='Content-Type' content='text/html; charset=UTF-8'>");
Echo (("<TITLE>" . h($VER_kurz) . " - Datenschutzerklärung</TITLE>"));
Echo ("<style type='text/css'>");
Echo ("body { background-color:#FFFFFF;");
Echo ("margin-left:10px; }");
Echo ("p,li,td  { font-size:80%;");
Echo ("           line-height:100%;");
Echo ("           font-family:Arial,sans-serif; }");
Echo ("</style>");
Echo ("</HEAD>");
Echo ("<BODY>");


Echo (("<p><b>Datenschutzerklärung des " . h($VER_mittel) . "</b></p>"));
Echo (("<p>Wir, der " . h($VER_lang) . ", " . h($VER_Strasse) . ", " . h($VER_PLZ_Ort) . " (nachfolgend " . h($VER_mittel) . " abgekürzt), nehmen den Schutz Ihrer persönlichen Daten sehr ernst und halten uns strikt an die Regeln der Datenschutzgesetze. Personenbezogene Daten werden auf dieser Webseite nur im technisch notwendigen Umfang erhoben. In keinem Fall werden die erhobenen Daten verkauft oder aus anderen Gründen an Dritte weitergegeben.</p>"));
Echo ("<p>Die nachfolgende Erklärung gibt Ihnen einen Überblick darüber, wie wir diesen Schutz gewährleisten und welche Art von Daten zu welchem Zweck erhoben werden.</p><br>");

Echo ("<p><b>1. Datenerhebung und Datenspeicherung bei <u>Onlineanmeldungen</u></b></p>");
Echo (("<p>Im Rahmen einer Anmeldung zu einer Maßnahme des " . h($VER_mittel) . ", werden folgende Daten des Teilnehmers erhoben und in der Datenbank des " . h($VER_mittel) . " gespeichert:"));
Echo ("<ul><li>Name, Vorname, Geburtsdatum und Geschlecht des Teilnehmers</li>");
Echo ("<li>Postanschrift des Teilnehmers</li>");
Echo ("<li>Emailadresse des Teilnehmers</li>");
Echo ("<li>Telefon-, Mobiltelefon- und Faxnummern (soweit angegeben)</li>");
Echo ("<li>Religions- bzw. Gemeindezugehörigkeit (soweit angegeben)</li>");
Echo ("<li>Datum und Uhrzeit der Anmeldung</li>");
Echo ("<li>Die IP-Nummer und die Browserbezeichnung, von der aus die Anmeldung abgeschickt wurde</li></ul>");

Echo ("<p>Weiterhin werden je nach Maßnahme u.a. folgende Verwaltungsangaben gespeichert:");
Echo ("<ul><li>Eingang der unterschriebenen Freizeitanmeldung</li>");
Echo ("<li>Hinweise zur Speicherung auf der Warteliste</li>");
Echo ("<li>Hinweise bei Ausnahmen bzgl. des Mindest- bzw. Höchstalters</li>");
Echo ("<li>Zahlungseingänge</li>");
Echo ("<li>Zahlungsverzug</li>");
Echo ("<li>Rabatte und Rabattgründe</li>");
Echo ("<li>Anmeldung mit einer bestimmten Gruppe oder Mannschaft (soweit zur Auswahl angeboten)</li>");
Echo ("<li>Ausgewählte Workshops oder Sonderoptionen (soweit zur Auswahl angeboten)</li>");
Echo (("<li>Angaben zu einer eventuellen Stornierung der Anmeldung oder Absage durch den " . h($VER_mittel) . "</li></ul>"));

Echo ("<p>Bei Freizeiten werden weiterhin mit dem sog. 'Freizeitpass' oder auf dem Anmeldeformular selbst die nachfolgenden Daten erhoben:");
Echo ("<ul><li>Name und Erreichbarkeit des Erziehungsberechtigten (bei minderjährigen Teilnehmern)</li>");
Echo ("<li>Die Information, ob der Teilnehmer Schwimmer oder Nichtschwimmer ist</li>");
Echo ("<li>Die Information, ob der Teilnehmer an Unternehmungen (Ausflüge, Wanderungen etc.) teilnehmen darf</li>");
Echo ("<li>Anschrift und Erreichbarkeit des Hausarztes des Teilnehmers</li>");
Echo ("<li>Die Information, bei welcher Krankenkasse der Teilnehmer versichert ist</li>");
Echo ("<li>Die Information, ob der Teilnehmer gegen Wundstarrkrampf und Zecken geimpft ist</li>");
Echo ("<li>Die Information, ob der Teilnehmer Vegetarier ist oder spezielle Lebensmittelunverträglichkeiten bestehen</li>");
Echo ("<li>Die Information, ob auf gesundheitliche Probleme Rücksicht genommen werden muss (Allergien, Behinderungen, Herzfehler) und ob der Teilnehmer Medikamente einnehmen muss</li></ul>");
Echo (("<p>Diese zusätzlich erhobenen Daten dienen zur Sicherheit und zum Schutz des Freizeitteilnehmers sowie der restlichen Teilnehmer. Auf besonderen Wunsch kann nach Rücksprache mit dem " . h($VER_mittel) . " eine Weitergabe der Informationen an die Freizeitmitarbeiter unterbleiben, soweit nachvollziehbare Gründe hierfür vorliegen.</p>"));

Echo ("<p>Eine Zusammenführung der erhobenen Daten mit anderen Datenquellen wird nicht vorgenommen. Die Daten werden im Rahmen der gesetzlichen Aufbewahrungsfristen gespeichert. Eine Löschung der kompletten Daten des Teilnehmers vor Ablauf der Speicherfristen ist nicht möglich, da im Fall einer Betriebsprüfung Geldeingänge auch nachträglich belegt werden müssen. Der Löschung steht aber nach § 20 BDSG die Sperrung der Daten gleich.</p><br>");


Echo ("<p><b>2. Datenerhebung und Datenspeicherung von <u>Gemeindemitarbeitern</u></b></p>");
Echo (("<p>Laut der Grundordnung des " . h($VER_mittel) . " stellen die Kinder- Jungschar-, Pfadfinder- und Jugendgruppen die Basis der Jugendarbeit des " . h($VER_mittel) . " dar. Die Mitarbeiter der Gemeindegruppen wählen alle 2 Jahre bei der Mitarbeiterkonferenz des " . h($VER_mittel) . " die Mitglieder sowie die Leiter der Abteilungen des " . h($VER_mittel) . ".</p>"));
Echo (("<p>Aus diesem Grund werden alle wahlberechtigten Gemeindemitarbeiter der einzelnen Gruppen erfasst und in der Datenbank des " . h($VER_mittel) . " gespeichert.</p>")); 
Echo ("<p>Im einzelnen werden folgende Daten erhoben und gespeichert:");
Echo ("<ul><li>Name, Vorname, Geburtsdatum und Geschlecht des Teilnehmers</li>");
Echo ("<li>Postanschrift des Teilnehmers</li>");
Echo ("<li>Emailadresse des Teilnehmers</li>");
Echo ("<li>Telefon-, Mobiltelefon- und Faxnummern (soweit angegeben)</li>");
Echo ("<li>Gemeinde und Konfession des Mitarbeiters</li>");
Echo ("<li>Angaben zur genauen Gemeindemitarbeit und Verwendung in der Gemeinde</li>");
Echo ("<li>Informationen zum Status der Person (Mitglied, Freundeskreis oder Dauergast)</li>");
Echo ("<li>Unterscheidung in haupt- und ehrenamtliche Mitarbeit</li>");
Echo ("<li>Angaben zu Beginn und Ende der Mitarbeit</li></ul>");
Echo (("<p>Eine Zusammenführung der erhobenen Daten mit anderen Datenquellen wird nicht vorgenommen. Eine Löschung der Mitarbeiterdaten ist aufgrund der Grundordnung des " . h($VER_mittel) . " nur in Ausnahmefällen möglich, da die Informationen über die dem Verband zugehörigen Gemeindegruppen u.U. auch dem Jugendring oder anderen staatlichen Stellen nachgewiesen werden müssen. Der Löschung steht aber nach § 20 BDSG die Sperrung der Daten gleich.</p>"));
Echo (("<p>Neben den Mitarbeitern der Kinder- Jungschar-, Pfadfinder- und Jugendgruppen werden durch den " . h($VER_mittel) . " als Teil des Erwachsenenverbandes auch Daten zu weiteren Mitarbeitern z.B. den Verantwortlichen der Gemeindebriefe o.ä. erhoben und gespeichert. Die Daten dieser Mitarbeiter können auf Wunsch gesperrt oder gelöscht werden.</p><br>"));


Echo ("<p><b>3. Newsletter</b></p>");
Echo (("<p>Teilnehmer unserer Maßnahmen erhalten von uns automatisch in unregelmäßigen Abständen Informationen über weitere Veranstaltungen, Freizeiten oder Schulungen des " . h($VER_mittel) . ". Die Emailadresse des Teilnehmers kann jederzeit für Newsletter gesperrt werden. Hierzu genügt ein formloses Email an <a href='mailto:"). h($VER_Email) . ("'>" . h($VER_Email) . "</a>.</p>"));
Echo (("<p>Gemeindemitarbeiter erhalten von uns automatisch in unregelmäßigen Abständen Informationen über die Arbeit des " . h($VER_mittel) . ". Weiterhin wird die Aktualität der Mitarbeiterdaten regelmäßig per E-Mail abgefragt. Die Emailadresse des Mitarbeiters kann jederzeit für diese Newsletter gesperrt werden. Hierzu genügt ein formloses Email an <a href='mailto:"). h($VER_Email) . ("'>" . h($VER_Email) . "</a>.</p><br>"));


Echo ("<p><b>4. Auskunftsrecht</b></p>");
Echo ("<p>Sie haben jederzeit das Recht auf Auskunft über die bezüglich Ihrer Person gespeicherten Daten, deren Herkunft und Empfänger sowie den Zweck der Speicherung.</p><br>");

Echo ("<p><b>5. Weitere Informationen</b></p>");
Echo ("<p>Ihr Vertrauen ist uns wichtig. Daher möchten wir Ihnen jederzeit Rede und Antwort bezüglich der Verarbeitung Ihrer personenbezogenen Daten stehen. Wenn Sie Fragen haben, die Ihnen diese Datenschutzerklärung nicht beantworten konnte oder wenn Sie zu einem Punkt vertiefte Informationen wünschen, wenden Sie sich bitte jederzeit an <a href='mailto:". h($VER_Email) . ("'>" . h($VER_Email) . "</a>.</p>"));

Echo ("<br><br><br><br><br><br></body>");
Echo ("</html>");

?>

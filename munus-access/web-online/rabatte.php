<?PHP 

header('Content-Type: text/html; charset=UTF-8');

require_once __DIR__ . "/init.inc.php";

//Kopfzeile der HTML-Datei ausgeben
Echo ("<HTML>");
Echo ("<HEAD>");
Echo ("<meta http-equiv='Content-Type' content='text/html; charset=UTF-8'>");
Echo (("<TITLE>" . h($VER_mittel) . " - Informationen zu Rabatten für Freizeiten, Schulungen und Events</TITLE>"));
Echo ("<style type='text/css'>");
Echo ("body { background-color:#FFFFFF;");
Echo ("margin-left:10px; }");
Echo ("p,li,td  { font-size:80%;");
Echo ("           line-height:100%;");
Echo ("           font-family:Arial,sans-serif; }");
Echo ("</style>");
Echo ("</HEAD>");
Echo ("<BODY><BR>");

Echo ("<p><b><u>Vorbemerkung:</u></b> ");
Echo (("<p>Der " . h($VER_mittel) . " möchte möglichst vielen Kindern, Jugendlichen und jungen Erwachsenen die Teilnahme an Freizeiten, Schulungen und Events ermöglichen. "));
Echo (("Die soziale Herkunft soll dabei nicht entscheidend darüber sein, ob ein Kind sich eine Freizeit, ein Event oder eine Schulung des " . h($VER_mittel) . " leisten kann. "));
Echo ("Daher gibt es die nachfolgend aufgezeigten Möglichkeiten zur Rabattgewährung. ");
Echo ("Wir wissen, dass insbesondere die Frage nach einem Rabatt aus finanziellen Gründen für viele Teilnehmer / Eltern sehr schwierig ist. ");
Echo (("Wir wollen aber Eltern und Teilnehmer ermutigen, uns offen und ehrlich anzusprechen. Beim " . h($VER_mittel) . " wird sich sicher ein Weg finden, wie die Teilnahme doch noch ermöglicht werden kann!</p>"));
Echo ("<p>Trotzdem sind die nachfolgenden Rabattregeln notwendig und auch möglichst klar und verständlich gehalten. ");
Echo (("Auch die Ressourcen des " . h($VER_mittel) . " sind begrenzt und jedem wird einleuchten, dass nicht unbegrenzt Rabatte verteilt werden können, wenn hierfür die nötigen Mittel gar nicht vorhanden sind. "));
Echo ("Jede Preisreduzierung wird sich entweder auf den Freizeitpreis aller Kinder niederschlagen oder muss mit Spenden gedeckt werden.</p><br>");

Echo ("<p><b><u>1. Geschwisterrabatt:</u></b></p>");
Echo ("<p>Wir gewähren allen Familien mit mehreren Kindern bei der Teilnahme von mindestens zwei Kindern an <b><u>Freizeiten</u></b> in <b><u>Deutschland</u></b> einen Rabatt von 10% auf die Teilnahmegebühren.</p>");
Echo ("<p>Der Geschwisterrabatt bezieht sich grundsätzlich auf den regulären Preis einer Freizeit. Eine Kombination von Frühbucherrabatt und Geschwisterrabatt ist nicht möglich. Der Verband übernimmt in diesem Fall automatisch den für Dich günstigeren Rabatt.</p>");
Echo ("<p>Bei Freizeiten <u>außerhalb Deutschlands</u> ist <b>kein Geschwisterrabatt</b> möglich, da die Kalkulation der Freizeiten meist keinerlei Spielraum für Preisnachlässe bieten. Im Gegensatz zu Freizeiten in Deutschland müssen fast alle Leistungen nämlich bei externen Anbietern gebucht und bezahlt werden. ");
Echo ("Auch bei <u>Events und Schulungen</u> ist <b>kein Geschwisterrabatt</b> möglich, da die Kalkulation hierfür in der Regel sehr knapp berechnet ist.</p>");
Echo ("<p>Ist ein Geschwisterrabatt möglich, so wird ein Ankreuzfeld im Onlineformular angezeigt. Dort ist natürlich nur ein Haken zu setzen, wenn die Voraussetzungen erfüllt sind. Im Hinweisfeld <b><u>muss</u></b> zusätzlich noch der Name des Geschwisterkindes vermerkt werden. ");
Echo (("Das automatisch erzeugte Mail des Anmeldeformulars enthält zwar noch den vollen Preis - in der einige Zeit später durch den " . h($VER_mittel) . " verschickten Teilnehmerbestätigung wird dann der reduzierte Preis angeführt.</p>"));
Echo ("<p>Nachträglich geltend gemachte Geschwisterrabatte können nur dann berücksichtigt werden, wenn die Teilnahme des zweiten Kindes bei der Anmeldung des ersten noch nicht feststand.</p>");
Echo (("<p><b>In allen anderen Fällen kann der Geschwisterrabatt nicht mehr vergeben werden, da die Kalkulation der Freizeiten möglichst frühzeitig mit festen Teilnehmerbeträgen erstellt werden soll! Ein selbstständiger Einbehalt des Rabattes durch die Teilnehmer ohne vorherige Genehmigung des " . h($VER_mittel) . " ist nicht möglich!</b></p>"));
Echo ("<p>Eine Bedürftigkeitsprüfung findet beim Geschwisterrabatt nicht statt. Nachdem die Zielrichtung aber die Entlastung von Familien mit mehreren Kindern ist, werden wohlhabende Eltern gebeten keinen Rabatt zu beantragen, selbst wenn sie mehrere Kinder haben. Letztlich tragen alle anderen Teilnehmer die Kosten für gewährte Rabatte mit.</p>");
Echo ("<p><b><u>Wichtig:</u></b> ");
Echo (("Es besteht keinerlei Rechtsanspruch, dass tatsächlich ein Rabatt gewährt wird. Es handelt sich um eine freiwillige Preisreduzierung durch den " . h($VER_mittel) . ". "));
Echo ("Lässt die Kalkulation der Freizeit keine Rabatte zu, so kann auch kein Geschwisterrabatt eingefordert werden.</p><br>");

Echo ("<p><b><u>2. Rabatte aus sozialen Gründen:</u></b></p>");
Echo ("<p>Wir gewähren Kindern aus Familien mit geringem Einkommen oder aus anderen sozialen Gründen Rabatte auf die Teilnehmergebühren von <b><u>Freizeiten, Events und Schulungen</b></u> in <b><u>Deutschland</b></u>. ");
Echo (("Die Höhe der Rabatte bemessen sich am Einzelfall und den finanziellen Möglichkeiten der jeweiligen Familie. Der Rabatt muss vor Beginn der Freizeit, des Events oder der Schulung beim " . h($VER_mittel) . " beantragt werden (telefonisch, persönlich oder per E-Mail). "));
Echo (("Eine kostenlose Teilnahme ist nur in extremen Ausnahme- und Härtefällen möglich - in der Regel erwartet der " . h($VER_mittel) . " zumindest einen kleinen Eigenbeitrag durch den Teilnehmer.</p>"));
Echo (("<p><b>Rabatte aus sozialen Gründen können nur durch einen Hauptamtlichen des " . h($VER_mittel) . ", den Leiter oder einen explizit von diesen hierzu berechtigten Mitarbeiter eingeräumt werden!</b> "));
Echo (("Zusagen anderer Mitarbeiter des " . h($VER_mittel) . " sind somit als gegenstandslos anzusehen!</b></p>"));
Echo (("<p>Es findet eine Bedürftigkeitsprüfung statt. Unter Umständen oder im Zweifelsfall kontaktiert der " . h($VER_mittel) . " hierfür die Ortsgemeinde des Antragstellers, soweit nicht vorab Verschwiegenheit vereinbart wurde. </p>"));
Echo (("<p>Soweit möglich, bittet der " . h($VER_mittel) . " die Ortsgemeinden um eine (vertrauliche) Unterstützung um die Kosten für den Rabatt nicht alleine schultern zu müssen.</p>"));
Echo ("<p><b><u>Wichtig:</u></b> ");
Echo (("Es besteht keinerlei Rechtsanspruch, dass tatsächlich ein Rabatt gewährt wird. Es handelt sich um eine freiwillige Preisreduzierung durch den " . h($VER_mittel) . ". "));
Echo ("Lässt die Kalkulation der Freizeit, Schulung oder des Events keine Rabatte zu, so kann auch kein Rabatt eingefordert werden.</p><br>");

Echo ("<p><b><u>3. Rabatt für Kinder von Mitarbeitern des Verbands:</u></b></p>");
Echo ("<p>Wir gewähren Kindern aus Familien unserer Abteilungsmitarbeiter nach Absprache und Möglichkeit einen Rabatt in Höhe bis zu 50 % der Teilnehmergebühren von Freizeiten, Events und Schulungen. ");
Echo ("Gleiches gilt auch für Kinder von Eltern, die als Freizeitmitarbeiter bei der gleichen Freizeit mitarbeiten.</p>");
Echo ("<p><b><u>Wichtig:</u></b> ");
Echo (("Es besteht keinerlei Rechtsanspruch, dass tatsächlich ein Rabatt gewährt wird. Es handelt sich um eine freiwillige Preisreduzierung durch den " . h($VER_mittel) . ".</p><br>"));




Echo ("<br><br><br><br><br><br></body>");
Echo ("</html>");

?>

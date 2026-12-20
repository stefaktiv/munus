<?php

namespace App\Briefe;

/**
 * Vorgegebene Texte der Schreiben in Du- und Sie-Form, nach Munus 1 (Prozedur
 * Prod_Bericht_Anmeldung_Listen). Die Verwaltung kann sie unter „Brieftexte“ anpassen.
 *
 * Platzhalter stehen in geschweiften Klammern (siehe Platzhalter::BESCHREIBUNG). Ein Platzhalter
 * für einen ganzen Absatz ({Zahlungstext} usw.) steht allein in einer Zeile; ist er leer,
 * entfällt der Absatz.
 */
final class Vorgaben
{
    public const MAILTEXT = [
        'du' => "{Anrede},\n\nim Anhang findest Du {Schreiben} zu Deiner Anmeldung {zur Freizeit} (Anmeldung {Anmeldenummer}).\n\n{Empfangsbestätigung}\n\nViele Grüße\n{Benutzer}",
        'sie' => "{Anrede},\n\nim Anhang finden Sie {Schreiben} zu Ihrer Anmeldung {zur Freizeit} (Anmeldung {Anmeldenummer}).\n\n{Empfangsbestätigung}\n\nMit freundlichen Grüßen\n{Benutzer}",
    ];

    /** Mailtext der Schreiben an eine Person (ohne Anmeldung) */
    public const MAILTEXT_PERSON = [
        'du' => "{Anrede},\n\nim Anhang findest Du {Schreiben}.\n\nViele Grüße\n{Benutzer}",
        'sie' => "{Anrede},\n\nim Anhang finden Sie {Schreiben}.\n\nMit freundlichen Grüßen\n{Benutzer}",
    ];

    /** Eigener Mailtext einzelner Schreiben: Schlüssel => [Du-Form, Sie-Form] */
    public const EIGENER_MAILTEXT = [
        Schreiben::LINK_MAHNEN => [
            "{Anrede},\n\nam {Bestätigungsdatum} haben wir Dir die Anmeldebestätigung {zur Freizeit} geschickt (Anmeldung {Anmeldenummer}). Leider wissen wir noch nicht, ob sie bei Dir angekommen ist.\n\n{Empfangsbestätigung}\n\nIm Anhang findest Du {Schreiben}. Falls Du den Empfang inzwischen bestätigt hast, betrachte diese Mail bitte als gegenstandslos.\n\nViele Grüße\n{Benutzer}",
            "{Anrede},\n\nam {Bestätigungsdatum} haben wir Ihnen die Anmeldebestätigung {zur Freizeit} geschickt (Anmeldung {Anmeldenummer}). Leider wissen wir noch nicht, ob sie bei Ihnen angekommen ist.\n\n{Empfangsbestätigung}\n\nIm Anhang finden Sie {Schreiben}. Falls Sie den Empfang inzwischen bestätigt haben, betrachten Sie diese Mail bitte als gegenstandslos.\n\nMit freundlichen Grüßen\n{Benutzer}",
        ],
    ];

    /** @return array{betreff: string, text: string, mailtext: string} */
    public static function fuer(string $schluessel, string $anrede): array
    {
        $anrede = $anrede === 'sie' ? 'sie' : 'du';
        [$betreff, $du, $sie] = self::TEXTE[$schluessel] ?? self::TEXTE[Schreiben::ANMELDUNG];
        $mailtext = isset(self::EIGENER_MAILTEXT[$schluessel]) ? self::EIGENER_MAILTEXT[$schluessel][$anrede === 'sie' ? 1 : 0]
            : (isset(Schreiben::PERSONENSCHREIBEN[$schluessel]) ? self::MAILTEXT_PERSON[$anrede] : self::MAILTEXT[$anrede]);

        return ['betreff' => $betreff, 'text' => $anrede === 'sie' ? $sie : $du, 'mailtext' => $mailtext];
    }

    /** Schlüssel => [Betreff, Text in Du-Form, Text in Sie-Form] */
    private const TEXTE = [
        Schreiben::SCHRIFTLICH => [
            'Schriftliche Anmeldung {zur Freizeit} in {Ort} (Anmeldung {Anmeldenummer})',
            "für Deine Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} brauchen wir noch Deine Unterschrift. Das Formular liegt diesem Schreiben bei.\n\nBitte füll es aus, unterschreib es und schick es uns bis zum {Frist} zurück. Es reicht auch ein Foto oder ein Scan per Mail. Danach erhältst Du von uns die Anmeldebestätigung.\n\nViele Grüße",
            "für Ihre Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} brauchen wir noch Ihre Unterschrift. Das Formular liegt diesem Schreiben bei.\n\nBitte füllen Sie es aus, unterschreiben Sie es und schicken Sie es uns bis zum {Frist} zurück. Es reicht auch ein Foto oder ein Scan per Mail. Danach erhalten Sie von uns die Anmeldebestätigung.\n\nMit freundlichen Grüßen",
        ],
        Schreiben::LINK_MAHNEN => [
            'Erinnerung: Empfang der Anmeldebestätigung {zur Freizeit} (Anmeldung {Anmeldenummer})',
            "am {Bestätigungsdatum} haben wir Dir die Anmeldebestätigung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} per Mail geschickt. Leider hast Du den Empfang bisher nicht über den Link in der Mail bestätigt.\n\nBitte bestätige kurz den Empfang. Den Link findest Du in der Mail zu diesem Schreiben. Wenn Du keine Mail von uns bekommen hast, schau bitte auch im Spamordner nach oder melde Dich bei uns.\n\nViele Grüße",
            "am {Bestätigungsdatum} haben wir Ihnen die Anmeldebestätigung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} per Mail geschickt. Leider haben Sie den Empfang bisher nicht über den Link in der Mail bestätigt.\n\nBitte bestätigen Sie kurz den Empfang. Den Link finden Sie in der Mail zu diesem Schreiben. Wenn Sie keine Mail von uns bekommen haben, schauen Sie bitte auch im Spamordner nach oder melden Sie sich bei uns.\n\nMit freundlichen Grüßen",
        ],
        Schreiben::UEBERSICHT => [
            'Übersicht der Anmeldung {Anmeldenummer} {zur Freizeit}',
            "hier sind alle Angaben zu Deiner Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort}:\n\n{Anmeldeübersicht}\n\nBitte prüfe die Angaben. Wenn etwas nicht stimmt, melde Dich gerne bei uns.\n\nViele Grüße",
            "hier sind alle Angaben zu Ihrer Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort}:\n\n{Anmeldeübersicht}\n\nBitte prüfen Sie die Angaben. Wenn etwas nicht stimmt, melden Sie sich gerne bei uns.\n\nMit freundlichen Grüßen",
        ],
        Schreiben::ANMELDUNG => [
            'Anmeldebestätigung {zur Freizeit} in {Ort} (Anmeldung {Anmeldenummer})',
            "wir haben am {Anmeldedatum}{durch Gruppenleiter} Deine Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} erhalten. Schön, dass Du dabei bist! Mit dieser Bestätigung ist Deine Anmeldung gültig.\n\n{Elternbestätigung}\n\n{Zahlungstext}\n\nWir freuen uns auf Dich!\n\nViele Grüße",
            "wir haben am {Anmeldedatum}{durch Gruppenleiter} Ihre Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} erhalten. Mit dieser Bestätigung ist Ihre Anmeldung gültig.\n\n{Elternbestätigung}\n\n{Zahlungstext}\n\nWir freuen uns auf Sie!\n\nMit freundlichen Grüßen",
        ],
        Schreiben::WARTELISTE => [
            'Warteliste {zur Freizeit} in {Ort} (Anmeldung {Anmeldenummer})',
            "wir haben am {Anmeldedatum} Deine Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} erhalten.\n\nLeider ist die Freizeit schon voll. Wir haben Dich deshalb auf die Warteliste gesetzt. {Wartelistenplatz} Sobald ein Platz frei wird, melden wir uns bei Dir.\n\nVielleicht haben wir noch andere Angebote für Deine Altersgruppe. Wenn Du Interesse hast, schreib uns einfach, dann sagen wir Dir, wo noch Plätze frei sind.\n\nEs tut uns leid, dass wir Dir keine bessere Nachricht schicken können.\n\nViele Grüße",
            "wir haben am {Anmeldedatum} Ihre Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} erhalten.\n\nLeider ist die Freizeit schon voll. Wir haben Sie deshalb auf die Warteliste gesetzt. {Wartelistenplatz} Sobald ein Platz frei wird, melden wir uns bei Ihnen.\n\nVielleicht haben wir noch andere passende Angebote. Wenn Sie Interesse haben, schreiben Sie uns einfach, dann sagen wir Ihnen, wo noch Plätze frei sind.\n\nEs tut uns leid, dass wir Ihnen keine bessere Nachricht schicken können.\n\nMit freundlichen Grüßen",
        ],
        Schreiben::MITARBEITER => [
            'Mitarbeit {zur Freizeit} in {Ort} (Anmeldung {Anmeldenummer})',
            "vielen Dank, dass Du {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} als Mitarbeiter mitkommst! Deine Anmeldung vom {Anmeldedatum} haben wir erhalten.\n\n{Elternbestätigung}\n\n{Zahlungstext}\n\nWir freuen uns auf die Zusammenarbeit mit Dir!\n\nViele Grüße",
            "vielen Dank, dass Sie {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} als Mitarbeiter mitkommen! Ihre Anmeldung vom {Anmeldedatum} haben wir erhalten.\n\n{Elternbestätigung}\n\n{Zahlungstext}\n\nWir freuen uns auf die Zusammenarbeit mit Ihnen!\n\nMit freundlichen Grüßen",
        ],
        Schreiben::ELTERN_ANFORDERN => [
            'Elternbestätigung für die Anmeldung {Anmeldenummer} {zur Freizeit}',
            "Du hast Dich am {Anmeldedatum}{durch Gruppenleiter} {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} angemeldet. Schön, dass Du dabei bist!\n\nDa Du zu Beginn der Freizeit noch nicht volljährig bist, brauchen wir eine Einverständniserklärung, die Deine Eltern oder Erziehungsberechtigten unterschrieben haben. Ohne sie ist Deine Anmeldung leider noch nicht vollständig. Das Formular liegt diesem Schreiben bei.\n\n{Rückgabe}\n\nViele Grüße",
            "Sie haben sich am {Anmeldedatum}{durch Gruppenleiter} {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} angemeldet.\n\nDa Sie zu Beginn der Freizeit noch nicht volljährig sind, brauchen wir eine Einverständniserklärung, die Ihre Eltern oder Erziehungsberechtigten unterschrieben haben. Ohne sie ist Ihre Anmeldung leider noch nicht vollständig. Das Formular liegt diesem Schreiben bei.\n\n{Rückgabe}\n\nMit freundlichen Grüßen",
        ],
        Schreiben::ELTERN_MAHNEN => [
            'Erinnerung: Elternbestätigung für die Anmeldung {Anmeldenummer} {zur Freizeit}',
            "Du hast Dich {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} angemeldet. Leider fehlt uns noch die Einverständniserklärung Deiner Eltern oder Erziehungsberechtigten{angefordert am}.\n\nOhne die unterschriebene Erklärung ist Deine Anmeldung nicht abgeschlossen, und wir behalten uns vor, den Platz anderweitig zu vergeben. Das Formular liegt diesem Schreiben noch einmal bei.\n\n{Rückgabe}\n\nViele Grüße",
            "Sie haben sich {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} angemeldet. Leider fehlt uns noch die Einverständniserklärung Ihrer Eltern oder Erziehungsberechtigten{angefordert am}.\n\nOhne die unterschriebene Erklärung ist Ihre Anmeldung nicht abgeschlossen, und wir behalten uns vor, den Platz anderweitig zu vergeben. Das Formular liegt diesem Schreiben noch einmal bei.\n\n{Rückgabe}\n\nMit freundlichen Grüßen",
        ],
        Schreiben::ANZAHLUNG => [
            'Offene Anzahlung für die Anmeldung {Anmeldenummer} {zur Freizeit}',
            "Du hast Dich am {Anmeldedatum} {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} angemeldet. Bei uns ist die Anzahlung von {Anzahlung} noch nicht eingegangen.\n\nBitte überweise die Anzahlung bis zum {Frist} unter Angabe des Verwendungszwecks „{Verwendungszweck}“. Andernfalls behalten wir uns vor, den Platz anderweitig zu vergeben. Den restlichen Betrag überweist Du bitte bis spätestens {Zahlungsziel}.\n\nFalls sich Deine Zahlung mit diesem Schreiben überschnitten hat, betrachte es bitte als gegenstandslos.\n\nViele Grüße",
            "Sie haben sich am {Anmeldedatum} {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} angemeldet. Bei uns ist die Anzahlung von {Anzahlung} noch nicht eingegangen.\n\nBitte überweisen Sie die Anzahlung bis zum {Frist} unter Angabe des Verwendungszwecks „{Verwendungszweck}“. Andernfalls behalten wir uns vor, den Platz anderweitig zu vergeben. Den restlichen Betrag überweisen Sie bitte bis spätestens {Zahlungsziel}.\n\nFalls sich Ihre Zahlung mit diesem Schreiben überschnitten hat, betrachten Sie es bitte als gegenstandslos.\n\nMit freundlichen Grüßen",
        ],
        Schreiben::ZAHLUNG => [
            'Zahlung für die Anmeldung {Anmeldenummer} {zur Freizeit}',
            "Du hast Dich am {Anmeldedatum} {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} angemeldet. Der Beginn rückt näher, und bei uns sind noch {Betrag} offen.\n\n{Zahlungstext}\n\nFalls sich Deine Zahlung mit diesem Schreiben überschnitten hat, betrachte es bitte als gegenstandslos.\n\nViele Grüße",
            "Sie haben sich am {Anmeldedatum} {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} angemeldet. Der Beginn rückt näher, und bei uns sind noch {Betrag} offen.\n\n{Zahlungstext}\n\nFalls sich Ihre Zahlung mit diesem Schreiben überschnitten hat, betrachten Sie es bitte als gegenstandslos.\n\nMit freundlichen Grüßen",
        ],
        Schreiben::ERINNERUNG => [
            'Zahlungserinnerung für die Anmeldung {Anmeldenummer} {zur Freizeit}',
            "zu Deiner Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} ist bei uns noch ein Betrag von {Betrag} offen. Sicher ist die Zahlung nur in Vergessenheit geraten.\n\nBitte überweise den Betrag bis zum {Frist} unter Angabe des Verwendungszwecks „{Verwendungszweck}“.\n\nFalls sich Deine Zahlung mit diesem Schreiben überschnitten hat, betrachte es bitte als gegenstandslos.\n\nViele Grüße",
            "zu Ihrer Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} ist bei uns noch ein Betrag von {Betrag} offen. Sicher ist die Zahlung nur in Vergessenheit geraten.\n\nBitte überweisen Sie den Betrag bis zum {Frist} unter Angabe des Verwendungszwecks „{Verwendungszweck}“.\n\nFalls sich Ihre Zahlung mit diesem Schreiben überschnitten hat, betrachten Sie es bitte als gegenstandslos.\n\nMit freundlichen Grüßen",
        ],
        Schreiben::MAHNUNG => [
            'Mahnung für die Anmeldung {Anmeldenummer} {zur Freizeit}',
            "zu Deiner Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} haben wir Dich {erinnert am} an die Zahlung erinnert. Leider ist bei uns bisher nicht der ganze Betrag eingegangen; offen sind noch {Betrag}.\n\nBitte überweise den Betrag bis spätestens {Frist} unter Angabe des Verwendungszwecks „{Verwendungszweck}“. Geht die Zahlung bis dahin nicht ein, behalten wir uns vor, Deine Anmeldung zu stornieren. Dabei können Stornokosten nach unseren Teilnahmebedingungen anfallen.\n\nWenn es ein Problem mit der Zahlung gibt, melde Dich bitte bei uns. Gemeinsam finden wir sicher eine Lösung.\n\nFalls sich Deine Zahlung mit diesem Schreiben überschnitten hat, betrachte es bitte als gegenstandslos.\n\nViele Grüße",
            "zu Ihrer Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} haben wir Sie {erinnert am} an die Zahlung erinnert. Leider ist bei uns bisher nicht der ganze Betrag eingegangen; offen sind noch {Betrag}.\n\nBitte überweisen Sie den Betrag bis spätestens {Frist} unter Angabe des Verwendungszwecks „{Verwendungszweck}“. Geht die Zahlung bis dahin nicht ein, behalten wir uns vor, Ihre Anmeldung zu stornieren. Dabei können Stornokosten nach unseren Teilnahmebedingungen anfallen.\n\nWenn es ein Problem mit der Zahlung gibt, melden Sie sich bitte bei uns. Gemeinsam finden wir sicher eine Lösung.\n\nFalls sich Ihre Zahlung mit diesem Schreiben überschnitten hat, betrachten Sie es bitte als gegenstandslos.\n\nMit freundlichen Grüßen",
        ],
        Schreiben::FREIZEITTICKET => [
            'Freizeitticket {zur Freizeit} in {Ort} (Anmeldung {Anmeldenummer})',
            "hier ist Dein Freizeitticket {zur Freizeit} vom {Beginn} bis {Ende} in {Ort}. Bitte bring es zur Abfahrt mit, ausgedruckt oder auf dem Handy.\n\n{Freizeitticket}\n\nWir freuen uns auf Dich!\n\nViele Grüße",
            "hier ist Ihr Freizeitticket {zur Freizeit} vom {Beginn} bis {Ende} in {Ort}. Bitte bringen Sie es zur Abfahrt mit, ausgedruckt oder auf dem Handy.\n\n{Freizeitticket}\n\nWir freuen uns auf Sie!\n\nMit freundlichen Grüßen",
        ],
        Schreiben::STORNIERUNG => [
            'Stornierungsbestätigung {zur Freizeit} in {Ort} (Anmeldung {Anmeldenummer})',
            "wir haben Deine Abmeldung vom {Stornodatum} {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} erhalten und bestätigen hiermit die Stornierung Deiner Anmeldung vom {Anmeldedatum}.\n\n{Stornotext}\n\nSchade, dass Du nicht dabei sein kannst. Vielleicht klappt es ja beim nächsten Mal!\n\nViele Grüße",
            "wir haben Ihre Abmeldung vom {Stornodatum} {zur Freizeit} vom {Beginn} bis {Ende} in {Ort} erhalten und bestätigen hiermit die Stornierung Ihrer Anmeldung vom {Anmeldedatum}.\n\n{Stornotext}\n\nSchade, dass Sie nicht dabei sein können. Vielleicht klappt es ja beim nächsten Mal!\n\nMit freundlichen Grüßen",
        ],
        Schreiben::ZAHLUNGEN => [
            'Übersicht der Zahlungen für die Anmeldung {Anmeldenummer} {zur Freizeit}',
            "hier ist die Übersicht der Beträge und Zahlungen zu Deiner Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort}:\n\n{Zahlungsübersicht}\n\nWenn Du Fragen dazu hast, melde Dich gerne bei uns.\n\nViele Grüße",
            "hier ist die Übersicht der Beträge und Zahlungen zu Ihrer Anmeldung {zur Freizeit} vom {Beginn} bis {Ende} in {Ort}:\n\n{Zahlungsübersicht}\n\nWenn Sie Fragen dazu haben, melden Sie sich gerne bei uns.\n\nMit freundlichen Grüßen",
        ],
        Schreiben::AUSSONDERUNG => [
            'Deine Daten beim {Verband}',
            "wir nehmen den Datenschutz sehr ernst. Deshalb prüfen wir regelmäßig, ob in unserer Datenbank noch Personen gespeichert sind, mit denen wir schon seit vielen Jahren keinen Kontakt mehr haben. Wir möchten niemanden unnötig speichern, der vielleicht gar keinen Kontakt mehr zu uns halten möchte.\n\nAus diesem Grund haben wir auch Deine Daten zur Löschung vorgemerkt, denn seit Langem ist keine Aktivität (z. B. eine Anmeldung zu einer Freizeit oder eine Mitarbeit) mehr verzeichnet. Wenn wir Deine Daten löschen sollen, musst Du nichts weiter tun: Nach dem {Frist} löschen wir alle Daten von Dir.\n\nNoch mehr würden wir uns freuen, wenn Du uns mitteilst, dass Du weiter Informationen von uns erhalten möchtest und wir Deine Daten weiter speichern dürfen. Dann genügt eine kurze Mail oder ein Anruf. Natürlich kannst Du auch danach jederzeit verlangen, dass wir Deine Daten löschen.\n\nViele Grüße",
            "wir nehmen den Datenschutz sehr ernst. Deshalb prüfen wir regelmäßig, ob in unserer Datenbank noch Personen gespeichert sind, mit denen wir schon seit vielen Jahren keinen Kontakt mehr haben. Wir möchten niemanden unnötig speichern, der vielleicht gar keinen Kontakt mehr zu uns halten möchte.\n\nAus diesem Grund haben wir auch Ihre Daten zur Löschung vorgemerkt, denn seit Langem ist keine Aktivität (z. B. eine Anmeldung zu einer Freizeit oder eine Mitarbeit) mehr verzeichnet. Wenn wir Ihre Daten löschen sollen, müssen Sie nichts weiter tun: Nach dem {Frist} löschen wir alle Daten von Ihnen.\n\nNoch mehr würden wir uns freuen, wenn Sie uns mitteilen, dass Sie weiter Informationen von uns erhalten möchten und wir Ihre Daten weiter speichern dürfen. Dann genügt eine kurze Mail oder ein Anruf. Natürlich können Sie auch danach jederzeit verlangen, dass wir Ihre Daten löschen.\n\nMit freundlichen Grüßen",
        ],
        Schreiben::AUSKUNFT => [
            'Auskunft über Deine gespeicherten Daten',
            "wir nehmen den Datenschutz sehr ernst und haben Dir wie gewünscht eine Auskunft über die Daten erstellt, die wir zu Dir gespeichert haben (Art. 15 DSGVO).\n\nAuf den folgenden Seiten findest Du alle Angaben in übersichtlicher Form. Auf Wunsch erhältst Du die Daten zusätzlich als CSV-Dateien, die sich in andere Programme übernehmen lassen (Art. 20 DSGVO).\n\nUnsere Datenbank wird regelmäßig gesichert. Die verschlüsselten Sicherungen werden nach Ablauf ihrer Aufbewahrungszeit automatisch gelöscht.\n\nWenn Du Fragen hast oder Angaben berichtigen oder löschen lassen möchtest, melde Dich gerne bei uns.\n\nViele Grüße",
            "wir nehmen den Datenschutz sehr ernst und haben Ihnen wie gewünscht eine Auskunft über die Daten erstellt, die wir zu Ihnen gespeichert haben (Art. 15 DSGVO).\n\nAuf den folgenden Seiten finden Sie alle Angaben in übersichtlicher Form. Auf Wunsch erhalten Sie die Daten zusätzlich als CSV-Dateien, die sich in andere Programme übernehmen lassen (Art. 20 DSGVO).\n\nUnsere Datenbank wird regelmäßig gesichert. Die verschlüsselten Sicherungen werden nach Ablauf ihrer Aufbewahrungszeit automatisch gelöscht.\n\nWenn Sie Fragen haben oder Angaben berichtigen oder löschen lassen möchten, melden Sie sich gerne bei uns.\n\nMit freundlichen Grüßen",
        ],
    ];
}

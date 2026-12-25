# Onlineanmeldungen

Mit der **Onlinekomponente** melden sich Teilnehmer, Gruppenleiter und Mitarbeiter im Internet
an, im Anmeldeformular oder in der App „Munus Freizeitanmeldung“. Die Onlinekomponente liegt
auf einem eigenen Webspace; ein Administrator richtet sie ein (Teil B).

!!! info "So bleiben die Daten geschützt"

    Im Internet liegen nur die Angaben zu den Freizeiten und die neuen Anmeldungen, und auch
    die nur, bis Munus sie abholt. Beim Abholen löscht Munus sie dort. Die Verbindung baut immer
    Munus auf; die Onlinekomponente kann nicht auf eure Daten zugreifen.

## Eine Freizeit online stellen

1. Stell in den Angaben der Freizeit im Abschnitt **Onlineanmeldung** ein, wer sich anmelden
   darf und was das Formular abfragt (Kapitel Freizeiten). Mindestens eine Anmeldeart muss
   eingeschaltet sein: Teilnehmer, Gruppenleiter oder ein Mitarbeitercode.
2. Klick oben auf **Online stellen** und bestätige mit **Hochladen**. Munus speichert die
   Freizeit, prüft die Angaben und lädt sie mit Optionen, Gruppen, weiteren Veranstaltern und
   Dokumenten hoch. Die Meldung nennt die Adresse des Anmeldeformulars.
3. Nach jeder Änderung an der Freizeit nimmst du **Online aktualisieren**. Online erfasste
   Anmeldungen bleiben dabei erhalten.

Für Flyer und Plakate gibt es den **QR-Code** zum Anmeldeformular (Kapitel Freizeiten).
**Online entfernen** nimmt die Freizeit heraus. Nach dem Ende einer Freizeit entfernt Munus sie
nach einer einstellbaren Frist selbst (ab Werk 14 Tage).

!!! warning "Vor dem Hochladen prüft Munus"

    Beginn vorhanden; mindestens eine Anmeldeart; Gruppenanmeldung nur mit Gruppen;
    Mitarbeitercode aus 4 bis 16 Großbuchstaben und Ziffern; jede Option mit mindestens zwei
    Auswahlmöglichkeiten. Fehlt etwas, nennt die Meldung, was.

## Das Anmeldeformular

So sieht das Formular für die Teilnehmer aus:

![Anmeldeformular der Onlinekomponente mit ausgefüllten Musterangaben](../bilder/online/formular.png){ .bild }

Danach wählt der Anmelder die Optionen und sieht auf einer Prüfseite alle Angaben mit dem
berechneten Preis. Mit **kostenpflichtig anmelden** schickt er die Anmeldung ab; auf Wunsch
geht eine Eingangsbestätigung an ihn und eine Benachrichtigung an den Verband.

![Prüfseite des Anmeldeformulars mit Optionen und Endpreis](../bilder/online/pruefen.png){ .bild }

## Anmeldungen abholen

Unter **Freizeiten → Onlineanmeldungen** holt **Anmeldungen abholen** die neuen Anmeldungen in
den Eingangskorb. Dafür braucht es das Recht **Onlineanmeldungen übernehmen**.

![Eingangskorb der Onlineanmeldungen mit einer neuen Anmeldung](../bilder/online/eingang.png){ .bild }

Munus holt auch von selbst ab, ab Werk alle 30 Minuten; ein Administrator stellt den Abstand
unter Einstellungen ein. Die Seite zeigt, wann zuletzt abgeholt wurde. Liegen Anmeldungen im
Eingangskorb, weist die Übersicht darauf hin.

Beim Abholen kommen außerdem herein: Klicks auf Bestätigungslinks, Anforderungen von
Teilnehmerlisten durch Gruppenleiter (Liste 74), Newsletterabos und -abmeldungen sowie
Rückmeldungen der Gemeindemitarbeiter (Kapitel Stammdaten).

Die Spalte **Person** zeigt schon einen Vorschlag: „Person vorhanden“ (genau eine gleiche
Person), „mehrere Treffer“, „ähnliche Personen“ oder „neue Person“.

## Prüfen und übernehmen

**Prüfen und übernehmen** öffnet die Anmeldung auf einer eigenen Seite.

![Prüfseite einer Onlineanmeldung mit Angaben, Anmeldung und Prüfschritten](../bilder/online/uebernehmen.png){ .bild }

- **Angaben der Anmeldung:** Tippfehler korrigierst du hier vor der Übernahme; die Prüfung
  läuft dann neu.
- **Anmeldung:** Freizeit, Rolle, gewählte Optionen und der Hinweis des Anmelders.
- **Prüfung:** je Angabe ein Prüfschritt.

| Zeichen | Bedeutung |
|---|---|
| ✓ | gleicher Eintrag gefunden und zugeordnet, oder bei der Person schon gespeichert |
| + | nichts Gleiches oder Ähnliches gefunden: wird neu angelegt |
| ? | Entscheidung nötig: mehrere gleiche oder nur ähnliche Treffer; übernehmen oder neu anlegen |

Munus vergleicht Personen über Name, Geburtsdatum und Geschlecht, Adressen auch mit anderen
Schreibweisen (z. B. „Musterstr.“ und „Musterstraße“) und nennt bei jedem Treffer, bei wem er
gespeichert ist. Hat eine vorhandene Person eine andere Adresse, ist **Umzug** vorausgewählt:
Die alte Adresse wird dann „nicht mehr aktuell“.

**Hindernisse** verhindern die Übernahme: Die Freizeit ist unbekannt, die Person hat eine
Freizeitsperre oder ist schon angemeldet. Dann bleibt nur **Verwerfen**. **Warnungen** musst du
bestätigen, z. B. wenn das Alter nicht passt oder das Geburtsdatum fehlt.

Bei der Übernahme:

- Bei einer vorhandenen Person ergänzt Munus nur fehlende Angaben.
- Die freien Plätze entscheiden über die Warteliste; Gebühren und Frühbucherrabatt kommen wie
  bei jeder Anmeldung ins Teilnehmerkonto, gewählte Optionen werden zugeordnet.
- Hinweis, Zusatzfelder und Geschwisterrabatt stehen im Hinweis der Anmeldung.
- **Bestätigung per Mail senden** (vorausgewählt, wenn eine E-Mail-Adresse angegeben ist)
  schickt gleich die passende Bestätigung: Anmeldebestätigung, Wartelistenbestätigung oder
  Bestätigung für Mitarbeiter.

**Übernehmen und nächste** öffnet gleich die nächste Anmeldung. **Eindeutige übernehmen** in
der Liste übernimmt in einem Schritt alle Anmeldungen, bei denen nichts zu entscheiden ist und
weder Hindernis noch Warnung besteht. **Verwerfen** löscht eine Anmeldung, z. B. einen Test.

## Bestätigungslink

Enthält der Text eines Schreibens den Platzhalter `{Empfangsbestätigung}`, steht in der Mail ein
Link, mit dem der Empfänger den Empfang bestätigt. Munus trägt das beim Abholen an der Anmeldung
als **Empfang per Link bestätigt am** ein. Wer nach zwei Wochen nicht bestätigt hat, steht unter
**Offene Vorgänge → Bestätigungen für den Postversand**.

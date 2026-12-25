# Listen, Etiketten und Mails

Unter **Versand** stehen die Werkzeuge, die mehrere Personen auf einmal erreichen: Listen über
mehrere Freizeiten, Etiketten und Umschläge, Serienmails und Newsletter sowie das
Versandprotokoll. Die Listen einer einzelnen Freizeit findest du bei der Freizeit (Kapitel
Freizeiten), die Listen einer Person oder Gemeinde dort (Kapitel Personen und Stammdaten).

## Listen über mehrere Freizeiten

**Versand → Listen** gibt Übersichten aus, die nicht zu einer einzelnen Freizeit gehören. Wähl
die Liste, ergänze die Angaben, die sie braucht, wähl die **Ausgabe** (PDF, Excel, Excel mit
Rohdaten oder Word) und klick auf **Erstellen**.

![Seite Listen mit der aufgeklappten Auswahl](../bilder/versand/listen.png){ .bild }

| Nr. | Liste | Angaben |
|---|---|---|
| 90 | Anmeldestand der kommenden Freizeiten | – |
| 91 | Freizeitenliste eines Jahres | Jahr, Art |
| 92 | Mitarbeiter aller Freizeiten eines Jahres | Jahr, Art, Aufgaben |
| 94 | Teilnehmerliste über mehrere Freizeiten | Titel enthält, Beginn ab/bis, Status der Anmeldung |
| 95 | Jahresprogramm (Liste) | Jahr |
| 96 | Jahresprogramm (mit allen Angaben) | Jahr |
| 120 | Mitarbeiter aller Gemeinden | Funktion in der Gemeinde |
| 121 | Adressliste der Gemeinden | – |
| 250 | Bezahlte und offene Beträge der kommenden Freizeiten | – (nur mit einem Recht der Buchhaltung) |

!!! tip "Teilnehmer mehrerer Freizeiten"

    Liste 94 sucht über den Titel: „Sommer“ findet alle Sommerfreizeiten. Es braucht
    mindestens drei Zeichen, `*` steht für beliebige Zeichen.

## Etiketten und Umschläge

**Versand → Drucken** erstellt Adressetiketten, Namensschilder und bedruckte Umschläge als PDF.
Dafür braucht es das Recht **Komplettliste und Postversand**.

![Seite Etiketten und Umschläge mit Empfängerkreis, Freizeit und Format](../bilder/versand/drucken.png){ .bild }

1. Wähl den **Empfängerkreis** (siehe [unten](#empfangerkreise)). Unter **Ausgewählt**
   siehst du, wie viele Empfänger es sind.
2. Wähl das **Format**:

    | Format | Hinweis |
    |---|---|
    | Etikettendrucker 62 mm: Adressetikett, Adressetikett erweitert, Namensschild | Rolle 62 mm, je Etikett 100 mm lang |
    | A4-Bogen 70 × 36 mm, 24 Etiketten | z. B. Zweckform 3475 |
    | A4-Bogen 99,1 × 38,1 mm, 14 Etiketten | z. B. L7163 |
    | Briefumschlag DL oder C5 | 220 × 110 mm bzw. 229 × 162 mm |

3. Bei A4-Bögen gibt **Beginnen bei Etikett** das erste freie Etikett an, wenn ein Bogen schon
   angebrochen ist (zeilenweise von links oben gezählt).
4. **Absender drucken** setzt die Anschrift des Verbands klein über die Empfängeranschrift. Den
   Absender legt ein Administrator unter Einstellungen im Abschnitt „Versand“ fest.
5. Klick auf **PDF erstellen** und drucke das PDF in Originalgröße (ohne „An Seite anpassen“).

Etiketten für ausgewählte Personen druckst du auch direkt aus der Personenliste: Personen
markieren, dann **Etiketten drucken**.

## Serienmail

**Versand → Serienmail** schickt eine Mail einzeln an jeden Empfänger. Niemand sieht die
Adressen der anderen. Dafür braucht es das Recht **Newsletter und Versand**.

![Seite Serienmail mit Empfängerkreis, Nachricht und Schaltflächen](../bilder/versand/serienmail.png){ .bild }

① Wähl den **Empfängerkreis**. Unter **Ausgewählt** steht, wie viele eine E-Mail-Adresse haben
und wer nicht.

② Wer keine E-Mail-Adresse hat, bekommt den Brief mit **Ohne E-Mail-Adresse als Etiketten
drucken** auf dem Postweg. **E-Mail-Adressen als CSV** lädt die Adressen mit Anrede, Vorname,
Nachname und Gemeinde für ein eigenes Newsletterprogramm herunter.

③ **Betreff** und **Text** schreibst du mit Platzhaltern: `{Anrede}` wird zu „Lieber Max“ bzw.
„Liebe Erika“ (sonst „Hallo …“), dazu `{Vorname}`, `{Nachname}`, `{Name}` und `{Freizeit}`. Die
Signatur aus deinem Profil wird angehängt. **Anhänge** dürfen zusammen höchstens 10 MB groß
sein.

④ **Vorschau** zeigt die Mail mit den Angaben des ersten Empfängers, **Testmail an mich** schickt sie an
dich selbst. Mit **Senden** und **Jetzt senden** geht sie hinaus.

!!! warning "Seite offen lassen"

    Munus verschickt die Mails nacheinander. Lass die Seite geöffnet, bis „Versand beendet“
    erscheint. Antworten gehen an deine eigene E-Mail-Adresse.

**Als Newsletter senden** lässt E-Mail-Adressen mit Newslettersperre aus und hängt jeder Mail
einen Abmeldelink an. Ist die Onlinekomponente eingerichtet, genügt den Empfängern ein Klick
auf den Link; die Sperre kommt beim nächsten Abholen nach Munus. Ohne Onlinekomponente bittet
der Hinweis um eine Antwort auf die Mail. Mails an die Abonnenten eines Newsletters gehen
immer als Newsletter.

Aus der Personenliste geht es auch direkt: Personen markieren, dann **Serienmail schreiben**.

## Empfängerkreise

Etiketten und Serienmail verwenden dieselben Empfängerkreise:

| Empfängerkreis | weitere Auswahl |
|---|---|
| Teilnehmer einer Freizeit | Freizeit |
| Mitarbeiter einer Freizeit | Freizeit |
| Mitarbeiter der Gemeinden (nach Funktion) | Funktionen |
| Mitarbeiter eines Verbands | Verband oder alle Verbände |
| Geburtstage eines Monats | Monat |
| Alle Gemeinden | – (an die Anschrift der Gemeinde) |
| Auswahl aus der Personenliste | nur, wenn du dort Personen markiert hast |
| Abonnenten eines Newsletters | Newsletter (nur bei der Serienmail) |

Gelöschte und anonymisierte Personen fehlen immer, und jede Person kommt nur einmal vor, auch
wenn sie mehrfach dazugehört. **Adressen mit Newslettersperre auslassen** berücksichtigt
Personen, die keine Werbung mehr möchten.

## Newsletter

Unter **Versand → Newsletter** legst du die Newsletter an, die Interessierte in der
Onlinekomponente abonnieren können.

![Liste der Newsletter mit Titel, Abonnenten und Aktuell](../bilder/versand/newsletter.png){ .bild }

Jeder Newsletter hat einen **Titel**, eine **Beschreibung** (sie steht in der Onlinekomponente
bei der Auswahl) und den Schalter **Aktuell**: Nur aktuelle Newsletter stehen dort zur Auswahl.
Auf dem Reiter **Abonnenten** siehst du je E-Mail-Adresse, zu wem sie gehört, Beginn und Ende
des Abos, ob die Adresse gesperrt ist und ob das Abo aus der Onlinekomponente kam oder von Hand
eingetragen wurde. Mit **Abo hinzufügen** trägst du jemanden ein, mit **Beenden** endet ein
Abo.

**In die Onlinekomponente hochladen** überträgt die aktuellen Newsletter dorthin; sie ersetzen
die bisherigen. Erst danach können sich Besucher für einen neuen Newsletter anmelden. Die neuen
Abos kommen mit dem Abholen der Anmeldungen nach Munus (Kapitel Onlineanmeldungen). Die
Schaltfläche erscheint nur, wenn die Onlinekomponente eingerichtet ist.

Verschickt wird ein Newsletter als Serienmail mit dem Empfängerkreis **Abonnenten eines
Newsletters**.

## Versandprotokoll

**Versand → Versandprotokoll** listet Serienmails, Mails an die Freizeitleitung und
Anforderungen von Führungszeugnissen.

![Versandprotokoll mit einer Serienmail](../bilder/versand/protokoll.png){ .bild }

Ein Klick öffnet den Eintrag: Anlass, Absender, Empfängerkreis, Betreff und Text, darunter je
Empfänger, ob die Mail gesendet wurde, wann und gegebenenfalls mit welchem Fehler.

![Eintrag im Versandprotokoll mit Fortschritt und Empfängern](../bilder/versand/protokoll-eintrag.png){ .bild }

- Deine eigenen Mails siehst du immer, die der anderen mit dem Recht **Newsletter und
  Versand**; Anforderungen von Führungszeugnissen nur mit dem Recht, Führungszeugnisse zu
  sehen.
- Nach 12 Monaten löscht Munus Text, Signatur und Anhänge eines Versands. Wer wann welche Mail
  bekommen hat, bleibt erhalten.

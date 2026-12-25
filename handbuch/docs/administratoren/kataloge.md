# Kataloge, Brieftexte und Wordvorlagen

Viele Auswahllisten, die Texte der Schreiben und eigene Wordvorlagen passt ihr selbst an. Dafür
braucht es das Recht **Kataloge verwalten** (Rolle Verwaltung).

## Kataloge

**Verwaltung → Kataloge** listet alle Auswahllisten mit der Zahl ihrer Werte.

![Liste der Kataloge](../bilder/einrichtung/kataloge.png){ .bild }

Ein Klick auf **Öffnen** zeigt die Werte eines Katalogs:

![Katalog 6 „Verband Arbeitsbereich“ mit seinen Werten](../bilder/einrichtung/katalog.png){ .bild }

- **Wert hinzufügen** legt einen neuen Eintrag an. Die **Nummer** vergibt Munus; sie wird von
  anderen Daten verwendet und lässt sich später nicht mehr ändern.
- **Bezeichnung** und **Beschreibung** kannst du jederzeit ändern; die Änderung gilt überall,
  wo der Wert verwendet wird.
- **Nicht mehr aktuell** nimmt einen Wert aus der Auswahl, ohne vorhandene Daten zu verändern.
  Das ist der übliche Weg, statt zu löschen.
- Werte mit dem Schloss (**Fest**) braucht das Programm; sie lassen sich nicht löschen.
- Neue Kataloge entstehen nur mit neuen Fassungen von Munus. Rechte (Katalog 47) und Rollen
  (Katalog 48) pflegst du auf eigenen Seiten (Kapitel Erste Einrichtung).

Kataloge, die ihr am Anfang meist anpasst:

| Nr. | Katalog | Beispiele |
|---|---|---|
| 2 | Art der Freizeit | Freizeit, Schulung, Event |
| 6 | Verband Arbeitsbereich | Kinder, Jungschar, Jugend |
| 7 | Verband Funktion | Leiter, Kassierer |
| 9 | Gemeinde Bezirk | Bezirk Nord, Bezirk Süd |
| 11, 12 | Religion, Konfession | |
| 18 | Art der Qualifikation | Präventionsschulung, Grundkurs, Juleica, Führerscheine, Erste-Hilfe-Kurs |
| 35, 36 | Art und Funktion der Gemeindemitarbeit | Ehrenamtlicher Mitarbeiter; Kinderarbeit, Technik |
| 41 | Beziehung zwischen zwei Personen | Sohn/Tochter, Vater/Mutter, Bruder/Schwester |
| 44 | Aufmerksam geworden durch | Flyer des Verbands, Internetsuche, Freunde / Bekannte |
| 49 | Aufgabe bei der Freizeit | Freizeitleiter, Kassierer, Materialwart, Küche |

!!! warning "Kataloge und Onlinekomponente"

    Das Anmeldeformular nutzt einige Kataloge, z. B. Geschlecht, Status und „Aufmerksam
    geworden durch“. Nach einer Änderung lädst du sie unter **Verwaltung → Onlinekomponente**
    mit **Katalogwerte hochladen** neu hoch.

## Brieftexte

**Verwaltung → Brieftexte** enthält die Texte aller Bestätigungen und Schreiben zu Anmeldungen
sowie das Infoschreiben vor der Aussonderung und die Datenauskunft.

![Liste der Brieftexte](../bilder/einrichtung/brieftexte.png){ .bild }

Je Schreiben gibt es **Betreff**, **Brieftext** (für das PDF) und **Text der Mail** (die Mail,
an der das PDF hängt).

![Fenster „Brieftext bearbeiten“ mit Anrede, Betreff, Brieftext und Text der Mail](../bilder/einrichtung/brieftext.png){ .bild }

- **Anrede:** Du („Lieber Max“) oder Sie („Sehr geehrter Herr Mustermann“). Die Absätze, die
  Munus selbst zusammenstellt, folgen der Anrede.
- **Vorgabe in dieser Anrede einsetzen** holt den mitgelieferten Text zurück, z. B. nach einem
  Fehler oder beim Wechsel der Anrede. Gespeichert wird erst mit **Speichern**.
- Der Brieftext beginnt ohne Anrede und endet ohne Unterschrift; beides setzt Munus.
- Absätze trennst du durch eine Leerzeile.

**Platzhalter** setzen Angaben aus der Anmeldung ein. Die vollständige Liste steht unter dem
Feld und im Anhang. Häufig gebraucht:

| Platzhalter | wird zu |
|---|---|
| `{Anrede}`, `{Vorname}`, `{Name}` | „Lieber Max“, „Max“, „Max Mustermann“ |
| `{Freizeit}`, `{zur Freizeit}` | „Sommerfreizeit“, „zur Sommerfreizeit“ |
| `{Beginn}`, `{Ende}`, `{Ort}` | Daten der Freizeit |
| `{Anmeldenummer}`, `{Verwendungszweck}` | Nummer der Anmeldung und Verwendungszweck für die Überweisung |
| `{Betrag}`, `{Anzahlung}`, `{Frist}`, `{Zahlungsziel}` | offener Betrag, offene Anzahlung, Frist (in 14 Tagen, bei der Anzahlung in 7), 20 Tage vor Beginn |
| `{Empfangsbestätigung}`, `{Bestätigungslink}` | nur im Text der Mail: Satz mit Link bzw. nur der Link zum Bestätigen des Empfangs (mit Onlinekomponente) |

Ganze Absätze, die Munus selbst zusammenstellt, stehen allein in einer Zeile:
`{Zahlungstext}`, `{Elternbestätigung}`, `{Stornotext}`, `{Zahlungsübersicht}`,
`{Freizeitticket}`, `{Anmeldeübersicht}`. Sind sie leer, entfallen sie.

!!! tip "Damit `{zur Freizeit}` stimmt"

    Trag bei jeder Freizeit den **Artikel des Titels** ein (der, die, das). Dann heißt es
    „zur Sommerfreizeit“ und „zum Zeltlager“.

## Wordvorlagen

Unter **Verwaltung → Wordvorlagen** ladet ihr eigene Word-Dokumente hoch, die Munus mit Angaben
füllt, z. B. ein offizielles Schreiben mit eurem Briefkopf oder ein eigenes Freizeitticket.

![Seite Wordvorlagen](../bilder/einrichtung/wordvorlagen.png){ .bild }

1. In Word das Dokument gestalten und an den passenden Stellen Platzhalter in der Form
   `${Name}` schreiben, z. B. `${Anrede}`, `${Anschrift}`, `${Datum}`.
2. Als **DOCX** speichern (höchstens 5 MB). Alte Vorlagen im Format DOTX oder DOC vorher in Word
   als DOCX speichern.
3. **Vorlage hochladen**, Bezeichnung und **Verwendung** wählen:
    - **Schreiben an eine Person:** erscheint auf der Seite einer Person unter **Schreiben**.
    - **Schreiben zu einer Anmeldung:** erscheint bei den Teilnehmern einer Freizeit unter
      **Wordvorlage ausfüllen**, auf Wunsch **nur für eine bestimmte Freizeit**.

| Für | Platzhalter |
|---|---|
| Personen | `${Anrede}`, `${Vorname}`, `${Nachname}`, `${Name}`, `${Anschrift}`, `${Straße}`, `${PLZ}`, `${Wohnort}`, `${Geburtsdatum}`, `${Mailadresse}`, `${Telefon}`, `${Kontoinhaber}`, `${IBAN}`, `${BIC}`, `${Bank}`, `${Verband}`, `${Verbandsanschrift}`, `${Benutzer}`, `${Funktion}`, `${Datum}`, `${Betreff}`, `${Text}` |
| zusätzlich bei Anmeldungen | `${Freizeit}`, `${Freizeitnummer}`, `${Beginn}`, `${Ende}`, `${Zeitraum}`, `${Ort}`, `${Anmeldenummer}`, `${Anmeldedatum}`, `${Gruppe}`, `${Gruppenleiter}`, `${Auswahl}`, `${Bezahlt}`, `${Betrag}`, `${Zahlungsziel}`, `${Verwendungszweck}`, `${Hinweise}` und alle Platzhalter der Brieftexte |

Unbekannte Platzhalter bleiben leer. Die Spalte **Platzhalter** zeigt, welche eine Vorlage
verwendet; so fallen Tippfehler auf.

!!! info "Platzhalter in Word"

    Word teilt Text beim Bearbeiten manchmal unsichtbar auf, z. B. nach einer Korrektur mitten
    im Wort. Erscheint ein Platzhalter nicht in der Spalte **Platzhalter**, lösche ihn in Word
    und tippe ihn in einem Zug neu.

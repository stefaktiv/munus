# Anmeldungen

Eine Anmeldung verbindet eine Person mit einer Freizeit, als Teilnehmer oder als Mitarbeiter.
An der Anmeldung hängen Status, Gruppe, Optionen, Schriftverkehr und das Teilnehmerkonto mit
allen Buchungen.

Anmeldungen aus der Onlinekomponente landen zuerst auf einer Prüfseite (Kapitel
Onlineanmeldungen). Hier geht es um Anmeldungen, die du selbst erfasst, und um alles, was
danach mit einer Anmeldung geschieht.

## Der Reiter Teilnehmer

![Reiter Teilnehmer einer Freizeit mit Anmelden, Unterreitern und Zeilensymbolen](../bilder/anmeldungen/teilnehmer.png){ .bild }

① **Anmelden** erfasst eine neue Anmeldung.

② Die Unterreiter trennen **Teilnehmer**, **Warteliste**, **Abgesagt und storniert** und
**Alle**. Die Zahl daneben zeigt, wie viele es sind.

③ Je Zeile öffnet das Personensymbol die Person, der Stift die Anmeldung, und **⋮** enthält
die häufigsten Schritte direkt in der Liste: Bestätigung / Schreiben, Teilnehmerkonto, Gruppe,
Optionen und die Statusänderungen.

Die Spalten zeigen Alter (bei Beginn der Freizeit, farbig, wenn es nicht zur Altersgruppe
passt), Stand, Stand des Führungszeugnisses, Gruppe, den offenen Betrag und das
Anmeldedatum. Der Reiter **Mitarbeiter** ist genauso aufgebaut, zeigt aber zusätzlich
Aufgaben, einen abweichenden Zeitraum („Dabei“) und die Kinderschutzschulung.

## Eine Person anmelden

Klick auf **Anmelden** und wähl die Person aus. Gibt es sie noch nicht, legst du sie zuerst
unter Personen an (Kapitel Personen).

![Fenster „Anmelden“ mit Person, Als, Datum und Warteliste](../bilder/anmeldungen/anmelden.png){ .bild }

| Feld | Hinweis |
|---|---|
| Person | Suche nach Name; die Geburtsdaten helfen bei gleichen Namen. |
| Als | Teilnehmer oder Mitarbeiter |
| Angemeldet am | Eingang der Anmeldung; wichtig für Frühbucherrabatt und Warteliste |
| Auf der Warteliste | Ist die Freizeit voll, setzt Munus die Person von selbst auf die Warteliste. |
| Spätere Anreise, Frühere Abreise | nur ausfüllen, wenn jemand nicht die ganze Zeit dabei ist |
| Gruppenanmeldung, Angemeldet durch | wenn eine Gemeinde oder ein Gruppenleiter mehrere Personen anmeldet |
| Aufmerksam geworden durch, Quelle | woher die Anmeldung kommt, für die Statistik |
| Hinweis | freier Vermerk |
| Anwesend | während der Freizeit abhaken, z. B. bei der Anmeldung vor Ort |

Nach dem Speichern bucht Munus Preis und Rabatte ins Teilnehmerkonto. Mitarbeiter zahlen den
Mitarbeiterpreis.

## Die Seite einer Anmeldung

Ein Klick auf den Stift öffnet die Anmeldung mit allen Angaben.

![Seite einer Anmeldung mit Überblick, Schriftverkehr, Gruppe, Optionen, Bestätigungen und Teilnehmerkonto](../bilder/anmeldungen/seite.png){ .bild }

- **Überblick:** Person, Freizeit, Als, Stand, Alter, offener Betrag und die **Anmeldung Nr.**
  Diese Nummer steht im Verwendungszweck der Überweisung, damit sich Zahlungen zuordnen lassen.
- **Anmeldung:** die Felder aus dem Fenster „Anmelden“.
- **Schriftverkehr:** wann die Bestätigung verschickt wurde, ob die Elternbestätigung vorliegt
  (oder wann sie angefordert wurde), ob gemahnt wurde und ob der Freizeitbrief verschickt ist.
  Munus trägt das beim Versand selbst ein; du kannst es auch von Hand setzen.
- **Gruppe:** mit **Ändern** in eine Gruppe einteilen, mit **Zum Gruppenleiter machen** die
  Leitung der Gruppe übertragen.
- **Optionen:** je Option eine Auswahl, z. B. T-Shirt-Größe M. Ein Aufpreis wird gebucht.
- **Bestätigungen:** die Schreiben, die gerade passen (siehe unten).
- **Teilnehmerkonto:** Gebühren, Rabatte, Bezahlt, Offen und, falls vorgesehen, die offene
  Anzahlung, darunter alle Buchungen. Mit **Buchung erfassen** trägst du z. B. eine
  Barzahlung ein (Kapitel Buchhaltung).
- **Verlauf:** wer wann was an der Anmeldung geändert hat.

Oben stehen **Bestätigung / Schreiben**, **Status** und **⋮** mit „Zur Freizeit“, „Zur
Person“ und „Entfernen“.

!!! warning "Entfernen ist nicht Absagen"

    **Entfernen** löscht die Anmeldung samt Buchungen, als hätte es sie nie gegeben. Das ist
    nur für Fehleingaben gedacht. Sagt jemand ab, nimm **Status → Stornieren**.

## Der Status

![Menü Status einer Anmeldung](../bilder/anmeldungen/status.png){ .bild }

| Schritt | Wann | Was mit den Buchungen passiert |
|---|---|---|
| Stornieren | Die Person sagt selbst ab. | Gebühren und Rabatte fallen weg, stattdessen wird die **Stornogebühr** gebucht; schon gezahlte Beträge werden verrechnet. |
| Absagen | Der Veranstalter sagt ab, z. B. weil die Person nicht passt. | Gebühren und Rabatte fallen ohne Stornogebühr weg. |
| Auf die Warteliste | Es ist kein Platz frei. | Gebühren fallen weg, bis die Person nachrückt. |
| Von der Warteliste nachrücken | Ein Platz ist frei geworden. | Gebühren werden gebucht. |
| Wieder aufnehmen | Eine Absage oder Stornierung war ein Irrtum. | Eine Stornogebühr fällt weg, die Gebühren werden neu gebucht. Ist kein Platz frei, kommt die Person ohne Gebühren auf die Warteliste. |
| Stornodatum ändern | Das Datum der Stornierung war falsch. | Die Stornogebühr wird nach dem neuen Datum berechnet. |

Die Stornogebühr richtet sich nach der **Stornostaffel**, also danach, wie viele Tage vor
Beginn storniert wird. Ab Werk gilt:

| Stornierung | Gebühr |
|---|---|
| ab 60 Tage vor Beginn | 10 % |
| ab 30 Tage | 20 % |
| ab 15 Tage | 40 % |
| ab 8 Tage | 60 % |
| danach | 80 % |

Der Betrag lässt sich im Fenster „Stornieren“ ändern, z. B. wenn jemand einen Ersatz stellt.
Die Staffel selbst stellt ein Administrator unter Einstellungen ein.

!!! tip "Teilnehmer und Mitarbeiter tauschen"

    Wechselt jemand von Teilnehmer zu Mitarbeiter oder umgekehrt, nimm **Status → Status
    ändern**. Munus bucht dann Preis bzw. Mitarbeiterpreis neu. Mitarbeiter stehen nie auf
    der Warteliste, Teilnehmer haben keine Aufgaben.

## Bestätigungen und Schreiben

Mit **Bestätigung / Schreiben** wählst du ein Schreiben und die **Ausgabe**: **PDF**
(zum Drucken und für die Post) oder **Per Mail mit PDF**. Bei Mails kannst du den
**Gruppenleiter in Kopie** nehmen. **An der Anmeldung vermerken** trägt den Versand im
Schriftverkehr ein.

| Schreiben | Wofür |
|---|---|
| Schriftliche Anmeldung | Formular zum Ausfüllen und Unterschreiben |
| Anmeldebestätigung | Bestätigung mit Preis, Anzahlung und Zahlungsangaben (IBAN und GiroCode) |
| Bestätigungslink anmahnen | Erinnerung, den Empfang per Link zu bestätigen |
| Wartelistenbestätigung | Bestätigung, dass die Person auf der Warteliste steht |
| Bestätigung für Mitarbeiter | Bestätigung der Mitarbeit |
| Elternbestätigung anfordern, anmahnen | Bitte an die Eltern um Einverständnis, Erreichbarkeit während der Freizeit und Angaben zur Gesundheit |
| Anzahlungsaufforderung | Bitte um die Anzahlung |
| Zahlungsaufforderung | Bitte um den Restbetrag kurz vor Beginn |
| Zahlungserinnerung (1. Mahnstufe), Mahnung (2. Mahnstufe) | wenn nicht bezahlt wurde |
| Stornierungsbestätigung | Bestätigung der Stornierung mit Stornogebühr |
| Übersicht der Zahlungen | alle Buchungen der Anmeldung |
| Übersichtsblatt der Anmeldung | alle Angaben auf einer Seite |
| Freizeitticket | Ticket mit den wichtigsten Angaben und einem QR-Code der Anmeldenummer zum Einchecken bei der Abfahrt |

Auf der Seite der Anmeldung zeigt **Bestätigungen** nur die Schreiben, die gerade passen,
z. B.:

- die Elternbestätigung nur bei Teilnehmern unter 18 Jahren,
- die Anzahlungsaufforderung nur mehr als 14 Tage vor Beginn und frühestens 10 Tage nach
  der Anmeldebestätigung,
- die Zahlungserinnerung 15 bis 59 Tage vor Beginn, die Zahlungsaufforderung weniger als 22
  Tage vor Beginn, beide nur, wenn noch etwas offen ist.

Die Texte der Schreiben pflegt ein Administrator unter Brieftexte (Teil B).

!!! example "Bestätigungen für viele auf einmal"

    Markiere im Reiter **Teilnehmer** mehrere Zeilen und wähl über der Tabelle
    **Bestätigung / Schreiben**. Munus erstellt dann die PDF-Dateien oder schickt jedem seine Mail.
    Wer keine E-Mail-Adresse hat, nennt Munus vorher; für ihn gibst du das Schreiben als PDF aus.

## Weitere Sammelaktionen

Für markierte Anmeldungen gibt es außerdem:

- **Freizeitbrief versandt:** vermerkt den Freizeitbrief bei allen markierten Anmeldungen.
- **Teilnahmezertifikat:** ein Zertifikat mit Überschrift, Text (mit Platzhaltern), Inhalten
  (z. B. Themen einer Schulung), Ort und Unterschrift.
- **Qualifikation eintragen:** trägt nach einer Schulung bei allen markierten Personen eine
  Qualifikation ein (Kapitel Führungszeugnisse und Qualifikationen).

## Mitarbeiter und Führungszeugnis

Verlangt die Freizeit ein Führungszeugnis, zeigt der Reiter **Mitarbeiter** den Stand je
Mitarbeiter: vorhanden, läuft bald ab, abgelaufen oder fehlt. Muss jemand keines vorlegen,
z. B. weil er keine Teilnehmer betreut, nimm **⋮ → Vom Führungszeugnis befreien**. Mit
**Befreiung vom Führungszeugnis aufheben** machst du das rückgängig.

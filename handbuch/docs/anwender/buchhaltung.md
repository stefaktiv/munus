# Buchhaltung

Munus führt eine Einnahmen-Überschuss-Rechnung (EÜR), wie sie für die meisten gemeinnützigen
Verbände genügt. Die Buchhaltung ist mit Freizeiten und Anmeldungen verbunden: Teilnehmerbeiträge
entstehen beim Anmelden von selbst, Überweisungen ordnet Munus über die Anmeldenummer zu, und
für jede Freizeit gibt es eine Kalkulation.

!!! info "Rechte"

    Die Buchhaltung sieht nur, wer ein Recht der Buchhaltung hat, z. B. **Buchhaltungsdaten
    sehen**. Buchen dürfen Benutzer mit der Rolle **Kassierer** oder **Verwaltung**. Ein Jahr
    abschließen darf nur, wer das Recht **Buchungsjahre abschließen und entsperren** hat.

!!! warning "Keine Steuerberatung"

    Munus hilft beim ordentlichen Aufzeichnen. Ob der Kontenrahmen, die Zuordnung zu den
    Tätigkeitsbereichen und die Zuwendungsbestätigungen für euren Verband passen, sollte ein
    Steuerberater bestätigen.

## Die Begriffe

| Begriff | Bedeutung |
|---|---|
| **Finanzkonto** | ein Bankkonto oder eine Barkasse, über die Geld fließt |
| **Umsatz** | eine echte Geldbewegung auf einem Finanzkonto, z. B. eine Überweisung oder eine Barausgabe |
| **Buchung** | ordnet einen Betrag einem Buchungskonto oder einer Freizeit zu; ein Umsatz kann auf mehrere Buchungen aufgeteilt werden |
| **Buchungskonto** | ein Konto im Kontenrahmen, vierstellig aus Kategorie und Konto, z. B. 4121 Portokosten |
| **Buchungsart** | legt fest, was eine Buchung ist: Einnahme, Ausgabe, Spende, Teilnehmergebühr, Rabatt, Planwert … |
| **Kostenrahmen** | das geplante Jahresbudget eines Buchungskontos |
| **Teilnehmerkonto** | Gebühren und Rabatte einer Anmeldung gegen die Zahlungen |

Einnahmen sind positiv, Ausgaben negativ. Nur Buchungsarten mit dem Merkmal **EÜR** gehen in
die Einnahmen-Überschuss-Rechnung ein; Forderungen (z. B. Teilnehmergebühren) und Planwerte
nicht.

## Bevor es losgeht

Solange etwas fehlt, zeigt die Übersicht den Kasten **Einrichtung der Buchhaltung**. Meist
richtet das ein Administrator ein (Teil B):

1. **Kontenrahmen anlegen:** unter **Buchungskategorien** mit **Vorlage übernehmen** und danach
   anpassen. Die Buchungsarten sind schon angelegt.
2. **Finanzkonten anlegen:** Bankkonten mit IBAN und dem Merkmal „Onlinebanking“, Barkassen mit
   dem Merkmal „Barkonto“, beim eigenen Verband im Bereich Konten.
3. **Anfangsbestand erfassen:** unter **Umsätze** den Stand jedes Finanzkontos zum Start.
   Bei Bankkonten übernimmt Munus ihn auch aus dem ersten eingelesenen Kontoauszug.
4. **Zuwendungsbestätigungen einrichten**, falls ihr Spenden bestätigt (Kapitel
   Zuwendungsbestätigungen).
5. Wer buchen soll, bekommt die Rolle **Kassierer**.

Jede Freizeit hängt in einer Kategorie für Einnahmen und einer für Ausgaben und wird dort mit
ihrer Nummer geführt, z. B. „80 00-17“. Das stellst du in den Angaben der Freizeit unter
**Buchungskonten** ein (Kapitel Freizeiten).

## Umsätze

**Buchhaltung → Umsätze** zeigt alle Geldbewegungen. Die Reiter trennen **Offen**,
**Teilweise verbucht** und **Verbucht**; bei Barkassen steht der **Kassenstand** daneben.

![Seite Umsätze mit offenen Umsätzen auf Girokonto und Handkasse](../bilder/buchhaltung/umsaetze.png){ .bild }

**So kommen die Umsätze nach Munus:**

- **Kontoauszug einlesen:** Kontoauszüge im Format CAMT.053, als XML-Datei oder als ZIP mit
  mehreren Auszügen, wie das Onlinebanking sie zum Herunterladen anbietet. Munus findet das
  Konto über die IBAN und überspringt schon vorhandene Umsätze.
- **Umsätze aus Hibiscus holen:** Nutzt ihr Hibiscus für das Onlinebanking und hat ein
  Administrator die Verbindung eingerichtet, holt Munus die neuen Umsätze direkt. Vormerkbuchungen
  bleiben außen vor.
- **Umsatz erfassen:** von Hand, vor allem für die Barkasse. Eingänge positiv, Ausgänge negativ
  (z. B. -25,50).

!!! tip "Barkasse"

    Der Kassenstand wird aus den Umsätzen berechnet und darf an keinem Tag negativ werden;
    Munus speichert einen solchen Umsatz nicht. Ändern und löschen lässt sich nur der jüngste
    Kassenumsatz. Für einen älteren Fehler erfasst du einen Korrekturumsatz.

Eingelesene und verbuchte Umsätze sind fest: Konto, Datum und Betrag lassen sich nicht mehr
ändern, die Notiz schon. Gelöscht wird nur ein Umsatz ohne Buchungen; er erhält einen
Löschvermerk und bleibt im Protokoll sichtbar.

## Umsätze verbuchen

Ein Klick auf das Geldsymbol einer Zeile öffnet **Umsatz verbuchen**. Munus belegt Datum,
Betrag und Text aus dem Umsatz vor.

![Fenster „Umsatz verbuchen“ mit der farbigen Buchungsmaske](../bilder/buchhaltung/verbuchen.png){ .bild }

1. Wähl unter **Gebucht auf**, wohin der Betrag gehört: **Buchungskonto** (z. B. Porto),
   **Freizeit** (allgemeine Kosten oder Einnahmen einer Freizeit) oder **Anmeldung** (Zahlung
   eines Teilnehmers).
2. Wähl die **Buchungsart**. Munus zeigt nur die Arten, die zum Vorzeichen und zur Zuordnung
   passen; seltene Arten erscheinen mit **Weitere Buchungsarten**.
3. Ein Klick auf ein farbiges Feld öffnet rechts die Auswahlliste mit Filter; ein Klick auf
   einen Eintrag übernimmt ihn. Jede Verknüpfung hat ihre Farbe: Buchungsart rot, Schlagwort
   grau, Buchungskonto blau, Freizeit grün, Anmeldung türkis, Person gelb, Organisation beige,
   Gemeinde violett, Verband orange.
4. Trag die **Belegnummer** ein oder schalte **Beleg fehlt** ein. Der **Zusatz** ist eine
   interne Notiz.
5. Klick auf **Buchen**.

**Aufteilen:** Gehört ein Umsatz zu mehreren Zwecken, trag zuerst den Teilbetrag ein und buche;
danach verbuchst du den Rest auf dieselbe Weise. Die Summe der Buchungen übersteigt den Umsatz
nie.

!!! example "Teilnehmerbeitrag automatisch erkannt"

    Steht im Verwendungszweck die Nummer genau einer Anmeldung mit offenem Betrag, z. B.
    „Anmeldung 2“, schlägt Munus einen Geldeingang auf diese Anmeldung vor. Deshalb steht die
    Anmeldenummer auf Bestätigung und GiroCode.

## Buchungen

**Buchhaltung → Buchungen** listet alle Buchungen mit Filtern nach Jahr, Buchungsart, Konto,
Freizeit, Schlagwort, EÜR, „Beleg fehlt“ und gelöschten Buchungen. Unten steht der **Saldo
EÜR** der Seite und aller gefilterten Buchungen.

![Seite Buchungen mit Saldo der EÜR](../bilder/buchhaltung/buchungen.png){ .bild }

Mit **Buchung erfassen** buchst du ohne Umsatz, z. B. einen Kostenrahmen oder einen Planwert.
Die Maske ist dieselbe wie beim Verbuchen.

![Fenster „Buchung erstellen“ mit der Auswahlliste der Buchungsarten](../bilder/buchhaltung/buchung-neu.png){ .bild }

**Belegaufkleber** druckt je Buchung ein Etikett (62 × 29 mm) mit Buchungsnummer, Datum und
Konten zum Aufkleben auf den Papierbeleg, einzeln je Zeile oder für alle markierten.

**Ändern, löschen, stornieren**

- Im offenen Jahr lässt sich eine Buchung ändern und löschen. Jede Änderung steht mit alten und
  neuen Werten, Benutzer und Zeitpunkt im Protokoll. Gelöschte Buchungen erhalten einen
  Löschvermerk und bleiben über den Filter sichtbar; endgültig gelöscht wird nie.
- In einem **abgeschlossenen Jahr** und bei gesperrten Buchungen (z. B. in einer
  Zuwendungsbestätigung) bleibt nur der Zusatztext änderbar. Korrigiert wird mit
  **Stornieren**: Munus legt eine Gegenbuchung mit negativem Betrag an, mit gleicher Zuordnung,
  einem Datum im offenen Jahr und einem Verweis auf die ursprüngliche Buchung. Jede Buchung
  lässt sich nur einmal stornieren.

## Buchungen einer Freizeit und Teilnehmerkonto

Auf dem Reiter **Buchungen** einer Freizeit stehen oben die Eckdaten: beide Buchungskonten,
Teilnehmerbeiträge und Stornogebühren, sonstige Einnahmen und Ausgaben und die Differenz, jeweils
geplant und tatsächlich. Darunter buchst du direkt auf die Freizeit, z. B. die Rechnung des
Freizeitheims. Der Filter zeigt auf Wunsch auch die Buchungen der Anmeldungen.

Das **Teilnehmerkonto** einer Anmeldung (Kapitel Anmeldungen) rechnet so:

- Gebühren: Teilnehmer- bzw. Mitarbeitergebühren entstehen beim Anmelden aus dem Preis der
  Freizeit, Aufpreise aus den Optionen, Stornogebühren beim Stornieren.
- Rabatte: Frühbucherrabatt (wenn die Anmeldung bis zum Stichtag einging), Geschwister- und
  Gruppenrabatt, negative Aufpreise.
- Davon gehen Geldeingänge ab, Rückzahlungen kommen wieder dazu.

Was offen ist, steht in der Spalte **Offen**; ein negativer Betrag ist ein Guthaben. Die
Übersicht aller offenen Beträge findest du unter **Offene Vorgänge**.

## Kalkulation einer Freizeit

Auf dem Reiter **Kalkulation** einer Freizeit trägst du Planwerte ein: geplante Einnahmen und
Ausgaben, auch je Person (z. B. **131 Ausgabe pro Teilnehmer** für die Verpflegung oder **31
Einnahme pro Teilnehmer** für einen Zuschuss).
Beträge je Person rechnet Munus mit der Zahl der Anmeldungen ohne Absage und Stornierung hoch.
Daneben stehen die Gebühren laut Teilnehmerkonten und das, was tatsächlich gebucht ist.

## Kontenrahmen und Kostenrahmen

**Buchhaltung → Kontenrahmen** zeigt die Buchungskonten nach Kategorien, mit dem
**Kostenrahmen** (Budget), dem **Ist** der EÜR und der **Abweichung** für das gewählte Jahr.

![Kontenrahmen mit Kostenrahmen, Ist und Abweichung](../bilder/buchhaltung/kontenrahmen.png){ .bild }

- Ein Kostenrahmen ist eine Buchung der Art **100 Kostenrahmen** auf das Buchungskonto, z. B.
  -200 € für Porto.
- **Kostenrahmen übernehmen** erstellt den Kostenrahmen eines Jahres aus einem früheren Jahr,
  wahlweise aus dem Kostenrahmen (Soll) oder aus den tatsächlichen Werten (Ist).
- Konten mit dem Merkmal **Außerhalb der EÜR** (z. B. Umbuchungen) zählen in der EÜR nicht mit.
- Benutzte Buchungskonten lassen sich nicht löschen, nur auf „nicht aktuell“ setzen.

**Schlagworte** ordnen Buchungen quer zum Kontenrahmen, z. B. alle Buchungen eines Projekts.
Sie stehen unter **Buchhaltung → Schlagworte**.

## Listen der Buchhaltung

**Buchhaltung → Listen** gibt die Auswertungen eines Jahres aus, als PDF, Excel, Rohdaten oder
Word.

![Seite Listen der Buchhaltung mit der Auswahl](../bilder/buchhaltung/listen.png){ .bild }

| Gruppe | Listen |
|---|---|
| Einnahmen-Überschuss-Rechnung | EÜR nach Kategorien und Konten (Freizeiten als Unterkonten), mit Kostenrahmen und Abweichung, mit allen Einzelposten; Buchungen außerhalb der EÜR |
| Listen | Buchungen eines Buchungskontos oder Schlagworts, Übersicht der Schlagworte, Umsätze eines Finanzkontos mit laufendem Stand, Übersicht der Finanzkonten (Stand am 01.01. und 31.12.), gelöschte Buchungen, Register der Zuwendungsbestätigungen |
| Prüflisten | nicht oder teilweise verbuchte Umsätze, Buchungen mit fehlendem Beleg, offene Beträge nach Ende der Freizeit, Buchungen über den Jahreswechsel, noch nicht bestätigte Spenden, Spender ohne gültige Anschrift, Spenden ohne Spender |

Die Listen einer einzelnen Freizeit (13, 60, 71, 72) findest du bei der Freizeit unter
**Listen**.

## Jahresabschluss

Vor dem Abschluss gehst du die **Prüflisten** durch: Sind alle Umsätze verbucht, alle Belege
da, die Spenden bestätigt? Dann schließt du das Jahr unter **Buchhaltung → Buchungsjahre** mit
**Jahr abschließen**.

![Seite Buchungsjahre](../bilder/buchhaltung/buchungsjahre.png){ .bild }

- Buchungen eines abgeschlossenen Jahres lassen sich nicht mehr ändern, nur noch stornieren.
  Auch Umsätze aus einem abgeschlossenen Jahr übergeht Munus beim Einlesen und meldet sie.
- **Wieder öffnen** geht nur mit Begründung; der Vorgang steht im Protokoll.
- Jahre ohne Eintrag sind offen.

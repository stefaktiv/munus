# Kalender

Der Kalender sammelt Termine: Gruppenstunden, Mitarbeitertreffen, Feste und alles, was sich
wiederholt. Dazu zeigt er die Freizeiten und die Geburtstage der Personen. Sehen dürfen ihn
alle Benutzer; anlegen und ändern braucht das Recht **Daten ändern**, löschen das Recht
**Daten löschen**.

Du findest ihn unter **Kalender** mit vier Seiten: **Monatsansicht**, **Termine** (die
Terminliste), **Einträge** (die Verwaltung der Termine und Serien) und **Einlesen**.

## Monatsansicht

![Monatsansicht Dezember mit wöchentlicher Jungschar und einzelnen Terminen](../bilder/kalender/monatsansicht.png){ .bild }

- Mit den Pfeilen blätterst du zum vorigen oder nächsten Monat, **Heute** springt zurück.
- Die Häkchen oben blenden **Geburtstage** und **Freizeiten** ein oder aus. Die Farben
  unterscheiden Termine, Geburtstage und Freizeiten.
- Der heutige Tag ist hervorgehoben. Mehrtägige Termine stehen an jedem ihrer Tage.
- Ein Klick auf einen Termin öffnet ihn, ein Klick auf einen Geburtstag die Person, ein Klick
  auf eine Freizeit die Freizeit.
- **Neuer Termin** legt einen Termin an.

## Terminliste

Unter **Kalender → Termine** stehen alle Termine eines Zeitraums untereinander. Serien sind in
einzelne Termine aufgelöst.

![Terminliste mit Zeitraum, Suchbegriff, Typ und Person](../bilder/kalender/terminliste.png){ .bild }

| Filter | Hinweis |
|---|---|
| Zeitraum von, bis | Vorbelegt sind die nächsten drei Monate. Fehlt eine Grenze, gilt ein Jahr ab der anderen; höchstens fünf Jahre. |
| Suchbegriff | sucht in Titel, Ort und Beschreibung; `*` steht für beliebige Zeichen |
| Typ | z. B. Ehrenamt, Feier oder Familie |
| Person | nur Termine, mit denen die Person verknüpft ist, und die Freizeiten, zu denen sie angemeldet ist |
| Geburtstage, Freizeiten | blenden diese ein oder aus |

Bei Terminen einer Serie stehen am Ende der Zeile zwei Symbole:

- Die **Schere** (**Nur diesen Termin ändern**) löst den Termin aus der Serie heraus. Er wird ein eigener Termin mit
  denselben Angaben und Personen, den du dann einzeln ändern kannst, z. B. wenn die Jungschar
  an einem Mittwoch ausnahmsweise im Wald stattfindet.
- Das **Kreuz** (**Nur diesen Termin absagen**) sagt diesen einen Termin ab. Die übrigen Termine der Serie bleiben.

Beides steht danach als **Ausnahme** beim Eintrag der Serie und lässt sich dort rückgängig
machen.

Über **Als ICS-Datei** gibst du die Termine der Liste als ICS-Datei aus. Die Datei
lässt sich in Outlook, Google Kalender oder den Kalender des Handys einlesen. Serien bleiben
dabei Serien; Personen werden nicht mit ausgegeben.

## Einen Termin anlegen

Klick in der Monatsansicht auf **Neuer Termin** oder unter **Kalender → Einträge** auf
**Erstellen**.

![Termin „Jungschar“ mit Serie wöchentlich am Mittwoch und den nächsten Terminen](../bilder/kalender/eintrag.png){ .bild }

**Termin:**

- **Titel** ist Pflicht. **Typ** und **Ort** helfen beim Suchen und Filtern.
- **Beginn** mit Datum und, wenn es eine feste Zeit gibt, Uhrzeit. **Ende** leer heißt: am
  selben Tag.
- **Ganztägig** für Termine ohne Uhrzeit, z. B. ein Gemeindefest.
- **Unscharf** für Termine, die irgendwann zwischen Beginn und Ende liegen, z. B. „Anfang
  März“.

**Serie:** Schalte **Termin wiederholt sich** ein, wenn der Termin regelmäßig stattfindet.

| Muster | Beispiel |
|---|---|
| täglich | jeden Tag während einer Freizeit |
| wöchentlich | jeden Mittwoch, oder alle zwei Wochen montags und donnerstags |
| monatlich am Tag | am 15. jedes Monats |
| monatlich am Wochentag | am ersten Freitag im Monat |
| jährlich am Tag | jedes Jahr am 3. Oktober |
| jährlich am Wochentag | jedes Jahr am letzten Samstag im September |

Mit **Alle … Wochen** (bzw. Tage, Monate, Jahre) legst du den Abstand fest. Die Serie endet
nach einer Zahl von Terminen, an einem Datum oder gar nicht. Gibt es einen Tag nicht, z. B. den
31. im April, gilt der letzte Tag des Monats. Unter den Feldern beschreibt Munus die Serie in
Worten und nennt die nächsten Termine; so siehst du sofort, ob alles stimmt.

**Personen:** Unter **Verknüpfte Personen** wählst du, wen der Termin betrifft. Er erscheint
dann auch auf dem Reiter **Termine** dieser Personen, sofern der Reiter dort eingeblendet ist.

Wird eine Person gelöscht, bleibt der Termin erhalten; nur die Verknüpfung entfällt.

## Termine einlesen

Termine aus einem anderen Kalender holst du unter **Kalender → Einlesen** in Munus.

![Seite „Termine einlesen“](../bilder/kalender/einlesen.png){ .bild }

Munus liest zwei Arten von Dateien:

- **ICS-Dateien**, wie Outlook, Google Kalender, Apple und andere Kalender sie exportieren.
  Übernommen werden Titel, Beginn, Ende, Ort, Beschreibung und Serien mit ihren Ausnahmen.
  Die erste Kategorie wird zum Typ. Teilnehmer, deren E-Mail-Adresse genau einer Person in
  Munus gehört, werden mit dem Termin verknüpft.
- **CSV-Dateien** mit den Spalten Datum, Wochentag, Typ, Personen-IDs, Titel und Beschreibung
  für ganztägige Termine. **Vorlage herunterladen** liefert eine leere Vorlage.

So gehst du vor:

1. Wähl die Datei. Munus prüft sie und zeigt eine Vorschau.
2. Mit **Nur Termine ab** lässt du alte Termine weg. Wählst du unter **Mit allen Terminen
   verknüpfen** eine Person, wird sie mit allen eingelesenen Terminen verknüpft.
3. Klick auf **Einlesen**.

Termine, die schon im Kalender stehen, überspringt Munus. Du kannst eine Datei also gefahrlos
ein zweites Mal einlesen. Enthält eine CSV-Datei einen Fehler, liest Munus gar nichts ein und
nennt die Zeile.

!!! info "Serien, die Munus nicht kennt"

    Manche Kalender kennen Regeln wie „am vorletzten Freitag“. Solche Serien übernimmt Munus als
    einzelnen Termin mit einem Hinweis in der Beschreibung.

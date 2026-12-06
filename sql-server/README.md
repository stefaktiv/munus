# SQL-Server-Datenbank (Backend der Access-Datenbank)

Die Access-Datenbank arbeitet mit einem Microsoft SQL Server, auf dem die Daten und ein
Großteil der Logik liegen (gespeicherte Prozeduren, Funktionen, Sichten). Dazu gehören zwei
Datenbanken:
- **`[Munus]`**: die Daten eines Verbands (Personen, Freizeiten, Buchungen …)
- **`[Zentraldateien]`**: die Zentraldatei. Über sie tauschen angeschlossene Verbände Daten
  aus (z. B. Abgleich von Führungszeugnissen), und sie enthält gemeinsame
  Nachschlagetabellen (Bankleitzahlen, Orte, Vornamen, QR-Code). Auch ein Verband, der
  allein arbeitet, braucht sie, weil `[Munus]` fest auf `[Zentraldateien]` zugreift. Der
  Name darf deshalb nicht geändert werden.

| Ordner/Datei | Inhalt | Anzahl |
|---|---|---|
| `datenbank.sql` | legt die leere Datenbank `[Munus]` an | 1 |
| `typen/` | benutzerdefinierte Tabellentypen | 4 |
| `tabellen/` | Tabellen mit Schlüsseln, Standardwerten und Fremdschlüsseln | 58 |
| `sichten/` | Sichten (Views) | 34 |
| `funktionen/` | benutzerdefinierte Funktionen | 51 |
| `prozeduren/` | gespeicherte Prozeduren | 404 |
| `munus_aufbau.sql` | alles zusammen in der richtigen Reihenfolge, automatisch erzeugt | – |
| `zentral/` | Zentraldatei: `datenbank.sql`, `tabellen/`, `prozeduren/` | 19 / 24 |
| `zentral_aufbau.sql` | Zentraldatei komplett, automatisch erzeugt | – |
| `daten/` | Grund- und Beispieldaten (siehe unten) | 3 |

Alle Skripte sind UTF-8 mit BOM und CRLF. So liest sie SQL Server Management Studio
(SSMS) mit Umlauten korrekt.

## Neue Datenbank aufbauen

Voraussetzung: SQL Server 2017 oder neuer, z. B. die kostenlose Express-Edition.

**Einfachster Weg:** die folgenden Skripte nacheinander in SSMS über *Datei → Öffnen*
laden und jeweils mit F5 ausführen, **jedes in einem neuen Abfragefenster**:

| Schritt | Skript | Ergebnis |
|---|---|---|
| 1 | `zentral_aufbau.sql` | Datenbank `[Zentraldateien]` mit Tabellen und Prozeduren |
| 2 | `munus_aufbau.sql` | Datenbank `[Munus]` mit allen Objekten |
| 3 | `daten/zentral_grunddaten.sql` | Nachschlagetabellen der Zentraldatei |
| 3a | `daten/zentral_bibeltexte.sql` | 366 Standard-Bibeltexte (Menge-Bibel 1939, gemeinfrei) |
| 4 | `daten/munus_grunddaten.sql` | alles, was Access zum Start braucht |
| 5 | `daten/munus_testdaten.sql` | nur zum Ausprobieren: erfundene Personen, Freizeiten, Anmeldungen |
| 6 | `benutzer_anlegen.sql` | SQL-Server-Login für Access mit Rechten in beiden Datenbanken (vorher Login-Name und Passwort im Skript eintragen) |

Hinweise:
- Die Skripte bitte öffnen, nicht per Kopieren und Einfügen übernehmen. Beim Einfügen
  kommt das unsichtbare UTF-8-Kennzeichen (BOM) vom Dateianfang mit. SSMS meldet dann
  „Falsche Syntax in der Nähe von ‚﻿‘“ in Zeile 1. Diese Meldung ist harmlos: Der erste
  Batch enthält nur den Kommentarkopf.
- Ein neues Fenster je Skript verhindert, dass Einstellungen aus einem abgebrochenen Lauf
  (z. B. `IDENTITY_INSERT`) ins nächste Skript wirken.

**Neu beginnen:** Ist ein Lauf schiefgegangen, beide Datenbanken löschen und alle Schritte
wiederholen:

```sql
USE [master];
ALTER DATABASE [Munus] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
DROP DATABASE [Munus];
ALTER DATABASE [Zentraldateien] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
DROP DATABASE [Zentraldateien];
```

Alternativ mit `sqlcmd` (Schritt 5 weglassen für eine echte Installation):

```bash
sqlcmd -S .\SQLEXPRESS -E -i zentral_aufbau.sql
```

```bash
sqlcmd -S .\SQLEXPRESS -E -i munus_aufbau.sql
```

```bash
sqlcmd -S .\SQLEXPRESS -E -f 65001 -i daten\zentral_grunddaten.sql
```

```bash
sqlcmd -S .\SQLEXPRESS -E -f 65001 -i daten\zentral_bibeltexte.sql
```

```bash
sqlcmd -S .\SQLEXPRESS -E -f 65001 -i daten\munus_grunddaten.sql
```

```bash
sqlcmd -S .\SQLEXPRESS -E -f 65001 -i daten\munus_testdaten.sql
```

Die Aufbauskripte legen die Datenbank an, falls sie fehlt. Danach erstellen sie alle
Objekte in dieser Reihenfolge:
1. Typen
2. Tabellen (sortiert nach Fremdschlüsseln)
3. Sichten
4. Funktionen (sortiert nach gegenseitigen Abhängigkeiten)
5. Prozeduren

Sie sind für **neue, leere** Datenbanken gedacht; vorhandene Objekte gleichen Namens
führen zu Fehlern. Die Aufbauskripte enthalten immer den aktuellen Stand.

## Grund- und Beispieldaten (`daten/`)

**`zentral_grunddaten.sql`**
- `Mandanten`: die angeschlossenen Datenbanken, anfangs nur `[Munus]` (siehe unten)
- `Verbände`: ein Musterverband „Musterjugendverband e.V.“ (Art 10 Jugendverband)
- `Katalogwerte`, `Buchungsart`
- `Banken`: Bankleitzahlen nach der Bankleitzahlendatei der Deutschen Bundesbank
- QR-Code-Tabellen nach ISO/IEC 18004
- `PLZVorwahl` und `Vornamen`: nur eine kleine Auswahl zum Testen (Großstädte, die
  erfundenen Orte der Testdaten, gut 200 gängige Vornamen). Vollständige Listen kann jeder
  Verband aus einer Quelle mit passender Lizenz selbst einspielen.

**`zentral_bibeltexte.sql`**
- 366 Bibelverse für das Bezugsjahr 2000 (Schaltjahr) aus der Menge-Bibel in der
  gemeinfreien Fassung von 1939, erzeugt mit `tools/bibeltexte/erzeugen.py` (Versauswahl in
  `tools/bibeltexte/verse.txt`).
- `Prod_Aufruf_Bibeltext` sucht zuerst einen Text für das genaue Datum; fehlt er, nimmt es
  denselben Tag im Jahr 2000; fehlt auch der, bleibt der Text leer (nie ein Fehler).
- Eigene Texte (z. B. die Losungen eines Jahres, wenn eine Lizenz vorliegt) liest Access
  über das Menüband *Bibeltexte einlesen* ein: Textdatei mit Tabulatoren, Kopfzeile,
  7 Spalten (Datum, Wochentag, Sonntag, Vers, Text, Vers2, Text2) oder 3 Spalten (Datum,
  Vers, Text). Beispiel: `tools/bibeltexte/bibeltexte_2000.txt`.

**`munus_grunddaten.sql`**
- Musterverband, Datenbankeinstellungen (Adressen auf `example.org`, Skriptnamen der
  Onlinekomponente, **keine** Zugangsdaten, kein HMAC-Schlüssel), Versionsnummer
- Katalogwerte und Buchungsstammdaten (Buchungsarten, -kategorien, -konten,
  -schlagworte, -jahre)
- ein Benutzer für die erste Anmeldung: **„Admin Munus“, Kennwort `munus`**, mit
  Entwicklerrecht. Das Kennwort gleich nach der ersten Anmeldung ändern. Kennwörter werden
  nur als PBKDF2-Wert gespeichert (`PBKDF2$100000$<Salt>$<Hash>`, HMAC-SHA256), nie im
  Klartext.
- Nutzung der Datenbank (`DE_DB_Nutzungsart`, Katalog 43): 1 Verband, 2 Gemeinde,
  11 Privatperson, 90 Schulung/Test. Einstellbar im Datenbankmenü, Reiter *Verband* (nur
  Entwickler). Sie steuert die Reiter im Hauptmenü; bei 90 erzeugt das Onlinebanking
  Testumsätze.

**`munus_testdaten.sql`** (nur zum Ausprobieren)
- ein zweiter Benutzer ohne Sonderrechte: „Mitarbeiter Munus“, Kennwort `munus`
- ein zweiter Verband „Mustererwachsenenverband“ (Art 20) und vier Verbandsmitarbeiter
- drei Gemeinden, zehn Personen mit Adresse, Telefon und E-Mail (`example.org`)
- drei Veranstaltungen: „Sommerfreizeit am See“ (1001, mit T-Shirt-Auswahl),
  „Jungschartag“ (1002), „Grundkurs Mitarbeiter“ (1003)
- sieben Anmeldungen mit Buchungen, Gemeindemitarbeiter mit Aufgaben, zwei Newsletter
- Die Nummern passen zu `sql/testdaten.sql` der Onlinekomponente. Termine werden beim
  Einspielen aus dem aktuellen Datum berechnet.

Alle Namen und Adressen sind erfunden.

## Zentraldatei und Mandanten

Die Verwaltungsprozeduren der Zentraldatei arbeiten alle Datenbanken ab, die in der
Tabelle `Mandanten` aktiv eingetragen sind:

| Prozedur | Aufgabe |
|---|---|
| `Prod_Insert_Versionsnummer_Zentral` | Versionsnummer aus der Vorlage-Datenbank in alle anderen übertragen |
| `Prod_Insert_Buchungsart_Zentral` | eine Buchungsart in allen Datenbanken anlegen |
| `Prod_Kopie_Katalogwerte_Zentral` | einen Katalogwert aus der Vorlage-Datenbank in die Zentraldatei kopieren |
| `Neue_Datensätze_anzeigen` | geänderte Datensätze je Datenbank und Tabelle zählen |
| `Benutzer_Emailadressen` | aktive Benutzer aller Datenbanken |
| `SYSTEM_UPDATE_STATISTICS` | Statistiken aller Datenbanken aktualisieren |

Eine weitere Verbandsdatenbank auf demselben Server anschließen:

```sql
INSERT INTO [Zentraldateien].[dbo].[Mandanten] (Mand_Datenbank, Mand_Bezeichnung, VER_ID)
VALUES (N'Munus_Zweitverband', N'Zweitverband e.V.', 2);
```

`Mand_Vorlage = 1` kennzeichnet die Datenbank, aus der Versionsnummern und Katalogwerte
übernommen werden (genau eine).

**Einzeln:** Die Skripte lassen sich auch einzeln ausführen. Die Reihenfolge ist dann
dieselbe wie oben, beginnend mit `datenbank.sql`.

## Bestehende Datenbank aktualisieren

Eine neu aufgebaute Datenbank (`munus_aufbau.sql`) enthält immer den aktuellen Stand.
Änderungen nach der ersten Veröffentlichung werden zusätzlich als wiederholbare
Änderungsskripte (`CREATE OR ALTER`) bereitgestellt.

## Benutzer und Rechte

Access meldet sich mit einem **SQL-Server-Login** an (Benutzername und Passwort aus der
lokalen Access-Tabelle `Verbindungseinstellungen`, Felder `Verb_UID` und `Verb_Passwort`).
Benutzer und Passwörter werden nicht mitgeliefert. Das Skript `benutzer_anlegen.sql`
legt das Login an:
1. Im Skript oben `@Login` (Vorschlag `munus_app`) und `@Passwort` eintragen. Das Passwort
   nicht speichern oder einchecken; mit dem Platzhalter bricht das Skript ab.
2. Mit einer Administrator-Anmeldung (z. B. Windows) ausführen.
3. Login und Passwort in Access in `Verbindungseinstellungen` eintragen.

Das Login erhält in **beiden** Datenbanken `db_datareader`, `db_datawriter` und
`EXECUTE` auf das Schema `dbo`:
- **Beide Datenbanken:** Viele Prozeduren in `[Munus]` greifen direkt auf
  `[Zentraldateien]` zu. SQL Server prüft dabei die Rechte des angemeldeten Benutzers in
  beiden Datenbanken.
- **Kein `db_owner`:** Access liest, schreibt und ruft Prozeduren auf. Die Prozeduren legen
  nur globale temporäre Tabellen an (`##…`); dafür sind keine Rechte nötig.
  Wartungsprozeduren (z. B. `Indices_neu_erstellen`) führt ein Administrator in SSMS
  aus. Für ein eigenes Administrator-Login steht am Ende des Skripts ein
  auskommentierter Block.

**Voraussetzung:** Der Server muss SQL-Server-Anmeldungen erlauben:
- *Server → Eigenschaften → Sicherheit → SQL Server- und Windows-Authentifizierungsmodus*
- danach den SQL-Server-Dienst neu starten
- Sonst schlägt die Anmeldung mit Fehler 18456 fehl. Das Skript weist am Ende darauf hin.

Access verwendet den **ODBC Driver 18 for SQL Server**. Er muss auf jedem
Access-Arbeitsplatz installiert sein.

## Skripte aktualisieren

1. In SSMS: Rechtsklick auf die Datenbank → *Tasks* → *Skripts generieren*.
2. Alle Objekte auswählen, *Typ der Daten für das Skript*: **Nur Schema**.
3. „Eine Datei pro Objekt“ wählen.

Vor dem Einchecken bereinigen und prüfen lassen:
- Datenbank- und Benutzernamen
- Dateipfade

`munus_aufbau.sql` und `zentral_aufbau.sql` werden aus den Einzelskripten erzeugt und
nicht von Hand bearbeitet.


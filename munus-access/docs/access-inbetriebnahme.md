# Access-Datenbank mit Munus in Betrieb nehmen

Diese Checkliste verbindet eine vorhandene Access-Datenbank (Frontend) mit der neu
aufgebauten SQL-Server-Datenbank `[Munus]` und prüft die Zusammenarbeit mit der
Onlinekomponente.

Voraussetzungen:
- `[Zentraldateien]` und `[Munus]` mit Grunddaten (bei Bedarf auch Testdaten) sind
  aufgebaut, siehe [`sql-server/README.md`](../sql-server/README.md).
- Die Onlinekomponente läuft auf einem Webspace mit HTTPS, siehe
  [`installation.md`](installation.md).

## 1. Objekte einlesen

Das Importmodul `MunusImport.bas` liest **alle** Objekte aus dem Repository ein: Module,
Formulare, Berichte, Makros und die gespeicherten Pass-Through-Abfragen. Vorhandene Objekte
gleichen Namens werden ersetzt. Eigene Änderungen in Access, die nicht im Repository stehen,
gehen dabei verloren.

**Dateien besorgen.** Access braucht die Dateien in seinen eigenen Kodierungen:
Module in Windows-1252, Formulare und Berichte in UTF-16. Das liefern:
- das Importpaket `munus_access_update` (gebaut mit `tools/access_paket.py`, enthält
  `module/`, `formulare/`, `berichte/`, `makros/`, `abfragen/` und `MunusImport.bas`)
- oder ein `git clone` des Repositorys. Die Dateien liegen dann unter `access-export/`,
  das Importmodul unter `docs/`.

**Nicht geeignet** sind der ZIP-Download von GitHub („Download ZIP“) und die
„Raw“-Ansicht. Beide liefern UTF-8, und Access würde die Umlaute verfälschen.

**Einlesen:**
1. Eine **Kopie der `.accdb`** anlegen.
2. Access öffnen, VBA-Editor (Alt+F11). Ein vorhandenes Modul `MunusImport` entfernen,
   dann *Datei → Datei importieren* → `MunusImport.bas`.
3. Direktfenster (Strg+G):
   ```vba
   Munus_Import "C:\Munus\munus_access_update"
   ```
   Beim Git-Checkout den Ordner `access-export` angeben.
4. *Debuggen → Kompilieren*. Es darf keine Fehlermeldung kommen.
5. Access schließen.

## 2. Verbindung auf `[Munus]` umstellen

**SQL-Server-Login anlegen** mit `sql-server/benutzer_anlegen.sql`:
- Login-Name und Passwort im Skript eintragen und als Administrator ausführen.
- Der Server muss SQL-Server-Anmeldungen erlauben. Details stehen in
  [`sql-server/README.md`](../sql-server/README.md), Abschnitt „Benutzer und Rechte“.

Testweise in SSMS mit dem neuen Login anmelden und ausführen:

```sql
SELECT TOP 1 Pers_Nachname FROM [Munus].[dbo].[Personen];
EXEC [Munus].[dbo].[Prod_Datenbankanmeldung] 'BENUTZER', 'RECHNER';
```

Beide Abfragen müssen ohne Fehler ein Ergebnis liefern.

**In Access** in der lokalen Tabelle `Verbindungseinstellungen` beim aktiven Eintrag
(`Verb_Aktiv = Ja`):
- `Verb_Server`: Name der SQL-Server-Instanz, z. B. `.\SQLEXPRESS`
- `Verb_UID` und `Verb_Passwort`: das neue Login
- `Verb_Datenbank`: `Munus`

Access verbindet sich über den **ODBC Driver 18 for SQL Server** (ohne Verschlüsselung,
`Encrypt=No`). Er muss installiert sein.

`[Zentraldateien]` spricht die Datenbank über den Namen auf demselben Server an.

## 3. Erste Anmeldung

1. Access starten.
2. Benutzer **„Admin Munus“** wählen, Kennwort **`munus`**.
3. Das Kennwort sofort ändern (Benutzermenü).
4. Im VBA-Direktfenster:
   ```vba
   ? Munus_Selbsttest()
   ```
   Ergebnis muss `True` sein.

Erscheint beim Start ein Hinweis auf ein Update, passt die Versionsnummer nicht. Die
Grunddaten tragen Version 1 (06.12.2026) ein.

Weitere Hinweise zum Start:
- **Führungszeugnisse:** Der Hinweis, dass bei Freizeiten noch das Führungszeugnis
  festgelegt werden muss, ist normal.
- **Bibeltext des Tages:** Beim Start erscheint ein Bibelvers. Ohne eigenen Text für den
  Tag kommt der Standardtext (`daten/zentral_bibeltexte.sql`); fehlt auch dieser,
  erscheint nichts. Eigene Texte: Menüband *Bibeltexte einlesen* (nur für Entwickler).
- **Barcodes:** Für Berichte mit Barcodes die Schrift aus `docs/schriften/` installieren.
- **Selbsttest:** `? Systemfunktionen_Selbsttest()` im Direktfenster muss `True` ergeben
  (Kennwortverfahren PBKDF2, Zufallscodes, MD5).
- **Nutzung der Datenbank:** Datenbankmenü, Reiter *Verband*, Feld *Nutzung der Datenbank*
  (nur für Entwickler): Verband und Schulung/Test zeigen alle Reiter, Gemeinde blendet
  Verbände und Jugendringe aus, Privatperson zusätzlich Freizeiten, Anmeldungen und Import.
- **Menüband:** Nach einem Import gleicht Access das Menüband beim Start mit dem Code ab und
  meldet eine Änderung; sichtbar wird sie nach dem nächsten Start.
- **Entwicklerschalter:** „Admin Munus“ ist Entwickler (`Benutzer_Entwickler = 1`), der
  Testbenutzer „Mitarbeiter Munus“ nicht. Bei Entwicklern hält Access bei jedem Fehler im
  VBA-Debugger an (außer im gesperrten Frontend).

## 4. Einstellungen für die Onlinekomponente

**In Access:** *Datenbankmenü*, Reiter *Verband*
- **Online-URL**: Adresse der Onlinekomponente **mit `/` am Ende**, z. B.
  `https://anmeldung.example.org/`
- **HMAC-Schlüssel**: Wert von `$VER_HMAC_Schluessel` aus `config/verbandinfo.php` (mindestens
  32 Zeichen, wird als `****` angezeigt)
- Bezeichnung, Adresse und Datenschutzerklärung des Verbands
- *Übernehmen*: Die Einstellungen gelten sofort, ein Neustart ist nicht nötig. Ältere Fassungen
  des Datenbankmenüs übernahmen nur den Schlüssel sofort; dort Access nach Änderungen neu
  starten.
- Reiter *Anmeldung*: **OA URL online** = `formular.php?fz=`. Wie bei allen anderen Weblinks
  wird die *Standard URL* davorgesetzt, und Access hängt die Freizeitnummer an. Eine volle
  Adresse mit `https://` ist ebenfalls möglich; sie wird dann unverändert verwendet.

**Auf dem Webspace** in `config/verbandinfo.php`:
- `$VER_HMAC_Schluessel`: derselbe Wert wie in Access
- `$VER_HMAC_nur_HTTPS = true`
- `$VER_Kat_PGMA_Art = 35;` und `$VER_Kat_PGMA_Funktion = 36;`

## 4a. Eigenes Logo

Berichte und Formulare zeigen zunächst das Munus-Logo (`docs/logo/`). Ein eigenes Logo
setzt ein Entwickler so ein:
1. *Datenbankmenü* → Schaltfläche **Logo austauschen …** (nur für Entwickler sichtbar,
   im gesperrten Frontend nicht möglich).
2. Bilddatei wählen (PNG, JPG, BMP oder GIF; am besten PNG mit transparentem Hintergrund,
   etwa quadratisch).
3. Access setzt das Bild in jedes Bildfeld `Logo` aller Berichte und Formulare ein und
   meldet die Anzahl. Danach *Debuggen → Kompilieren*.

Der Pfad der Datei steht in der lokalen Tabelle `Frontendeinstellungen` (Feld `FE_Logo`,
wird beim ersten Mal angelegt). `Munus_Import` merkt das Logo nur vor; beim nächsten
Start (nach dem Kompilieren) fragt Access einen Entwickler, ob es wieder eingesetzt werden
soll. Die Datei muss dafür noch am selben Ort liegen.

`Munus_Import` löscht nichts und öffnet keine Entwürfe. Objekte, die es im Paket nicht mehr
gibt, nennt die Abschlussmeldung; sie werden von Hand im Navigationsbereich gelöscht.

Neue Berichte bekommen das Logo, wenn ihr Bildfeld `Logo` heißt.

## 5. Tests

Jeder Schritt nutzt die Beispieldaten aus `sql-server/daten/munus_testdaten.sql`.

| Test | In Access | Erwartet |
|---|---|---|
| Katalogwerte | Katalogverwaltung: Katalogwerte online übertragen | Erfolgsmeldung; online sind die Werte z. B. in den Auswahllisten des Anmeldeformulars sichtbar |
| Freizeit veröffentlichen | Freizeit 1001 „Sommerfreizeit am See“ öffnen und online stellen | Erfolgsmeldung; `https://…/formular.php?fz=1001` zeigt die Freizeit; im Freizeitmenü steht derselbe Link |
| Option | Freizeitoption „T-Shirt-Größe“ mit den Größen S/M/L übertragen | Das Formular zeigt die Auswahl |
| Anmeldung | Online eine Testanmeldung absenden, dann in Access die Anmeldungen einlesen | Die Person erscheint bei Freizeit 1001; die Bestätigungsmail kommt an |
| Dokument | Bei Freizeit 1001 ein kleines PDF hochladen | Erfolgsmeldung; das Dokument ist online abrufbar |
| Gemeindemitarbeiter | Rückmeldungen abholen; Testlink `persgmdrueckmeldung.php?ha=BEISPIELZUGANGSCODE1234567890&pgid=3001&pid=4001&gid=5001&rm=2` | Die Seite zeigt Robin Beispiel mit „Jugendarbeit“ und „Musik“ |
| Falscher Schlüssel | HMAC-Schlüssel in Access testweise ändern, einen Aufruf wiederholen, danach zurückstellen | Der Aufruf wird abgelehnt (`<Rueckmeldung>-1</Rueckmeldung>` bzw. Fehlermeldung); im PHP-Log steht `munus: Zugang verweigert (Signatur stimmt nicht)` |

**Hinweis:** Links für Teilnehmeranmeldungen (TLA-Links) funktionieren erst, wenn die Freizeit
online gestellt ist.

### Rückmeldungen der Gemeindemitarbeiter übernehmen

1. Der Gemeindemitarbeiter schickt seine Rückmeldung über den Link aus seinem Anschreiben
   (`persgmdrueckmeldung.php?…`); er kann Angaben ändern, Aufgaben abhaken und neue eintragen.
2. In Access: *Hauptmenü*, Reiter *Import*, Schaltfläche **Internet auslesen**. Dabei werden
   auch Online-Anmeldungen und Newsletterabos eingelesen.
3. Im selben Reiter die Schaltfläche **Gemeindemitarbeiter**: Die Liste zeigt die
   eingegangenen Rückmeldungen (umschaltbar zwischen nicht importierten und fertig
   importierten, sortierbar nach Eingang, Gemeinde oder Name).
4. Die Schaltfläche für das **Übersichtsblatt** zeigt die Rückmeldung mit allen gemeldeten Aufgaben als Bericht
   (Änderungen rot).
5. **öffnen** startet das *Import Menü Gemeindemitarbeiter*. Die Seiten (Person, Adresse,
   E-Mail, Telefon, Handy, Fax, Mitarbeit) nacheinander durchgehen und jeweils
   *Änderungen übernehmen*, alte Angaben ergänzen oder *Änderungen überspringen*. Auf der Seite
   *7. Mitarbeit* stehen gemeldete Aufgaben in roter Schrift; jede Zeile wird *übernommen* oder
   *verworfen*. Der Import lässt sich erst abschließen, wenn keine Aufgabe mehr offen ist.

## Wenn etwas nicht klappt

Für die Fehlersuche werden gebraucht:
- **Meldung aus Access** im Wortlaut, ggf. mit Modul und Prozedur aus dem Fehlerfenster
- **Uhrzeit** des Versuchs
- **Eintrag im PHP-Fehlerlog** des Webspace zur selben Zeit. Die Einträge der
  Onlinekomponente beginnen mit `munus:`; abgelehnte Aufrufe nennen dort den Grund
  (z. B. Zeit, Signatur, HTTPS).

Häufige Ursachen:
- **Uhrzeit des Access-Rechners** weicht mehr als 5 Minuten ab.
- **Schlüssel** stimmen nicht exakt überein (Leerzeichen am Anfang oder Ende).
- **Online-URL** ohne `/` am Ende oder mit `http://` statt `https://`.

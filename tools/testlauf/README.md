# Automatischer Testlauf

Der Testlauf geht alle Menüs von Munus nach einem Raster durch, ohne dass jemand klicken
muss. Nach jedem Schritt entsteht ein Screenshot; Fehler und Meldungen kommen in ein
Protokoll. Die Bilder dienen auch als Vorlage für die Anleitung.

## Bestandteile
| Datei | Inhalt |
|---|---|
| `access-export/module/Testlauf_Modul.bas` | Ablauf, Testmodus, `Meldung`/`Eingabe`, Screenshot, Protokoll, Übersicht |
| `access-export/makros/Testlauf.macro.txt` | Makro für den Nachtlauf (`Testlauf_Nacht`) |
| `tools/testlauf/raster.py` | erzeugt `Testraster.csv` aus dem Access-Export |
| `tools/testlauf/Testraster.csv` | Raster (Semikolon, Windows-1252, CRLF; in Excel bearbeitbar) |
| `tools/testlauf/Testlauf.ini.beispiel` | Vorlage der lokalen Einstellungen |
| `tools/testlauf/meldungen_umstellen.py` | stellt `MsgBox`/`InputBox` auf `Meldung`/`Eingabe` um |
| `tools/testlauf/formulare.py` | liest Formulare aus dem Export (für `raster.py`) |

## Testmodus
Solange `TempVars("Testlauf")` wahr ist:
- `Meldung` (statt `MsgBox`) und `Eingabe` (statt `InputBox`) zeigen nichts an. Sie
  protokollieren den Text und geben die Antwort aus der Spalte *Antworten* des Rasters
  zurück (mit `|` getrennt, der Reihe nach: `Ja`, `Nein`, `OK`, `Abbrechen`, `Wiederholen`,
  `Ignorieren`, `Abbruch`; bei Eingaben der Text). Ohne Angabe gilt die sichere
  Standardantwort: `OK` bei Hinweisen, sonst `Nein` bzw. `Abbrechen`, bei Eingaben der
  Vorgabewert.
- `Fehler` öffnet kein Fehlerfenster, sondern schreibt in das Protokoll; `Fehler_Entwickler`
  hält nicht an.
- Außerhalb des Testlaufs verhalten sich `Meldung` und `Eingabe` genau wie `MsgBox` und
  `InputBox`. Neuer Code verwendet nur noch `Meldung` und `Eingabe`.
- E-Mails: Vor jedem Versand steht `Testlauf_Mail(oMail)` (Outlook-MailItem oder CDO.Message),
  statt `oMail.Display` wird `Mail_anzeigen oMail` aufgerufen. Außerhalb des Testlaufs ändert sich
  nichts. Im Testlauf werden alle Empfänger (An, CC, BCC) auf die Domain aus `Testlauf.ini`
  (`Maildomain=`) umgeschrieben (`vorname.nachname@example.org` → `vorname.nachname@<Maildomain>`),
  angezeigte Mails werden direkt gesendet, und jede Mail steht im Protokoll (Ergebnis `Mail`). Ohne
  `Maildomain` und ab `Mails_max` (Standard 100) je Lauf wird nichts versendet. Fehlermails an den
  Administrator gehen im Testlauf nicht hinaus.
- Datei- und Ordnerauswahl (`Dateiauswahl`, `Ordnerauswahl`, Logo) öffnen kein Fenster: Die nächste
  Antwort `Datei:<Name>` wählt eine Datei (ohne Laufwerk im Ordner `Testlauf\Dateien`), sonst gilt die
  erste passende Datei dort bzw. der Ordner selbst (`Testlauf_Datei`). Das Paket enthält
  `Dateien\Testdokument.pdf`.
- Dialogformulare (`Dialog_öffnen`) öffnen sich als normales Fenster; die nächste Antwort ist die
  Schaltfläche, die geklickt wird (z. B. `Button_OK`), sonst wird das Fenster geschlossen.
  `Programm_starten` (statt `Shell`) protokolliert den Aufruf nur.

## Ordner
Standard ist `<Ordner der Datenbank>\Testlauf`, z. B. `C:\Munus\Testlauf`:
- `Testlauf.ini` – lokale Einstellungen (nicht ins Repository): `Benutzer_ID`, `Kennwort`,
  `Wartezeit_ms`, `Beenden`, optional `Raster`, `Maildomain`, `Mails_max`, `Echtdaten_erlaubt`.
  Die Datei enthält das Kennwort im Klartext: nur in einem Ordner ablegen, den ausschließlich
  der Entwickler lesen kann.

## Schutz echter Daten
Der Testlauf legt Datensätze an, ändert und löscht sie. Er startet deshalb nur für Benutzer mit
Entwicklerrechten. Auf einer Datenbank, die nicht als Schulung/Test eingestellt ist
(Datenbankeinstellungen, Nutzungsart 90), startet er zusätzlich nur mit `Echtdaten_erlaubt=ja`
in `Testlauf.ini`. Wird der Start abgelehnt, steht der Grund in `Testlauf_abgelehnt.txt` im
Testlauf-Ordner.
- `Testraster.csv` – Raster
- `Lauf_JJJJ-MM-TT_hhmm\` – je Lauf: Screenshots (`<Nr>_<Bereich>_<Formular>_<Reiter>.png`),
  `Protokoll.csv`, `Übersicht.html` (alle Bilder nach Bereich und Formular, darunter Fehler
  und Meldungen des Schritts), `Stand.txt` (letzter erledigter Schritt), `Fertig.txt`
- `Dateien\` – Testdateien für die Dateiauswahl; `Dateien\Vorlagen\` wird beim Start in den Ordner
  `Vorlagen` neben dem Frontend kopiert, soweit die Dateien dort fehlen (z. B. die Wordvorlage
  `Freizeitticket_1001.dotx` für das externe Freizeitticket der Testfreizeit, erzeugt mit
  `freizeitticket_vorlage.py`; `Kalender_Import.xlsx` für den Kalenderimport, erzeugt mit `kalender_import_test.py`)

## Zählung
Am Ende stehen im Protokoll und in der Übersicht die Summen des ganzen Laufs, auch über Neustarts
hinweg: **Schritte mit Fehlern** (ein Schritt zählt einmal, egal wie viele Fehler er meldet),
**Abstürze** von Access (Ergebnis `Absturz`, getrennt von den Fehlern) und **Meldungen**
(beantwortete Meldefenster und Eingaben).

## Start
- Von Hand nach der Anmeldung, im Direktfenster (Strg+G):
  - `? Testlauf_starten(True)` – neuer Lauf
  - `? Testlauf_starten()` – setzt einen abgebrochenen Lauf nach dem letzten erledigten Schritt fort
    (endete der Lauf mitten in einem Schritt, z. B. durch einen Absturz von Access, wird dieser
    Schritt als `Absturz` vermerkt und übersprungen; `Laufend.txt` enthält den begonnenen Schritt)
- Nachts über die Windows-Aufgabenplanung:
  `"C:\Program Files\Microsoft Office\root\Office16\MSACCESS.EXE" "C:\Munus\Munus.accdb" /x Testlauf`
  Das Makro meldet den Benutzer aus `Testlauf.ini` an, führt den Lauf aus bzw. setzt ihn fort
  und beendet Access bei `Beenden=ja`. Die Sitzung darf dabei nicht gesperrt sein
  (Bildschirmschoner und Sperre aus), sonst werden die Screenshots schwarz.
- Während des Laufs Maus und Tastatur nicht benutzen.
- Mit Wächter (empfohlen für lange Läufe): `Testlauf_Waechter.ps1` startet Access mit dem Makro
  `Testlauf`, startet es nach einem Absturz oder nach 10 Minuten ohne neuen Schritt neu und
  endet, wenn der Lauf fertig ist:
  `powershell.exe -ExecutionPolicy Bypass -File Testlauf_Waechter.ps1 -Datenbank "C:\Munus\Munus.accdb"`
  Bei einem Neustart werden alle Access-Instanzen beendet. Abstürze von Access zeigt die
  Windows-Ereignisanzeige (Windows-Protokolle, Anwendung, Ereignis 1000, „MSACCESS.EXE“ mit
  fehlerhaftem Modul).

## Raster
Spalten: `Nr;Bereich;Formular;Aktion;Aufruf;Parameter;Steuerelement;Wert;Antworten;Bild;Freigabe;Bemerkung`

| Aktion | Bedeutung |
|---|---|
| `Prozedur` | `Application.Run Aufruf` mit den Parametern (mit `|` getrennt; ganze Zahlen als Zahl, `Nothing` für das Menüband-Steuerelement) |
| `Formular` | Formular öffnen |
| `Klick` | Klick-Ereignis `Aufruf` des Formulars auslösen wie ein Benutzer (`Steuerelement` = Schaltfläche; ausgeblendete oder gesperrte Schaltflächen und solche auf ausgeblendeten Reitern werden nicht ausgelöst) |
| `Reiter` | Seite `Wert` des Registers `Steuerelement` zeigen (wie ein Klick) |
| `Bericht` | `Berichterstellung` mit den Parametern (Ausgabeart 0 = Vorschau) |
| `Schließen` | Formular schließen; mit Steuerelement `Berichte` alle Berichte |
| `Wert` | Steuerelement auf `Wert` setzen wie eine Auswahl des Benutzers (`{Jahr}`, `{Heute}`) |
| `Eingabe` | wie `Wert`, danach das Ereignis „Nach Aktualisierung“ des Feldes (wie eine Eingabe des Benutzers) |
| `Prüfen` | gespeicherten Wert prüfen: `SPLookup(Steuerelement, Aufruf, Parameter)` muss `Wert` ergeben (z. B. `COUNT(*)`) |
| `Warten` | `Wert` Millisekunden warten |
| `Bild` | nur Screenshot |
| `Webseite` | Seite `Parameter` abrufen; sie muss den Text `Wert` enthalten (mit `!` davor: nicht enthalten); Seite als `<Nr>_Web_0.html` im Laufordner |
| `Webformular` | mehrseitiges Webformular ab `Parameter` ausfüllen und absenden wie ein Browser (wie `tools/test/anmeldung.py`); `Wert` = Angaben `Feld=Wert`, mit `|` getrennt; leere Standardfelder (Name, Anschrift, Geburtsdatum, E-Mail an die Testdomain) werden gefüllt, Zustimmungen gesetzt; jede Seite als `<Nr>_Web_<Seite>.html`, Fehlermeldungen des Formulars im Protokoll |

Steuerelemente in Unterformularen werden als `Unterformular.Feld` angegeben (für `Klick`,
`Wert`, `Eingabe`). Platzhalter in `Parameter` und `Wert`: `{Jahr}`, `{Heute}`,
`{ID:Feld,Tabelle,Kriterium}` (größter Wert, z. B. die ID eines im Lauf angelegten Datensatzes),
`{Wert:Feld,Tabelle,Kriterium}` (Wert eines Feldes, z. B. ein Link), `{Mail:name}` (`name@<Maildomain>`).
Statusmeldungen, die mit „Fehler“ beginnen, zählen als Fehler.

`Freigabe = nein` überspringt den Schritt (wird protokolliert). Die Nummern sind in
Zehnerschritten vergeben, damit sich Schritte von Hand einfügen lassen. Neu erzeugen:
`python3 -I tools/testlauf/raster.py` (überschreibt Änderungen von Hand).

## Stufen
1. **Durchlauf** (umgesetzt): alle Menüs mit Testdatensatz öffnen, alle Reiter zeigen, die
   Vorschau-Schaltflächen der Berichte anklicken, jeweils mit Screenshot. Die Klick-Ereignisse
   der Formulare sind dafür öffentlich (`ereignisse_oeffentlich.py`); neue Klick-Ereignisse
   ebenfalls als `Public Sub` anlegen.
2. **Systematische Testdaten** (umgesetzt): Datensätze für alle Menüs und je Testfall eine
   Anmeldung, bei der die sonst gesperrten Formbriefe erscheinen (Warteliste, Storno, offene
   Beträge, Events, Elternbestätigung, Mitarbeiter); `sql-server/daten/munus_testdaten.sql`,
   für bestehende Datenbanken `munus_testdaten_stufe2.sql`. Ausgeblendete Reiter und gesperrte
   Schaltflächen ergeben einen Hinweis, aber kein Bild.
3. **Aktionen** (Anlegen/Ändern/Löschen, Verknüpfungen, Mailversand und Online fehlerfrei gelaufen): `Szenarien.csv` (von Hand gepflegt, Spalten wie das Raster ohne `Nr`
   und `Freigabe`) hängt `raster.py` an das Raster an. Erste Abläufe: Verband, Kalender, Person,
   Gemeinde jeweils anlegen, ändern, übernehmen, ändern und abbrechen bzw. löschen, mit Prüfung
   in der Datenbank. Datensätze heißen „Testlauf …“; Reste nach einem Abbruch entfernt
   `sql-server/daten/testlauf_aufraeumen.sql`. Nur diese Schritte: `? Testlauf_starten(True, "Aktionen*")`.
   Dazu Verknüpfungen der Person mit Gemeinde, Verband und Jugendring. Jeder Bereich prüft zuerst, dass
   keine Reste eines früheren Laufs vorhanden sind.
   Mailversand („Aktionen Mailversand“, nur diese Schritte: `? Testlauf_starten(True, "Aktionen Mail*")`):
   in jedem Menü alle Schaltflächen „E-Mail mit PDF ohne Vorschau“ (von `raster.py` erzeugt), dazu
   Mails an Teilnehmer, Bezugspersonen und Mitarbeiter einer Freizeit und an Mitarbeiter und Vorstand
   des Verbands (`Szenarien.csv`).
   Online („Aktionen Online“, `? Testlauf_starten(True, "Aktionen Online")`): Katalogwerte und
   Datenbankeinstellungen online stellen, Freizeit 1001 online stellen, Anmeldeformular auf dem
   Testwebspace prüfen, Testanmeldung „Testlauf, Paula“ absenden, Anmeldungen einlesen, im Import Menü
   öffnen (Übernahme folgt), Freizeit entfernen und wieder online stellen.
   Dateien („Aktionen Dateien“): Dokument zur Freizeit hochladen und löschen, Speicherpfad im
   Benutzermenü wählen (nicht speichern).
   Kalender („Aktionen Kalender“): Eintrag mit Typ, Ort und Uhrzeiten anlegen, Person verknüpfen und
   lösen, Termine aus `Dateien\Kalender_Import.xlsx` einlesen (zweites Einlesen ohne Doppelte), Filter
   im Hauptmenü, Reiter Termine im Person Menü, Testeinträge löschen; wöchentliche Serie mit
   Ende nach Anzahl, einen Termin herauslösen und löschen (Ausnahme), Serie löschen; Geburtstag einer
   Person in der Terminliste („in Kalender“); Termine aus Outlook einlesen: `Testlauf_Kalender_PST` legt
   dafür `Dateien\Testlauf_Kalender.pst` mit Testterminen an (Outlook muss eingerichtet sein; die Datei wird
   nur kurz in Outlook eingebunden), dann Import mit Serie, Ausnahmen, Kategorie, Teilnehmer und einer Person
   für alle Termine, zweites
   Einlesen ohne Doppelte, Löschen.
   Qualifikationen („Aktionen Qualifikationen“): bei Sara Vorlage (4009) ein Führungszeugnis und eine
   Qualifikation (Juleica-Inhaber) anlegen, ausfüllen (Hinweistext „Testlauf“), in Munus und – wenn der
   Verband zentral austauscht – in der Zentraldatei prüfen, Abgleich, Menüs und Berichte, löschen.
   Weiter: Übernahme im Import Menü, Rückmeldung eines Gemeindemitarbeiters, Mailversand an Testadressen (Domain in `Testlauf.ini`),
   Dateiauswahl und Dialogfenster.

## Handbuch
Der Testlauf liefert auch die Bildschirmfotos für das Handbuch. `Handbuch.csv` (von Hand gepflegt,
Spalten wie `Szenarien.csv`) enthält die Zustände, die der übrige Lauf nicht zeigt (Menüband-Reiter,
Such- und Neu-Ansichten der Unterformulare, Infofenster, Dialoge); `raster.py` hängt sie als Bereiche
„Handbuch …“ an. Zusätzliche Aktion `Menüband`: Reiter `Steuerelement` des Menübands zeigen
(`tab_ver1` bis `tab_ver4`), das Bild zeigt dann das ganze Access-Fenster.

Einstellungen in `Testlauf.ini` für den Handbuchlauf:

| Schlüssel | Wert | Wirkung |
|---|---|---|
| `Bildausschnitt` | `Formular` | nur das aktive Formular bzw. der Bericht wird aufgenommen; `Steuerelemente.csv` im Laufordner enthält je Bild die Lage aller sichtbaren Steuerelemente in Pixeln (für Ausschnitte) |
| `Meldungsbilder` | `ja` | Meldefenster und Eingaben werden wirklich angezeigt, aufgenommen (`<Bild>_Meldung<n>.png`) und mit der Antwort aus dem Raster geschlossen; Dialogformulare werden vor dem Klick aufgenommen (`<Bild>_Dialog<n>.png`), Statusmeldungen im Menüband als `<Bild>_Status.png` |
| `Mails_speichern` | `ja` | jede Mail als `<Bild>_Mail<n>.html` (Empfänger wie in der Datenbank, Betreff, Text) |
| `Mails_max` | `0` | keine Mail versenden |

Mit `Meldungsbilder=ja` wird beim Start der Navigationsbereich ausgeblendet.

Ablauf:
1. Testdaten einspielen (alle Mailadressen auf `example.org`); in einer bestehenden Datenbank
   zusätzlich `sql-server/daten/munus_testdaten_handbuch.sql` (Konto, Beziehung, Qualifikation und
   Führungszeugnis für Robin Beispiel, eine Gruppe zur Freizeit 1001; mehrfach ausführbar).
2. `Testlauf.ini` wie oben ergänzen, Lauf mit dem Wächter oder `? Testlauf_starten(True)`;
   nur die Handbuchschritte: `? Testlauf_starten(True, "Handbuch*")`.
3. Den Laufordner (Bilder, `Steuerelemente.csv`, Mails, `Protokoll.csv`, `Übersicht.html`) als ZIP
   für die Bilder des Handbuchs weiterverwenden.


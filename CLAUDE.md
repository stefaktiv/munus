# Hinweise für Claude

Arbeitsweise und Regeln für Änderungen an Munus (auch für Claude Code).

## Sprache
- Alle Texte auf Deutsch.
- **Generisches Maskulinum**, kein Gendern: Teilnehmer, Mitarbeiter, Gemeindemitarbeiter,
  Benutzer usw.
- Keine Partizipformen (Teilnehmende, Mitarbeitende), keine Doppelnennungen
  (Teilnehmerinnen und Teilnehmer), keine Sonderzeichen-Formen (Teilnehmer*innen,
  Teilnehmer:innen, Teilnehmer/in).
- Gilt für Antworten im Chat, Dokumentation, Code-Kommentare, Meldungs- und
  Oberflächentexte sowie Beispieldaten.

## Begriffe
- **Verband**, Präfix **VER** (Tabelle `Verbände`, Spalte `VER_ID`, Formular „Verband Menü“).
  Jugend- und Erwachsenenverbände stehen gemeinsam in `Verbände`; die Art des Verbands
  (`VER_Art`) kommt aus Katalog 42 („Art des Verbands“, z. B. 10 Jugendverband,
  20 Erwachsenenverband).
- **Jugendring**, Präfix **JUR** (Tabellen `Jugendringe`, `PersJUR`, `GmdJUR`, Formular
  „Jugendring Menü“). Ebenen ausgeschrieben (Kreis-, Stadt-, Bezirks-, Landesjugendring,
  Katalog 37). Keine Kürzel oder Namen eines bestimmten Landesjugendrings und keine
  regionalen Musterwerte (Bezirke heißen z. B. Nord, Süd).
- Untergliederungen eines Verbands heißen **Arbeitsbereich** (`PersVER_Arbeitsbereich`,
  Katalog 6), Funktionen kommen aus Katalog 7.
- Katalogwerte grundsätzlich über die Katalogverwaltung pflegen, nicht fest im Code.
- In Bezeichnern und in Access-Beschriftungen das Kürzel, in Kommentaren, Dokumentation,
  Mail- und Webtexten ausgeschrieben.
- Keine Begriffe, Namen oder Kürzel eines bestimmten Verbands oder Jugendrings.

## Bearbeiter (angelegt/geändert durch)
- Bearbeiterspalten der Munus-Datenbank speichern die **Benutzer-ID** (`int`), Prozeduren erhalten
  `@intBenutzer_ID`, Access übergibt `TempVars("Benutzer_ID").Value`. Nie den Namen übergeben.
- Zusätze zu einer Änderung (automatischer Vorgang usw.) gehören in `<Präfix>_Änderungshinweis`
  bzw. `@strÄnderungshinweis`, nicht an den Namen.
- Anzeige: SQL `dbo.Benutzer_Name(<ID>)`, Access `Benutzer_Klartext(<ID>)` (in `Formular_füllen`
  automatisch). Die Zentraldatei speichert weiterhin Namen.

## Sicherheit und Datenschutz
- Das Repository wird veröffentlicht. **Keine echten Daten** hinein: keine Namen,
  Adressen, Datenbanknamen, Logins, Passwörter, Schlüssel, Mailadressen (außer
  `example.org`), Verbandsbezüge oder Datenexporte.
- **Funde nie im Klartext ausgeben**, sondern nur mit Datei, Zeile, Art und maskierter
  Probe (erste zwei Zeichen, dann `***`). Das gilt auch für Bezeichner in eckigen Klammern.
- Exporte des Nutzers (SQL-Server-Daten, Access) nur maskiert sichten, z. B. mit
  `tools/sqlserver/zeige.py`, und in einem eigenen Ordner außerhalb des Repositorys bzw.
  in `daten-export/` (ignoriert) ablegen.
- Zugangsdaten in der Git-Historie nur melden, nicht selbst reparieren.
- Nie einchecken: echte `DBConnect.inc.php`/`verbandinfo.php`, `.accdb`-Dateien, Datensicherungen.

## Dateiformate
| Dateien | Kodierung |
|---|---|
| `access-export/module/*.bas` | Windows-1252, CRLF (Git speichert intern UTF-8) |
| `access-export/formulare`, `berichte`, `makros` | UTF-16 LE mit BOM, CRLF |
| `docs/MunusZugang.bas`, `docs/MunusImport.bas` | nur ASCII, CRLF |
| `sql-server/**/*.sql` | UTF-8 mit BOM, CRLF |
| `web-online/`, `sql/` | UTF-8 |

Access-Dateien mit Python bearbeiten (bytes lesen, `cp1252` bzw. `utf-16-le`), jede
Ersetzung zählen und vor dem Commit den Git-Round-Trip prüfen.

## Fehlerbehandlung (VBA)
Jede Prozedur, in der ein Fehler auftreten kann, nutzt dasselbe Muster und dieselbe Routine
(Beschreibung im Kopf von `Fehlerbehandlung_Modul.bas`):
```vba
On Error GoTo sprFehler
   ...
Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("<Modul>", "<Routine>")
```
- `<Modul>` ist der Name des VBA-Moduls, bei Formularen `Form_<Name>`, bei Berichten
  `Report_<Name>`; `<Routine>` der Prozedurname. Funktionen mit Rückgabe Wahr/Falsch setzen
  im Fehlerfall `<Name> = False`.
- `On Error Resume Next` nur dort, wo ein Fehler fachlich erwartet wird, mit Kommentar
  („Bewusst ohne Fehlermeldung: …“); danach `On Error GoTo sprFehler`, nicht `On Error GoTo 0`.
- Meldefenster nur über `Meldung` (statt `MsgBox`) und `Eingabe` (statt `InputBox`) aus
  `Testlauf_Modul`, damit der automatische Testlauf nicht stehen bleibt
  (`tools/testlauf/README.md`). Klick-, Doppelklick- und „Nach Aktualisierung“-Ereignisse in
  Formularen als `Public Sub` anlegen, damit der Testlauf sie auslösen kann.
- E-Mails nur mit `If Testlauf_Mail(oMail) = True Then oMail.Send` versenden und statt
  `oMail.Display` `Mail_anzeigen oMail` aufrufen (im Testlauf Versand an die Testdomain).
- Datei- und Ordnerauswahl nur über `Dateiauswahl` bzw. `Ordnerauswahl` (im Testlauf ohne Fenster),
  Dialogformulare über `Dialog_öffnen` (statt `acDialog`), Berichte im Dialog mit `Fenstermodus()`,
  externe Programme über `Programm_starten` (statt `Shell`).
- Aufrufart (ansehen/ändern/erstellen) zur Laufzeit nur über `Aufrufart_Menü(Me)` (Merker
  `Aufrufart` im Menü) lesen, nicht über `intPersonAufrufart` usw.; diese globalen Variablen
  werden abgelöst.
- Ohne eigene Behandlung bleiben nur Prozeduren, die ausschließlich Routinen mit eigener
  Behandlung aufrufen, und kleine Hilfsfunktionen in Modulen (Fehler geht an den Aufrufer).

## Ablauf bei Änderungen
1. Ursache klären, Plan vorlegen, Freigabe abwarten.
2. Umsetzen. Bei Access: Paket mit `tools/access_paket.py` bauen. Bei SQL Server:
   Aufbauskripte neu erzeugen und für bestehende Datenbanken ein Änderungsskript
   bereitstellen.
3. Commit und Push auf `main`.
4. Der Nutzer testet in Access, SSMS und auf seinem Webspace. **Hier gibt es weder Access
   noch SQL Server**; nur PHP und MySQL lassen sich lokal testen (siehe
   `tools/README.md`).

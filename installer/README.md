# Installationsprogramm für Munus

`munus_setup.nsi` erzeugt mit [NSIS](https://nsis.sourceforge.io) 3 ein Installationsprogramm
(`Munus-Setup.exe`). Es richtet das Access-Frontend auf einem Arbeitsplatzrechner ein. Den
SQL Server und die Onlinekomponente installiert es nicht.

## Was installiert wird

| Bestandteil | Vorauswahl | Inhalt |
|---|---|---|
| Munus | immer | `Munus.accde`, `Update.accde`, Begleitdateien (falls vorhanden), Ordner `Anmeldungen`, `Dokumente`, `Vorlagen`, Schreibrechte für alle Benutzer, vertrauenswürdiger Speicherort, Startmenü |
| Schulungsdatenbank | ja | nur wenn beim Übersetzen vorhanden; Unterordner `Schulung` mit eigener Verknüpfung |
| ODBC Driver 18 for SQL Server | ja | wird übersprungen, wenn er schon installiert ist; das Installationsprogramm von Microsoft zeigt dabei seine Lizenzbedingungen an (bei `/S` gelten sie als angenommen); ohne beigelegtes Paket öffnet sich auf Wunsch die Downloadseite von Microsoft |
| Barcode-Schrift | ja | Libre Barcode 39 aus `docs/schriften/` (SIL Open Font License), für alle Benutzer |
| Verknüpfung auf dem Desktop | ja | für alle Benutzer |
| Verknüpfung „Komprimieren und reparieren“ | ja | im Startmenü, mit dem gefundenen `MSACCESS.EXE` und `/compact` |
| Hibiscus Online-Banking | nein | öffnet nur die Internetseite von Hibiscus, siehe unten |

- **Lizenz:** Zuerst erscheint die Lizenz von Munus (GNU AGPL 3.0), die der Benutzer
  annimmt. Sie liegt danach als `LICENSE.txt` im Programmordner.
- **Standardordner:** `C:\Munus` (änderbar). Bei einer erneuten Installation schlägt das
  Programm den bisherigen Ordner vor.
- **Erneute Installation:** Ist `Munus.accde` schon vorhanden, fragt das Programm, ob sie
  ersetzt werden soll. Beim Ersetzen gehen die lokalen Verbindungseinstellungen verloren.
  Bei einer stillen Installation (`/S`) bleibt die vorhandene Datei erhalten.
- **Vorlagen** (`.dotx`, `.xltx`, `.xlsx`) werden nie überschrieben, weil sie angepasst sein
  können.
- **Vertrauenswürdiger Speicherort:** Er gilt für Access ab Office 2016 bzw. Microsoft 365
  (Version 16.0) mit Unterordnern. Der angemeldete Benutzer erhält ihn sofort. Alle anderen
  Benutzer erhalten ihn bei ihrer nächsten Windows-Anmeldung über Active Setup: Windows spielt
  dann einmalig `Munus_Speicherort.reg` aus dem Programmordner ein. Office 2013 wird nicht
  mehr berücksichtigt.
- **Administratorrechte:** Das Programm braucht sie für den Treiber, die Schrift und die
  Schreibrechte.

## Dateien bereitstellen

Datenbankdateien und das Treiberpaket kommen nicht ins Repository. Sie werden vor dem
Übersetzen in den Ordner `installer/lokal/` gelegt, den Git ignoriert:

```
installer/lokal/
  Munus.accde                        Pflicht
  Update.accde                       empfohlen (ohne sie keine Updates aus Munus heraus)
  msodbcsql_x64.msi                  optional: ODBC Driver 18 for SQL Server, x64
  Schulung/Munus.accde               optional: Schulungsdatenbank
  Schulung/Update.accde              optional
  Dateien/Handbuch_Munus.pdf         optional
  Dateien/Vertragsunterlagen.pdf     optional
  Dateien/Serienbrief.xltx           optional
  Dateien/Vorlage_Datenimport_Mitarbeiter.xlsx      optional
  Dateien/Verband offizielles Schreiben.dotx        optional, sonst ../vorlagen/
  Dateien/Verband Fahrtkostenabrechnung.dotx        optional, sonst ../vorlagen/
```

Optionale Dateien werden nur eingepackt, wenn sie beim Übersetzen vorhanden sind. Fehlt
`Munus.accde`, bricht `makensis` mit einer Meldung ab.

**Treiberpaket:** Die Datei `msodbcsql.msi` (x64) von der Downloadseite von Microsoft
herunterladen und als `msodbcsql_x64.msi` ablegen. Nach meinem Kenntnisstand enthält
das x64-Paket auch den 32-Bit-Treiber, den ein 32-Bit-Access braucht. Das ist noch nicht
geprüft, bitte beim ersten Test kontrollieren: Das Programm gilt den Treiber nur als
vorhanden, wenn beide Varianten eingetragen sind. Auf Rechnern mit
32-Bit- oder ARM-Windows installiert das Programm das Paket nicht, sondern bietet die
Downloadseite an.

## Übersetzen

Unter Windows NSIS 3 installieren, dann im Ordner `installer`:

```
makensis munus_setup.nsi
```

Unter Linux geht das ebenso (`apt install nsis`).

Einstellungen beim Übersetzen (`/D…`, vor dem Skriptnamen):

| Einstellung | Vorgabe | Zweck |
|---|---|---|
| `LOKAL` | `lokal` | Ordner mit den Dateien, z. B. `lokal\Beispiel` für eine eigene Fassung |
| `VERBAND` | – | Name im Fenstertitel, z. B. `Musterjugendverband` |
| `OUTFILE` | `Munus-Setup.exe` | Name des Installationsprogramms |
| `VERSION` | `1` | Versionsnummer in der Systemsteuerung |
| `HIBISCUS_URL`, `ODBC_URL` | Internetseiten | Ziel der Links |

Beispiel für einen eigenen Verband (ersetzt die früheren `Setup-<Verband>.nsi`):

```
makensis /DLOKAL=lokal\Beispiel /DVERBAND="Musterjugendverband" /DOUTFILE=Munus-Setup-Beispiel.exe munus_setup.nsi
```

Das Programm ist nicht digital signiert. Windows SmartScreen warnt deshalb beim ersten Start.

## Verteilen

Munus bietet das Installationsprogramm im Menüband zum Herunterladen an (*Installationsprogramm*,
`Download_Installationsprogramm`). Es liegt dafür in der Tabelle `Frontendspeicher` mit
`FE_Typ = 8` (Katalog 40 „Installer“).

## Hibiscus

Hibiscus (Onlinebanking) wird mit Jameica installiert und häufig aktualisiert. Es wird
deshalb nicht mitgeliefert. Der Bestandteil öffnet auf Wunsch die Internetseite von Hibiscus,
von der die aktuelle Version geladen wird. Ob es eine feste Downloadadresse für die jeweils
neueste Fassung gibt, ist noch nicht geprüft. Gibt es eine, kann das Programm sie später
direkt laden.

## Deinstallation

`Deinstallieren.exe` im Programmordner, Startmenü oder Systemsteuerung. Entfernt werden die
Programmdateien, Verknüpfungen, der vertrauenswürdige Speicherort des angemeldeten Benutzers
und die Registry-Einträge. Erhalten bleiben:
- eigene Daten in `Anmeldungen`, `Dokumente` und `Vorlagen`,
- die Vorlagen im Programmordner,
- die Barcode-Schrift und der ODBC-Treiber, die auch andere Programme nutzen können.

Bei anderen Benutzern bleibt der Eintrag für den vertrauenswürdigen Speicherort stehen. Er
schadet nicht, weil der Ordner dann nicht mehr existiert.

## Unterschiede zum früheren Installationsprogramm

- Nur noch `.accde`, keine `.accdb`.
- ODBC Driver 18 statt SQL Server Native Client 11. Microsoft unterstützt den Native Client
  nicht mehr, und Munus verbindet sich über ODBC Driver 18.
- Nur die freie Barcode-Schrift. Lizenzpflichtige Schriften gehören nicht in ein freies
  Installationsprogramm.
- Keine VPN-Einrichtung. Das bleibt Sache des jeweiligen Verbands.
- Vertrauenswürdiger Speicherort direkt in der Registry, ohne Hilfsprogramme.
- Fehler behoben: Die Deinstallation entfernte die Schulungsdatenbank nicht. Größe und Version
  in der Systemsteuerung waren falsch. Die Verknüpfungen landeten bei einer Bestätigung mit
  einem anderen Administratorkonto in dessen Profil.

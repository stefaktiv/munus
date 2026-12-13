# Werkzeuge

Hilfsskripte für die Pflege des Repositorys. Alle Skripte werden aus dem
Repository-Wurzelordner aufgerufen und mit `python3 -I` ausgeführt.

## Access

| Skript | Zweck |
|---|---|
| `access_paket.py <zielordner>` | Baut `munus_access_update.zip`: alle Objekte aus `access-export/` (Module, Formulare, Berichte, Makros, Abfragen) in den Kodierungen, die Access erwartet (Module Windows-1252, Formulare und Berichte UTF-16), dazu `docs/MunusImport.bas` und `docs/MunusUmstellung.bas`. |
| `fehlerbehandlung/umbau.py . <module\|formulare\|alle> [--trocken]` | Vereinheitlicht die VBA-Fehlerbehandlung nach dem Muster im Kopf von `access-export/module/Fehlerbehandlung_Modul.bas` und zählt jede Änderung |
| `fehlerbehandlung/pruefe.py <module\|formulare\|alle>` | Prüft Sprungmarken, Exit-Art, Angaben in `Fehler(...)` und das Exit vor der Sprungmarke |

Wichtig: Der ZIP-Download von GitHub liefert UTF-8 und ist für `LoadFromText` ungeeignet.
Deshalb immer dieses Paket oder einen `git clone` verwenden.

## Bibeltexte (`bibeltexte/`)

`erzeugen.py <GerMenge.json>` erzeugt aus der Versauswahl `verse.txt` (366 Tage, feste
Verse für einzelne Feiertage) die Importdatei `bibeltexte_2000.txt` und
`sql-server/daten/zentral_bibeltexte.sql`. Textgrundlage ist die gemeinfreie Menge-Bibel
von 1939 (`formats/json/GerMenge.json` aus scrollmapper/bible_databases; nicht im
Repository). Die Verse werden behutsam für die Tagesanzeige angepasst
(Psalmüberschrift weg, Satzanfang groß, Satzende mit Punkt).

## SQL Server (`sqlserver/`)

| Skript | Zweck |
|---|---|
| `aufbauskript.py sql-server` | erzeugt `sql-server/munus_aufbau.sql` (Objekte nach Abhängigkeiten sortiert, Prozeduren nach Aufrufen) |
| `aufbauskript.py sql-server/zentral ../zentral_aufbau.sql "Zentraldatei"` | erzeugt `sql-server/zentral_aufbau.sql` |
| `testdaten.py .` | erzeugt `sql-server/daten/munus_testdaten.sql` (erfundene Daten, passend zu `sql/testdaten.sql`) |
| `positionen.py` | zählt die Werte der positionsgebundenen Aufrufe von `Prod_Update_Datenbankeinstellungen` gegen die Parameterliste |
| `zeige.py <datei> [von bis]` | zeigt fremde SQL-Exporte maskiert an (Datenbanknamen, Bezeichner, Texte, Mailadressen) |
| `sqldaten.py`, `tabdef.py` | Bibliotheken: INSERT-Anweisungen lesen und schreiben, Tabellendefinitionen lesen |

Nach jeder Änderung an Einzelskripten in `sql-server/` die Aufbauskripte neu erzeugen.
Für bestehende Datenbanken zusätzlich ein Änderungsskript bereitstellen
(`CREATE OR ALTER`, wiederholbar).

## Tests der Onlinekomponente (`test/`)

| Skript | Zweck |
|---|---|
| `access.py` | Test-Client für die signierten Access-Schnittstellen (unabhängige Umsetzung von `docs/zugang-hmac.md`) |
| `munus_vba.py` | 1:1-Nachbau der VBA-Funktionen aus `MunusZugang.bas` (Kodierung, URL-Zerlegung, Senden/Holen) |
| `anmeldung.py "<query>"` | durchläuft das Anmeldeformular wie ein Browser |
| `app_formular.py` | App-Anbindung von `formular.php`: GET und POST, Vorbelegung, Hinweis, Mitarbeitercode, Bremse (braucht die Testdaten und `mysql` für `munus_test`) |
| `app_pwa.js`, `app_pwa_sicherung.js` | Playwright-Durchläufe der Web-App `web-online/app/` (Verbände, Personen, Filter, Anmeldung, Sicherung, Kalender); `node tools/test/app_pwa.js` |

Testumgebung (lokal, Beispiel):
1. MySQL 8 oder MariaDB, Datenbank anlegen, `sql/schema.sql` und `sql/testdaten.sql`
   einspielen.
2. `web-online/` in einen Testordner kopieren; dort `config/DBConnect.inc.php` und
   `config/verbandinfo.php` aus den Mustern anlegen, mit `$VER_HMAC_Schluessel` =
   `0123456789abcdef` × 4 (wie in `access.py`), `$VER_HMAC_nur_HTTPS = false`,
   `$VER_Email_DNS_Pruefung = false`.
3. `php -S 127.0.0.1:8088 -t <testordner>` starten, für Mails z. B.
   `python3 -m aiosmtpd -n -l 127.0.0.1:2525`.
4. Testaufrufe, z. B. in Python: `import access; access.aufruf("persgmdexport.php")`.

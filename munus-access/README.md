# munus
Munus – die offene Gemeindedatenbank / the open church database. Legacy-Version (Access, MS SQL Server, PHP/MySQL) für Kirchen, Gemeinden und christliche Jugendarbeit.

## Stand

Munus 1 ist die erste veröffentlichte Fassung (06.12.2026). Access-Frontend,
SQL-Server-Datenbanken und Onlinekomponente sind mit einem automatischen Testlauf
geprüft. Noch nicht unter Windows getestet sind das
Installationsprogramm und der Bau der Android-App. Das Benutzerhandbuch liegt als
Word-Datei unter [`docs/Handbuch_Munus.docx`](docs/Handbuch_Munus.docx) (Stand 06.12.2026).

## Aufbau

Munus besteht aus zwei Teilen:

- **Access-Datenbank** (im Büro): Verwaltung von Personen, Gemeinden, Freizeiten,
  Anmeldungen, Newslettern und Mitarbeitern. Die Daten liegen auf einem MS SQL Server.
- **Onlinekomponente** (`web-online/`, PHP/MySQL): der öffentliche Teil im Internet. Sie
  bietet:
  - Anmeldeformulare für Freizeiten, einzeln, als Gruppe und für Mitarbeiter,
  - An- und Abmeldung von Newslettern,
  - Rückmeldungen von Gemeindemitarbeitern,
  - Bestätigungslinks.

  Die Access-Datenbank gleicht ihre Daten mit der Onlinekomponente über signierte
  HTTPS-Aufrufe ab.

| Ordner | Inhalt |
|---|---|
| `web-online/` | Onlinekomponente (PHP 8, PDO, UTF-8) |
| `web-online/config/` | Vorlagen für die Konfiguration (`*_muster.php`) |
| `web-online/app/` | Web-App „Munus Freizeitanmeldung“ (PWA, [Beschreibung](docs/app.md)) |
| `android-app/` | Android-App „Munus Freizeitanmeldung“, **experimentell, Bau noch nicht getestet** ([README](android-app/README.md)) |
| `sql/schema.sql` | Datenbankschema der Onlinekomponente (MySQL/MariaDB, utf8mb4) |
| `sql/testdaten.sql` | neutrale Beispieldaten zum Ausprobieren |
| `docs/` | Dokumentation und VBA-Module (signierte Aufrufe, Export) |
| `access-export/` | Access-Frontend als Text: Module, Formulare, Berichte, Makros, Abfragen ([README](access-export/README.md)) |
| `sql-server/` | SQL-Server-Datenbanken `[Munus]` und `[Zentraldateien]`: Aufbauskripte, Grund- und Beispieldaten ([README](sql-server/README.md)) |
| `installer/` | Installationsprogramm (NSIS) für das Access-Frontend, **noch nicht unter Windows getestet** ([README](installer/README.md)) |

## Installation in Kürze

1. Datenbank anlegen und `sql/schema.sql` einspielen, zum Ausprobieren zusätzlich
   `sql/testdaten.sql`.
2. `web-online/` auf einen Webserver mit PHP 8.1+ und HTTPS laden.
3. In `web-online/config/` aus den beiden `*_muster.php` die Dateien
   `DBConnect.inc.php` und `verbandinfo.php` erstellen und ausfüllen. Dazu gehören
   Datenbank, Organisation, SMTP und Schlüssel.
4. `formular.php?fz=1001` aufrufen und eine Testanmeldung durchführen.

Ausführlich: [`docs/installation.md`](docs/installation.md).

## Dokumentation

- [`docs/installation.md`](docs/installation.md): Installation, Konfiguration, Prüfung
- [`docs/access-inbetriebnahme.md`](docs/access-inbetriebnahme.md): Access-Datenbank mit
  SQL Server und Onlinekomponente in Betrieb nehmen, Tests
- [`docs/access-anpassungen.md`](docs/access-anpassungen.md): was in der
  Access-Datenbank angepasst werden muss
- [`docs/zugang-hmac.md`](docs/zugang-hmac.md): signierte Aufrufe (HMAC-SHA256), mit
  Testvektoren
- [`docs/MunusZugang.bas`](docs/MunusZugang.bas): VBA-Modul für signierte Aufrufe aus
  Access
- [`docs/app.md`](docs/app.md): App „Munus Freizeitanmeldung“ (Web-App und Android),
  Exporte, Mitarbeitercode, Verbandsliste

## Sicherheit

- Alle Datenbankzugriffe laufen über vorbereitete Anweisungen (PDO).
- Alle Ausgaben werden maskiert.
- Aufrufe aus Access sind mit HMAC-SHA256 signiert. Das schützt vor Wiederholung und
  Veränderung.
- Hochgeladene Dokumente werden geprüft und nur in der Datenbank gespeichert.

Zugangsdaten gehören nie ins Repository. `DBConnect.inc.php`, `verbandinfo.php`,
Datenbank-Dumps und Access-Dateien stehen in der `.gitignore`.

Sicherheitslücken bitte nicht öffentlich als Issue melden, sondern direkt an die
Betreuer des Projekts.

## Lizenz

Copyright © 2008–2026 Stefan Bauer

Munus ist freie Software: Sie können es unter den Bedingungen der
[GNU Affero General Public License, Version 3](../LICENSE) (`AGPL-3.0-only`) weitergeben und
verändern. Wer eine veränderte Fassung, etwa der Onlinekomponente, anderen über ein Netzwerk
zur Verfügung stellt, muss ihnen auch den Quelltext dieser Fassung anbieten. Munus wird ohne
jede Gewährleistung bereitgestellt.

**Widmung** (kein Bestandteil der Lizenz):
„Umsonst habt ihr's empfangen, umsonst gebt es auch.“ (Matthäus 10,8, Luther 1912)

## Lizenzen von Fremdbestandteilen

- [PHPMailer](https://github.com/PHPMailer/PHPMailer) 7.2.0 in `web-online/lib/PHPMailer/`:
  LGPL 2.1 (siehe `LICENSE` dort)
- Schrift [Libre Barcode 39](https://github.com/graphicore/librebarcode) in `docs/schriften/`:
  SIL Open Font License 1.1 (siehe `OFL.txt` dort)
- Gradle-Wrapper in `android-app/` (`gradlew`, `gradle-wrapper.jar`): Apache License 2.0
- Schaltflächenbilder in Formularen und Berichten des Access-Frontends (`access-export/`,
  kleine Symbole wie Häkchen, Pfeile, Drucker sowie Word- und Excel-Symbol): Sie stammen
  aus der Bildersammlung von Microsoft Access bzw. Office. Die Rechte liegen bei Microsoft;
  sie sind nicht Teil der AGPL. Das Menüband verweist nur auf eingebaute Office-Symbole
  (`imageMso`) und enthält keine eigenen Kopien.
- Microsoft, Access, Excel, Outlook, Word und Windows sind Marken der Microsoft Corporation;
  Munus steht in keiner Verbindung zu Microsoft.

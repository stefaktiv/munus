# Installation der Onlinekomponente

Die Onlinekomponente (`web-online/`) ist der öffentliche Teil von Munus. Sie umfasst:
- die Anmeldung zu Freizeiten,
- An- und Abmeldung von Newslettern,
- Rückmeldungen von Gemeindemitarbeitern,
- die Schnittstellen, über die die Access-Datenbank Daten abgleicht.

## Voraussetzungen

**Webserver**
- PHP 8.1 oder neuer
- PHP-Erweiterungen: `pdo_mysql`, `mbstring`, `fileinfo`, `intl` (empfohlen, für E-Mail-Adressen mit Umlauten)
- **HTTPS** mit gültigem Zertifikat. Die signierten Schnittstellen lehnen
  unverschlüsselte Aufrufe ab.

**Datenbank**
- MySQL 5.7 oder neuer bzw. MariaDB 10.3 oder neuer. Getestet mit MySQL 8.0 (mit dessen
  Standardeinstellungen, also Strict Mode und `ONLY_FULL_GROUP_BY`) und MariaDB 10.11.
- `max_allowed_packet` größer als 16 MB, weil Dokumente bis 16 MB in der Datenbank liegen

**Mailversand**
- ein SMTP-Postfach für den Versand (Bestätigungsmails)

## 1. Datenbank aufbauen

`sql/schema.sql` legt alle Tabellen neu an.

> **Achtung:** Bereits vorhandene Tabellen gleichen Namens werden dabei **gelöscht**.

```bash
mysql -h SERVER -u BENUTZER -p DATENBANK < sql/schema.sql
```

Für eine Test- oder Vorführinstallation zusätzlich neutrale Beispieldaten einspielen
(eine Freizeit, Newsletter, Katalogwerte, eine Gemeindemitarbeiterin):

```bash
mysql -h SERVER -u BENUTZER -p DATENBANK < sql/testdaten.sql
```

### Import mit phpMyAdmin (z. B. beim Webhoster)

1. Links die (leere) Datenbank auswählen.
2. Reiter **Importieren** öffnen und die Datei `sql/schema.sql` auswählen.
   - Zeichensatz der Datei: **utf-8**
   - Format: **SQL**
3. **Importieren** bzw. **OK** klicken.
4. Danach ebenso `sql/testdaten.sql` importieren, falls gewünscht.

Ergebnis prüfen:
- Links erscheinen **17 Tabellen**.
- Mit Beispieldaten enthält `Freizeiten` eine Zeile („Sommerfreizeit am See“).
- Umlaute müssen korrekt angezeigt werden.

Hinweise in gelber oder blauer Farbe wie „Unknown table“ beim ersten Import sind normal.
Sie entstehen durch `DROP TABLE IF EXISTS` in einer leeren Datenbank.

Unter **Variablen** lässt sich `max_allowed_packet` ablesen. Ist der Wert kleiner als
16 MB, lassen sich große Dokumente nicht speichern. Er kann meist nur vom Hoster
geändert werden.

Hinweise zur Datenbank:
- Zeichensatz `utf8mb4`: alle Sprachen und Emoji.
- Sie läuft im Strict Mode.
- Datenbankbenutzer: Für den laufenden Betrieb reichen die Rechte `SELECT`, `INSERT`,
  `UPDATE` und `DELETE`.

## 2. Dateien hochladen

Den Inhalt von `web-online/` in das gewünschte Verzeichnis des Webspace laden, z. B.
`https://anmeldung.example.org/`.

Wichtige Dateien und Ordner:

| Datei/Ordner | Zweck |
|---|---|
| `config/` | Konfiguration; per `.htaccess` gesperrt |
| `lib/PHPMailer/` | Mailversand (PHPMailer 7, LGPL 2.1); per `.htaccess` gesperrt |
| `.htaccess` | sperrt `*.inc.php` und Verzeichnislisten |
| `.user.ini` | Upload-Grenzen (16 MB) für Server mit PHP-FPM/CGI |

Die Sperren über `.htaccess` wirken nur bei Apache. Bei **nginx** dieselben Sperren in
der Serverkonfiguration einrichten:
- `location ~ ^/(config|lib)/ { deny all; }`
- `location ~ \.inc\.php$ { deny all; }`

Läuft PHP als Apache-Modul, gilt die `.user.ini` nicht. Dann die Upload-Grenzen in der
`.htaccess` setzen:
- `php_value upload_max_filesize 16M`
- `php_value post_max_size 20M`

## 3. Konfiguration anlegen

In `web-online/config/`:

1. `DBConnect.inc_muster.php` kopieren nach **`DBConnect.inc.php`** und die
   Datenbank-Zugangsdaten eintragen.
2. `verbandinfo_muster.php` kopieren nach **`verbandinfo.php`** und ausfüllen. Die Einträge
   gehören zu diesen Gruppen:
   - **Organisation:** Name, Anschrift, E-Mail-Adressen
   - **Adressen:**
     - `$VER_Webseite_Anmeldung`: Adresse dieses Verzeichnisses, ohne `/` am Ende
     - Reisebedingungen, Impressum (`$VER_Impressum`, erscheint im Fuß jeder Seite)
     - Datenschutzerklärung (`$VER_Datenschutzerklaerung`): Adresse der eigenen Erklärung;
       leer lassen, um das Muster `datenschutz.php` zu verwenden
     - Quelltext (`$VER_Quelltext`): Wer Munus verändert betreibt, trägt hier die Adresse
       seines eigenen Quelltexts ein (AGPL-3.0, Abschnitt 13)
   - **Datenschutz-Muster:** `$VER_Vertreter`, `$VER_Datenschutzbeauftragter`,
     `$VER_Aufsichtsbehoerde`, `$VER_Datenschutz_Zusatz`, `$VER_Datenschutz_Stand`
     (nur für `datenschutz.php`)
   - **Pauschalreise-Hinweis:**
     - `$VER_Pauschalreise_Veranstalter`, `$VER_Pauschalreise_Absicherung`
     - Leer lassen, wenn kein Hinweis nach Richtlinie (EU) 2015/2302 angezeigt werden soll.
     - Den Wortlaut rechtlich prüfen lassen.
   - **Schlüssel:** zwei verschiedene Zufallswerte erzeugen für
     - `$VER_HMAC_Schluessel` (denselben Wert in Access im Datenbankmenü, Reiter Verband,
       Feld „HMAC-Schlüssel“ eintragen)
     - `$VER_SHA_Salt`

     ```bash
     php -r "echo bin2hex(random_bytes(32)), PHP_EOL;"
     ```

   - **SMTP:** Server, Port, Verschlüsselung, Benutzer, Passwort, Absender. Der Absender
     muss zum SMTP-Konto passen, sonst landen Mails im Spam.
   - **Katalogschlüssel für Gemeindemitarbeiter:** `$VER_Kat_PGMA_Art` und
     `$VER_Kat_PGMA_Funktion`, wie in der Access-Datenbank vergeben (Standard 35 und 36)
     (siehe [`access-anpassungen.md`](access-anpassungen.md)).

`DBConnect.inc.php` und `verbandinfo.php` enthalten Passwörter und Schlüssel. Sie stehen in
der `.gitignore` und dürfen **nie** ins Repository oder an Dritte gehen.

## 4. Prüfen

1. `https://…/formular.php?fz=1001` aufrufen (mit Beispieldaten). Das Anmeldeformular
   erscheint.
2. Eine Testanmeldung mit der eigenen E-Mail-Adresse durchführen. Danach kommen zwei
   Mails an:
   - die Bestätigung an die eigene Adresse,
   - die Benachrichtigung an `$VER_Email`.
3. `https://…/config/verbandinfo.php` aufrufen. Erwartet wird **403 Forbidden**.
4. In Access `Munus_Selbsttest()` ausführen und einen signierten Testaufruf machen
   (siehe [`zugang-hmac.md`](zugang-hmac.md)).

Fehler zeigt die Onlinekomponente nie mit Details im Browser. Die Ursache steht im
PHP-Fehlerlog des Webservers; die Einträge beginnen mit `munus:`.

## 5. Access-Datenbank anpassen

Die SQL-Server-Datenbanken für Access werden mit den Skripten in `sql-server/` aufgebaut,
einschließlich Grund- und Beispieldaten. Reihenfolge und Erstanmeldung stehen in
[`sql-server/README.md`](../sql-server/README.md). Wie die Access-Datenbank danach
angebunden, eingerichtet und getestet wird, steht in
[`access-inbetriebnahme.md`](access-inbetriebnahme.md).

Was in der Access-Datenbank geändert werden muss, steht in
[`access-anpassungen.md`](access-anpassungen.md). Die wichtigsten Punkte:
- signierte Aufrufe statt `ZC=`
- UTF-8
- Aufgaben von Gemeindemitarbeitern

## App „Munus Freizeitanmeldung“

Die Web-App liegt in `web-online/app/` und wird mit den übrigen Dateien hochgeladen; sie ist dann
unter `https://…/app/` erreichbar. Einzustellen ist nur, woher sie die Verbandsliste holt
(`<meta name="munus-verbandsliste">` in `app/index.html`). Zusatzangaben und die zentrale
Verbandsliste steuern `$VER_App_Zusatzangaben_Arten` und `$VER_Verbandsliste_zentral` in
`config/verbandinfo.php`. Einzelheiten, auch zur Android-App und zum Mitarbeitercode:
[`app.md`](app.md).

## Bestehende Onlinedatenbank aktualisieren

`sql/schema.sql` enthält immer den aktuellen Stand. Änderungen nach der ersten
Veröffentlichung werden zusätzlich als Skripte für phpMyAdmin (Reiter *SQL*) bereitgestellt;
sie dürfen mehrfach laufen.

## Datenschutz und Aufbewahrung

`datenschutz.php` ist ein **unverbindliches Muster** einer Datenschutzerklärung nach der
DSGVO. Es beschreibt, was die Onlinekomponente verarbeitet, und übernimmt Name, Anschrift
und Kontakt aus `verbandinfo.php`. Vor dem Einsatz prüfen und anpassen (keine
Rechtsberatung), vor allem Hoster, Speicherfristen und weitere Zwecke. Für kirchliche
Träger gilt ggf. ein kirchliches Datenschutzgesetz (z. B. DSG-EKD oder KDG). Jede Seite
zeigt im Fuß Impressum, Datenschutzerklärung und den Link zum Quelltext.

Die Onlinekomponente ist ein Zwischenspeicher:
- Access holt Anmeldungen, Rückmeldungen und Newsletter-Änderungen ab und kennzeichnet
  sie als übernommen.
- Übernommene Rückmeldungen von Gemeindemitarbeitern werden nach 7 Tagen gelöscht.

Für die übrigen Tabellen (z. B. `Anmeldung`) sollte die Access-Datenbank übernommene
Datensätze regelmäßig löschen.

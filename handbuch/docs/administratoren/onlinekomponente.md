# Onlinekomponente

Die Onlinekomponente ist der öffentliche Teil von Munus: das Anmeldeformular, die Freizeitliste
für die App „Munus Freizeitanmeldung“, die Newsletterabos und die Rückmeldeseiten für
Gemeindemitarbeiter. Sie läuft getrennt von der Verwaltung auf einem Webspace, damit die
Verwaltung selbst nicht aus dem Internet erreichbar sein muss.

!!! info "Wer ruft wen?"

    Die Verbindung baut immer die Verwaltung auf: Sie lädt Freizeiten hoch und holt Anmeldungen
    ab. Die Onlinekomponente ruft nie die Verwaltung an. Deshalb funktioniert sie auch, wenn
    Munus auf einem NAS im eigenen Netz läuft. Personendaten liegen online nur, bis Munus sie
    abholt.

## Voraussetzungen

- Webspace mit PHP ab 8.1 und einer MySQL- oder MariaDB-Datenbank
- https mit gültigem Zertifikat
- am besten eine eigene Subdomain, z. B. `anmeldung.example.org`
- ein Postfach für die Eingangsbestätigungen (SMTP)

Die Dateien liegen im Release-Paket von Munus im Ordner `onlinekomponente/`.

## Einrichten

1. **Datenbank anlegen** und die Datei `onlinekomponente/sql/schema.sql` einspielen, z. B. mit
   phpMyAdmin des Anbieters („Importieren“).
2. **Dateien hochladen:** den Inhalt von `onlinekomponente/web/` in den Dokumentstamm der
   Subdomain.
3. **Einstellungen:** Im Ordner `config/` aus den beiden Mustern die eigentlichen Dateien
   anlegen:

    | Muster | Datei | Inhalt |
    |---|---|---|
    | `DBConnect.inc_muster.php` | `DBConnect.inc.php` | Name, Server, Benutzer und Kennwort der Datenbank |
    | `verbandinfo_muster.php` | `verbandinfo.php` | Name, Anschrift und Kontakt des Verbands, Adressen von Datenschutzerklärung, Teilnahmebedingungen und Impressum, SMTP-Zugang, zwei Schlüssel |

4. **Schlüssel erzeugen:** `$VER_HMAC_Schluessel` und `$VER_SHA_Salt` brauchen je einen langen
   Zufallswert, z. B. aus `php -r 'echo bin2hex(random_bytes(32));'` oder einem
   Kennwortprogramm (mindestens 32 Zeichen). Der erste ist der **gemeinsame Schlüssel** mit der
   Verwaltung.
5. **Verwaltung verbinden:** In der `.env` der Verwaltung (Webspace) bzw. der Einstellungsdatei
   (NAS) eintragen:

    | Eintrag | Wert |
    |---|---|
    | `MUNUS_ONLINE_ADRESSE` | Adresse der Onlinekomponente, z. B. `https://anmeldung.example.org` |
    | `MUNUS_ONLINE_SCHLUESSEL` | derselbe Wert wie `$VER_HMAC_Schluessel` |

    Auf dem Webspace danach `php artisan config:cache` ausführen, auf dem NAS den Container neu
    starten.

6. **Testen:** Unter **Verwaltung → Onlinekomponente** auf **Verbindung testen** klicken.

![Seite Onlinekomponente mit Verbindung und Protokoll der Abgleiche](../bilder/einrichtung/onlinekomponente.png){ .bild }

7. **Katalogwerte hochladen**, damit das Formular Auswahllisten wie Geschlecht und Status kennt.
   Danach stellt ihr die erste Freizeit online (Teil A, Kapitel Onlineanmeldungen).

!!! warning "Schutz der Einstellungen"

    Die Ordner `config/` und `lib/` sind mit `.htaccess` gesperrt. Läuft der Webspace nicht mit
    Apache, muss diese Sperre im Webserver nachgebildet werden; sonst wären Zugangsdaten und
    Schlüssel abrufbar. Prüfe nach dem Hochladen, dass `https://anmeldung.example.org/config/verbandinfo.php`
    nichts anzeigt.

## Weitere Einstellungen in `verbandinfo.php`

| Eintrag | Bedeutung |
|---|---|
| `$VER_Religionsabfrage` | 1 = das Formular fragt die Religion ab, 0 = nicht. Fragt nur ab, was ihr wirklich braucht. |
| `$VER_Format_Bestätigungsmails` | 1 = ausführliche Eingangsbestätigungen |
| `$VER_Email_DNS_Pruefung` | prüft, ob es zur E-Mail-Adresse einen Mailserver gibt |
| `$VER_Vertreter`, `$VER_Datenschutzbeauftragter`, `$VER_Aufsichtsbehoerde` | Angaben für die Datenschutzhinweise |
| `$VER_Pauschalreise_Veranstalter`, `$VER_Pauschalreise_Absicherung` | Angaben für den Hinweis zur Pauschalreise |
| `$VER_SMTP_…` | Postfach für die Eingangsbestätigungen; Port 587 mit `tls` oder 465 mit `ssl`; der Absender muss zum Postfach passen |

Ohne SMTP-Server verschickt die Onlinekomponente keine Mails; die Anmeldungen kommen trotzdem an.

## Die Seite Onlinekomponente

Unter **Verwaltung → Onlinekomponente** (Recht **Onlinekomponente verwalten**):

- **Verbindung testen** zeigt, ob die Verbindung steht, wie viele Freizeiten und Katalogwerte
  online sind, und die Uhrzeit des Servers. Aufrufe gelten nur 300 Sekunden; die Uhren beider
  Server müssen also ungefähr stimmen.
- **Katalogwerte hochladen** ersetzt die Auswahllisten online, z. B. nachdem ein Katalog
  geändert wurde.
- **Freizeiten aktualisieren** lädt alle Freizeiten, die online sind, erneut hoch.
- **Verbandsliste hochladen** gilt nur für die zentrale Onlinekomponente, die die Verbandsliste
  der App für alle Verbände führt.
- Das **Protokoll der Abgleiche** zeigt jeden Aufruf mit Ergebnis und Meldung.

Wie oft Munus von selbst abholt und wann vergangene Freizeiten online entfernt werden, steht
unter **Verwaltung → Einstellungen** (Kapitel Erste Einrichtung).

## Aktualisieren

Die neuen Dateien aus `onlinekomponente/web/` über die alten laden. `config/DBConnect.inc.php`
und `config/verbandinfo.php` sind nicht im Paket und bleiben deshalb erhalten.

!!! danger "Nicht spiegeln"

    Beim Hochladen nie „Dateien löschen, die nicht im Paket sind“ (Abgleich, Spiegeln)
    verwenden, sonst gehen die beiden Einstellungsdateien verloren.

## Wenn etwas nicht klappt

| Meldung oder Zeichen | Ursache und Abhilfe |
|---|---|
| „Nicht eingerichtet“ | `MUNUS_ONLINE_ADRESSE` ist leer oder der Schlüssel kürzer als 32 Zeichen. Oft wurde die `.env` nach `php artisan config:cache` geändert: erneut ausführen (ohne Kommandozeile `bootstrap/cache/config.php` löschen). |
| „Die Onlinekomponente hat den Zugang abgelehnt“ | Die Schlüssel stimmen nicht überein, oder die Uhrzeit eines Servers weicht mehr als fünf Minuten ab. |
| „Katalogwerte hochladen: …“ mit HTTP 504 | Eine ältere Onlinekomponente lädt die Werte einzeln hoch; die Dateien der Onlinekomponente aktualisieren. |
| „Diese Onlinekomponente führt keine Verbandsliste“ | kein Fehler: Nur die zentrale Onlinekomponente nimmt die Verbandsliste an. |

# Installation auf einem Webspace

Diese Anleitung führt Schritt für Schritt durch die Installation auf einem gemieteten
Webspace. Sie wurde mit dem Paket der ersten Beta-Fassung durchgespielt. Die Dateinamen enthalten die
Version, z. B. `munus-web-2.0.0-beta.7.zip`; setz in den Befehlen jeweils deine Version ein.

!!! warning "Die Verwaltung ist dann aus dem Internet erreichbar"

    Betreibe Munus auf einem Webspace nur mit **https**. Gib jedem Benutzer ein eigenes,
    langes Kennwort und sperr Benutzer, die ausscheiden, sofort. Wenn dein Anbieter es
    erlaubt, beschränke den Zugang zusätzlich auf bestimmte Adressen.

## Was du brauchst

Frag im Zweifel deinen Anbieter, ob sein Webspace das bietet:

- **PHP ab 8.4**, für den Webserver und auf der Kommandozeile, mit den Erweiterungen
  `intl`, `mbstring`, `pdo_mysql`, `zip` und `sodium`. `gd` ist nützlich: Ohne `gd` erzeugt
  Munus QR-Codes als SVG statt als Bild.
- eine Datenbank **MariaDB ab 10.6** oder **MySQL ab 8.0** mit dem Zeichensatz `utf8mb4`,
- eine **Domain oder Subdomain mit https**, deren Dokumentstamm (das Verzeichnis, das der
  Webserver ausliefert) du auf einen Unterordner stellen kannst,
- einen Zugang über **SSH**, um Befehle auszuführen, und **Cronjobs**.

Ohne SSH lässt sich Munus nicht einrichten. Dann ist ein [NAS mit Docker](nas.md) der
einfachere Weg.

!!! warning "Der Dokumentstamm muss einstellbar sein"

    Nur der Ordner `public` von Munus darf aus dem Internet erreichbar sein. Lässt sich der
    Dokumentstamm nicht auf diesen Ordner stellen, installiere Munus dort nicht: Die
    Einstellungen mit den Kennwörtern und alle Daten wären sonst aus dem Internet abrufbar.

## 1. Datenbank anlegen

Leg in der Verwaltung deines Anbieters eine neue Datenbank an. Notiere dir:

- den **Server** der Datenbank (oft `localhost` oder ein Name wie `db12345.example.org`),
- den **Port** (meist `3306`),
- den **Namen** der Datenbank,
- den **Benutzer** und sein **Kennwort**.

## 2. Paket herunterladen und hochladen

1. Lade unter **Releases** des Repositorys `stefaktiv/munus` die Datei
   `munus-web-<Version>.zip` herunter. Sie enthält alles, was Munus braucht.
2. Lade die ZIP-Datei per SFTP in dein Heimatverzeichnis auf dem Webspace, **nicht** in den
   öffentlichen Bereich.
3. Melde dich per SSH an und entpacke das Paket:

    ```bash
    unzip munus-web-2.0.0-beta.7.zip
    mv munus-web munus
    cd munus
    ```

Munus liegt jetzt im Ordner `~/munus`. Alle weiteren Befehle führst du in diesem Ordner aus.

!!! info "Wenn der Befehl `php` eine alte Fassung meldet"

    Prüfe mit `php -v`, welche Fassung die Kommandozeile nutzt. Manche Anbieter haben mehrere;
    die neue heißt dann z. B. `php8.4`. Nutze in allen Befehlen dieser Anleitung diesen Namen
    statt `php`.

## 3. Domain auf den Ordner `public` stellen

Stell in der Verwaltung deines Anbieters den Dokumentstamm der Domain auf
`~/munus/public`. Schalte für die Domain **https** ein (bei den meisten Anbietern mit einem
kostenlosen Zertifikat von Let's Encrypt).

!!! info "Passkeys brauchen https und eine feste Domain"

    Die Anmeldung mit Passkey (Windows Hello, Fingerabdruck, Handy) geht nur über https. Ein
    Passkey gilt nur für die Domain, unter der er angelegt wurde. Zieht Munus später auf eine
    andere Domain um, legt jeder Benutzer seinen Passkey neu an. Leg die Domain deshalb vorher
    gut fest.

## 4. Einstellungen in der `.env`

Leg die Datei mit den Einstellungen an und erzeuge den Anwendungsschlüssel:

```bash
cp .env.example .env
php artisan key:generate
```

Öffne dann die Datei `.env` (z. B. mit `nano .env`) und trag ein:

| Eintrag | Wert |
|---|---|
| `APP_ENV` | `production` |
| `APP_DEBUG` | `false` |
| `APP_URL` | die Adresse mit `https://`, z. B. `https://munus.example.org` |
| `LOG_LEVEL` | `warning` |
| `DB_CONNECTION` | `mariadb` oder `mysql`, je nach Datenbank |
| `DB_HOST`, `DB_PORT` | Server und Port der Datenbank aus Schritt 1 |
| `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD` | Name, Benutzer und Kennwort der Datenbank |
| `SESSION_SECURE_COOKIE` | `true` |
| `MAIL_MAILER` | `smtp`, damit Munus Mails wirklich verschickt |
| `MAIL_HOST`, `MAIL_PORT` | Server und Port des Postfachs für den Versand (meist 587) |
| `MAIL_USERNAME`, `MAIL_PASSWORD` | Zugang zu diesem Postfach |
| `MAIL_FROM_ADDRESS` | Absender der Mails, z. B. `munus@example.org` |

Die übrigen Einträge bleiben, wie sie sind. Die Onlinekomponente (`MUNUS_ONLINE_…`) richtest
du später ein. Nutzt ihr Hibiscus für das Onlinebanking, kann Munus die Umsätze direkt aus
dessen Datenbank holen; dafür trägst du später `HIBISCUS_DB_HOST`, `HIBISCUS_DB_DATABASE`,
`HIBISCUS_DB_USERNAME` und `HIBISCUS_DB_PASSWORD` ein. Ein Benutzer mit Leserecht auf die
Tabellen `konto` und `umsatz` genügt.

Schütze die Datei danach vor fremden Blicken:

```bash
chmod 600 .env
```

!!! danger "Den Anwendungsschlüssel sichern"

    In der `.env` steht der **Anwendungsschlüssel** (`APP_KEY`). Mit ihm sind besonders
    schutzwürdige Angaben verschlüsselt, z. B. Religion, Krankheiten und eingesehene
    Führungszeugnisse. Geht er verloren, sind diese Angaben nicht mehr lesbar. Bewahr eine
    Kopie der `.env` an einem sicheren Ort auf, z. B. in einem Kennwortmanager.

## 5. Datenbank einrichten und ersten Benutzer anlegen

```bash
php artisan migrate --force
```

Munus legt die Tabellen an und füllt die Grunddaten (Kataloge, Buchungsarten, Rollen und
Rechte). Musterdaten kommen dabei **nicht** hinein; die Datenbank ist bis auf die Grunddaten
leer. Den Kontenrahmen für die Buchhaltung richtest du später in Munus selbst ein.

Leg dann den ersten Benutzer an:

```bash
php artisan munus:benutzer-anlegen
```

Munus fragt nach Vorname, Nachname, E-Mail-Adresse und einem **Startkennwort** (mindestens
8 Zeichen). Dieser Benutzer bekommt die Rolle *Verwaltung* und darf alles außer der
Datensicherung (siehe unten).

Zum Schluss beschleunigst du Munus mit drei Befehlen:

```bash
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

!!! warning "Nach jeder Änderung der `.env`"

    Munus liest die `.env` nach `config:cache` nicht mehr selbst. Wenn du später etwas in der
    `.env` änderst, führ danach `php artisan config:cache` noch einmal aus. Hast du gerade keine
    Kommandozeile, lösche stattdessen die Datei `bootstrap/cache/config.php`; Munus liest die
    `.env` dann wieder bei jedem Aufruf (etwas langsamer).

## 6. Cronjob einrichten (empfohlen)

Munus erledigt einige Aufgaben selbstständig: Es löscht eingesehene Führungszeugnisse und
Krankheiten nach Ablauf ihrer Fristen, leert den Papierkorb der Personen nach 30 Tagen,
gleicht nachts mit der Zentraldatei ab und holt Anmeldungen aus der Onlinekomponente ab.

Ganz ohne Cronjob erledigt Munus die Löschfristen beim ersten Seitenaufruf eines Tages und das
Abholen nach Seitenaufrufen angemeldeter Benutzer. Den nächtlichen Abgleich mit der
Zentraldatei gibt es nur mit Cronjob, und pünktlicher ist es ohnehin. Richte deshalb, wenn
möglich, einen Cronjob ein, der jede Minute läuft:

```
* * * * * cd ~/munus && php artisan schedule:run > /dev/null 2>&1
```

Erlaubt dein Anbieter nur seltenere Cronjobs, richte stattdessen einen täglichen ein und,
wenn du die Onlinekomponente nutzt, einen zweiten, der so oft wie möglich abholt:

```
17 3 * * * cd ~/munus && php artisan munus:loeschfristen > /dev/null 2>&1
*/15 * * * * cd ~/munus && php artisan munus:abholen > /dev/null 2>&1
```

## 7. Erste Anmeldung

Ruf die Adresse von Munus im Browser auf und melde dich mit der E-Mail-Adresse und dem
Startkennwort aus Schritt 5 an. Munus verlangt sofort ein neues Kennwort.

![Profil nach der ersten Anmeldung mit dem Hinweis, das Startkennwort zu ändern](../bilder/installation/erste-anmeldung.png){ .bild }

① Munus weist darauf hin, dass das Startkennwort ersetzt werden muss. ② Trag ein neues
Kennwort ein und klick auf **Änderung speichern**. Danach siehst du die leere Übersicht.

Die Installation ist fertig. Weiter geht es mit der ersten Einrichtung in Munus.

## Datensicherung

Das Recht **Datensicherung** gehört bewusst zu keiner Rolle, auch nicht zur Verwaltung: Wer es
hat, kann alle Daten entschlüsselt herunterladen. Gib es deshalb gezielt dir selbst und
höchstens einer Vertretung, unter **Verwaltung → Benutzer** beim jeweiligen Benutzer.

- Lade in Munus unter **Verwaltung → Datensicherung** regelmäßig eine Sicherung herunter.
  Sie enthält alle Tabellen und Dateien als ZIP-Datei mit Kennwort und ist auch ohne den
  Anwendungsschlüssel lesbar. Bewahr sie außerhalb des Webspace auf.
- Sicher zusätzlich die Datenbank mit den Mitteln deines Anbieters und bewahr eine Kopie der
  `.env` auf.

## Aktualisieren

1. Erstelle eine Datensicherung.
2. Lade das neue Paket hoch und entpacke es in einen neuen Ordner, z. B. `munus-neu`.
3. Kopiere aus dem alten Ordner die Datei `.env` und den Ordner `storage` in den neuen:

    ```bash
    cp ~/munus/.env ~/munus-neu/
    cp -a ~/munus/storage/. ~/munus-neu/storage/
    ```

4. Tausch die Ordner: `mv ~/munus ~/munus-alt && mv ~/munus-neu ~/munus`.
5. Im Ordner `~/munus`:

    ```bash
    php artisan migrate --force
    php artisan config:cache
    php artisan route:cache
    php artisan view:cache
    ```

Läuft alles, kannst du den Ordner `munus-alt` nach einigen Tagen löschen. Bis dahin ist er
dein Weg zurück.

## Wenn etwas nicht klappt

| Meldung oder Verhalten | Ursache und Abhilfe |
|---|---|
| Der Browser zeigt die Dateiliste oder „Forbidden“ | Der Dokumentstamm zeigt nicht auf `~/munus/public` (Schritt 3). |
| „500 Server Error“ | In `~/munus/storage/logs/laravel.log` steht der Grund. Häufig: falsche Zugangsdaten der Datenbank in der `.env` oder `config:cache` nach einer Änderung vergessen. |
| Die Anmeldung springt immer wieder zurück | `SESSION_SECURE_COOKIE=true`, aber die Seite läuft ohne https. https einschalten. |
| `php artisan` meldet einen Syntaxfehler oder „requires PHP 8.4“ | Die Kommandozeile nutzt eine alte PHP-Fassung (siehe Kasten in Schritt 2). |

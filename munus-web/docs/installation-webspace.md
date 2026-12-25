# Installation auf einem Webspace

Munus läuft auf jedem Webspace mit PHP 8.4 und einer MySQL- oder MariaDB-Datenbank, wenn es
einen Zugang per SSH und Cronjobs gibt. Ohne SSH ist die Installation mit Docker der
einfachere Weg ([`installation-docker.md`](installation-docker.md)).

> **Sicherheit:** Auf einem Webspace ist die Verwaltung aus dem Internet erreichbar. Nur mit
> https betreiben, für jeden Benutzer ein eigenes, langes Kennwort vergeben und Benutzer, die
> ausscheiden, sofort sperren. Wo es geht, den Zugang zusätzlich auf bestimmte Adressen oder
> ein VPN beschränken.

## Was man braucht

- PHP ab 8.4 (für den Webserver und auf der Kommandozeile) mit den Erweiterungen `intl`,
  `mbstring`, `pdo_mysql`, `zip` und `sodium`; `gd` ist für QR-Codes als Bild nützlich, sonst
  gibt es sie als SVG.
- MariaDB ab 10.6 oder MySQL ab 8.0, Zeichensatz `utf8mb4`.
- Eine Domain oder Subdomain mit https, deren Dokumentstamm sich auf einen Unterordner
  einstellen lässt.
- SSH und Cronjobs.

## 1. Dateien hochladen

**Mit dem fertigen Paket:** Unter *Releases* des Repositorys `munus-web-<Version>.zip`
herunterladen. Es enthält alle Abhängigkeiten. Auf dem Webspace außerhalb des öffentlichen
Bereichs entpacken, z. B. nach `~/munus`.

**Aus dem Quelltext** (mit Composer auf dem Server):

```bash
git clone https://github.com/stefaktiv/munus.git munus-quelle
cp -r munus-quelle/munus-web ~/munus
cd ~/munus
composer install --no-dev --optimize-autoloader
php artisan filament:assets
```

## 2. Domain einrichten

Den Dokumentstamm der Domain auf den Ordner **`public`** stellen, z. B. `~/munus/public`.
Nur dieser Ordner darf aus dem Internet erreichbar sein; `.env`, `storage` und der Quelltext
liegen eine Ebene darüber.

## 3. Einstellungen

```bash
cd ~/munus
cp .env.example .env
php artisan key:generate
```

In der `.env` eintragen:

| Eintrag | Wert |
|---|---|
| `APP_ENV` | `production` |
| `APP_DEBUG` | `false` |
| `APP_URL` | Adresse mit `https://`, z. B. `https://munus.example.org` |
| `LOG_LEVEL` | `warning` |
| `DB_CONNECTION` | `mariadb` oder `mysql` |
| `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD` | Zugang zur Datenbank |
| `SESSION_SECURE_COOKIE` | `true` |
| `MAIL_MAILER`, `MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_FROM_ADDRESS` | SMTP für den Mailversand (`MAIL_MAILER=smtp`) |
| `MUNUS_ONLINE_ADRESSE`, `MUNUS_ONLINE_SCHLUESSEL` | Onlinekomponente (optional, [`onlinekomponente.md`](onlinekomponente.md)) |
| `HIBISCUS_DB_HOST`, `HIBISCUS_DB_DATABASE`, `HIBISCUS_DB_USERNAME`, `HIBISCUS_DB_PASSWORD` | Datenbank von Hibiscus für „Umsätze aus Hibiscus holen“ (optional, nur Leserecht auf `konto` und `umsatz`) |

Passkeys (Anmeldung ohne Kennwort über Windows Hello, Fingerabdruck oder Handy; einzurichten im
Profil) gehen nur über https und gelten nur für die Domain, unter der sie angelegt wurden. Zieht
Munus auf eine andere Domain um, legt jeder Benutzer seinen Passkey neu an.

Die `.env` enthält Kennwörter und den Anwendungsschlüssel (`APP_KEY`): Rechte auf 600 setzen
(`chmod 600 .env`) und eine Kopie sicher aufbewahren. Ohne den Schlüssel sind die
verschlüsselten Angaben (z. B. Religion, Krankheiten, Führungszeugnisse) nicht mehr lesbar.

**Wichtig:** Nach `php artisan config:cache` (Schritt 4) liest Munus die `.env` nicht mehr bei
jedem Aufruf. Nach jeder Änderung der `.env` deshalb erneut `php artisan config:cache`
ausführen. Ohne Kommandozeile stattdessen `bootstrap/cache/config.php` löschen; Munus liest die
`.env` dann wieder bei jedem Aufruf (etwas langsamer).

## 4. Datenbank und erster Benutzer

```bash
php artisan migrate --force
php artisan munus:benutzer-anlegen
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

Danach die Adresse im Browser aufrufen und mit dem neuen Benutzer anmelden. Das Startkennwort
muss bei der ersten Anmeldung geändert werden.

## 5. Cronjob

Munus löscht Daten nach Ablauf ihrer Fristen, gleicht nachts die Zentraldatei ab und holt
Anmeldungen aus der Onlinekomponente im eingestellten Abstand ab. Dafür jede Minute:

```
* * * * * cd ~/munus && php artisan schedule:run > /dev/null 2>&1
```

Erlaubt der Anbieter nur seltenere Cronjobs, stattdessen einmal am Tag:

```
17 3 * * * cd ~/munus && php artisan munus:loeschfristen > /dev/null 2>&1
```

und, wenn die Onlinekomponente genutzt wird, zusätzlich so oft wie möglich (z. B. alle
15 Minuten):

```
*/15 * * * * cd ~/munus && php artisan munus:abholen > /dev/null 2>&1
```

Ganz ohne Cronjob erledigt Munus beides nach Seitenaufrufen angemeldeter Benutzer: die
Löschfristen beim ersten Aufruf des Tages, das Abholen nach Ablauf des eingestellten Abstands.

Bei manchen Anbietern heißt das PHP der Kommandozeile anders, z. B. `php8.4`; dann diesen
Namen verwenden.

## Datensicherung

- In Munus unter **Verwaltung → Datensicherung** regelmäßig eine Sicherung herunterladen
  (alle Tabellen und Dateien als kennwortgeschützte ZIP-Datei).
- Zusätzlich die Datenbank mit den Mitteln des Anbieters sichern und eine Kopie der `.env`
  aufbewahren.

## Aktualisieren

1. Datensicherung erstellen.
2. Die neuen Dateien über die alten kopieren; `.env` und `storage/` bleiben, wie sie sind.
   Das Paket enthält beide nicht. Beim Hochladen nie „Dateien löschen, die nicht im Paket
   sind“ (Abgleich, Spiegeln) verwenden, sonst gehen `.env` und `storage/` verloren.
   Mit Git: `git pull` im Ordner der Quelle, dann `munus-web` wieder nach `~/munus` kopieren
   und `composer install --no-dev --optimize-autoloader` ausführen.
3. Im Ordner `~/munus`:

```bash
php artisan migrate --force
php artisan filament:assets
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

## Wenn sich der Dokumentstamm nicht einstellen lässt

Dann Munus dort nicht installieren: `.env` und `storage` lägen im öffentlichen Bereich, und
Kennwörter und Daten wären aus dem Internet abrufbar. Besser Docker oder einen anderen
Anbieter wählen.

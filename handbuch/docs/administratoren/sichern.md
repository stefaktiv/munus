# Sichern und Wiederherstellen

Eine gute Sicherung besteht aus drei Teilen. Fehlt einer, lässt sich Munus nach einem Schaden
nicht vollständig wiederherstellen.

| Teil | Webspace | NAS |
|---|---|---|
| Datenbank | Sicherung beim Anbieter oder `mysqldump` | Ordner `datenbank/` oder `mariadb-dump` |
| Dateien (Uploads, Vorlagen, Doppel) | Ordner `storage/` | Ordner `daten/` |
| Anwendungsschlüssel | `APP_KEY` in der `.env` | Datei `daten/app_key` |

!!! danger "Ohne Anwendungsschlüssel keine geschützten Angaben"

    Religion, Krankheiten und Führungszeugnisse sind mit dem Anwendungsschlüssel verschlüsselt.
    Eine Datenbanksicherung ohne den passenden Schlüssel enthält diese Angaben nur als
    unlesbaren Text. Bewahr den Schlüssel getrennt von der Datenbanksicherung an einem sicheren
    Ort auf, z. B. in einem Kennwortprogramm.

## Datenbank sichern

=== "Webspace"

    Die meisten Anbieter sichern die Datenbank selbst und bieten eine Wiederherstellung an.
    Prüfe, wie lange die Sicherungen aufbewahrt werden. Zusätzlich sicherst du über SSH:

    ```bash
    mysqldump --single-transaction -h <Server> -u <Benutzer> -p <Datenbank> > munus-$(date +%F).sql
    ```

    Lade die Datei herunter und lösche sie danach auf dem Webspace.

=== "NAS"

    Am einfachsten sicherst du den ganzen Ordner des Projekts mit der Sicherung des NAS
    (Synology: Hyper Backup) auf ein anderes Gerät. Für eine in sich stimmige Kopie hältst du
    das Projekt vorher an. Ohne Anhalten geht es mit einem Abzug der Datenbank:

    ```bash
    docker compose exec datenbank sh -c 'mariadb-dump --single-transaction -u root -p"$MARIADB_ROOT_PASSWORD" munus' > munus-$(date +%F).sql
    ```

## Datensicherung in Munus

Zusätzlich gibt es unter **Verwaltung → Datensicherung** eine Ausfuhr aller Daten: alle
Tabellen als CSV-Dateien und alle hochgeladenen Dateien in einer ZIP-Datei mit Kennwort
(AES-256, z. B. mit 7-Zip zu öffnen). Verschlüsselte Angaben sind darin lesbar, sie braucht also
keinen Anwendungsschlüssel.

![Seite Datensicherung](../bilder/einrichtung/datensicherung.png){ .bild }

- Das Recht **Datensicherung** gehört zu keiner Rolle. Gib es gezielt dir selbst und höchstens
  einer Vertretung, unter **Verwaltung → Benutzer** als Einzelrecht.
- Das Kennwort der ZIP-Datei hat mindestens 12 Zeichen. Bewahr es getrennt von der Datei auf.
- Zur Bestätigung gibst du dein Anmeldekennwort ein.
- Jede Sicherung wird dauerhaft protokolliert, und alle, die Benutzer verwalten, erhalten eine
  Mail.

!!! warning "Ausfuhr, nicht Rücksicherung"

    Munus kann diese ZIP-Datei nicht wieder einlesen. Sie ist für den Notfall gedacht, z. B.
    um Daten in eine andere Anwendung zu übernehmen oder einzelne Angaben nachzuschlagen. Für
    die Wiederherstellung brauchst du die Datenbanksicherung.

## Wiederherstellen

=== "Webspace"

    1. Lege die Datenbank beim Anbieter neu an oder leere sie.
    2. Spiel die Sicherung ein:

        ```bash
        mysql -h <Server> -u <Benutzer> -p <Datenbank> < munus-2026-12-24.sql
        ```

    3. Kopiere den gesicherten Ordner `storage/` zurück und trag in der `.env` den gesicherten
       `APP_KEY` ein.
    4. `php artisan migrate --force` und `php artisan config:cache` ausführen.

=== "NAS"

    1. Projekt anhalten (`docker compose down`).
    2. Die Ordner `daten/` und `datenbank/` durch die gesicherten ersetzen.
    3. Projekt starten (`docker compose up -d`).

    Mit einem Abzug der Datenbank statt des Ordners: Projekt starten, dann

    ```bash
    docker compose exec -T datenbank sh -c 'mariadb -u root -p"$MARIADB_ROOT_PASSWORD" munus' < munus-2026-12-24.sql
    ```

Danach meldest du dich an und prüfst Stichproben: eine Person mit Religion, eine Freizeit mit
Anmeldungen, die letzten Buchungen.

!!! tip "Probe aufs Exempel"

    Spiel eine Sicherung einmal im Jahr probehalber in eine Testinstallation ein. Erst dann
    weißt du, dass sie im Ernstfall funktioniert.

## Nach einem Update zurückschalten

Beim Aktualisieren spielt Munus Änderungen am Datenmodell ein. Eine ältere Fassung passt danach
nicht mehr unbedingt zur Datenbank. Deshalb gilt:

1. Vor jedem Update die Datenbank sichern (Webspace: `mysqldump`, NAS: Abzug oder Ordner).
2. Läuft die neue Fassung nicht, die alte Fassung wieder einsetzen (Webspace: Ordner
   `munus-alt` zurücktauschen; NAS: in der `.env` `MUNUS_ABBILD` auf die alte Fassung setzen)
   **und** die Datenbanksicherung von vor dem Update einspielen.
3. Den Fehler melden, damit er in der nächsten Fassung behoben ist.

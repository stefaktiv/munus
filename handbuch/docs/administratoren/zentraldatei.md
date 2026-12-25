# Zentraldatei

Arbeiten mehrere Verbände mit Munus, kann eine Person bei einem Verband schon ein
Führungszeugnis vorgelegt oder eine Schulung gemacht haben. Die **Zentraldatei** macht das für
die anderen sichtbar, damit niemand dasselbe zweimal vorlegen muss. Sie ist eine gemeinsame
Datenbank, in die jeder Verband meldet und aus der er übernehmen kann.

Für einen einzelnen Verband ist sie nicht nötig. Ohne Einträge in der `.env` ist sie
abgeschaltet.

## Was in der Zentraldatei steht

- **Führungszeugnisse ohne eingetragene Verurteilung:** Ausstellungs- und Einsichtsdatum.
- **Qualifikationen:** Art und Stufe als Text, Gültigkeit.
- jeweils die Kennung des meldenden Verbands.

!!! info "Keine Namen"

    Personen stehen in der Zentraldatei nur als Prüfsummen aus Nachname, Vorname und
    Geburtsdatum (HMAC-SHA-256 mit einem gemeinsamen Schlüssel). Wer eine Person nicht kennt,
    findet sie dort nicht. Hinweistexte, wer Einsicht genommen hat, und Verurteilungen gehen nie
    in die Zentraldatei.

## Voraussetzung

Alle beteiligten Verbände laufen auf **demselben Datenbankserver**, jeder mit eigener
Datenbank. Die Zentraldatei ist eine weitere Datenbank auf diesem Server, die alle erreichen.
Das passt zu einem gemeinsamen Webspace oder Server, den z. B. ein Dachverband für seine
Mitgliedsverbände betreibt. Auf getrennten NAS-Geräten lässt sich die Zentraldatei nicht nutzen.

## Einrichten

1. Eine Datenbank für die Zentraldatei anlegen und einen Benutzer, der darauf lesen und
   schreiben darf.
2. Einen gemeinsamen Schlüssel erzeugen (mindestens 32 Zeichen, z. B. mit
   `php -r 'echo bin2hex(random_bytes(32));'`). Er ist bei allen Verbänden gleich und darf
   nicht verloren gehen: Mit einem anderen Schlüssel findet Munus die gemeldeten Personen nicht
   wieder.
3. In der `.env` **jedes** Verbands eintragen:

    | Eintrag | Bedeutung |
    |---|---|
    | `ZENTRALDATEI_DB_DATABASE`, `ZENTRALDATEI_DB_USERNAME`, `ZENTRALDATEI_DB_PASSWORD` | Zugang zur Zentraldatei; Server und Port wie bei der eigenen Datenbank, sonst `ZENTRALDATEI_DB_HOST` und `ZENTRALDATEI_DB_PORT` |
    | `ZENTRALDATEI_KENNUNG` | eindeutige Kennung des Verbands, z. B. sein Kürzel |
    | `ZENTRALDATEI_SCHLUESSEL` | der gemeinsame Schlüssel |

4. Einmal die Tabellen anlegen (bei einem der Verbände genügt es):

    ```bash
    php artisan munus:zentraldatei --einrichten
    ```

5. `php artisan config:cache` ausführen.

## Melden und abgleichen

Munus meldet von selbst: beim Speichern und Löschen von Führungszeugnissen und Qualifikationen,
bei Änderung von Name oder Geburtsdatum einer Person und beim Verschieben in den Papierkorb.
Ein täglicher Abgleich in der Nacht holt nach, was so nicht erfasst wird, z. B. Löschungen nach
der Löschfrist. Dafür braucht es den Cronjob (Kapitel Installation auf einem Webspace). Von Hand:

```bash
php artisan munus:zentraldatei
```

Fehler der Zentraldatei halten die Arbeit im Verband nie auf; sie stehen im Protokoll der
Anwendung (`storage/logs/laravel.log`).

## Übernehmen

Auf den Reitern **Führungszeugnisse** und **Qualifikationen** einer Person steht dann **Aus der
Zentraldatei**, mit der Zahl der Treffer am Knopf. Munus sucht zuerst nach Nachname, Vorname und
Geburtsdatum, sonst nach Nachname und Geburtsdatum, sonst nach Nachname und Vorname.

- Führungszeugnisse werden nur angeboten, solange sie gültig sind (fünf Jahre); übernehmen darf,
  wer **Führungszeugnisse schreiben** hat. Der Hinweis nennt den Verband, der Einsicht hatte.
- Bei Qualifikationen wählst du die Art aus dem eigenen Katalog; bei gleichem Namen ist sie
  vorgewählt.
- Übernommene Einträge werden nicht wieder gemeldet.

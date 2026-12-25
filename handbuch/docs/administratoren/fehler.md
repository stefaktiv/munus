# Wenn etwas nicht klappt

Die Fehlerbilder der Installation stehen am Ende der Kapitel **Installation auf einem NAS**,
**Installation auf einem Webspace** und **Onlinekomponente**. Hier stehen die Protokolle und
Meldungen, die im Betrieb vorkommen.

## Wo Munus etwas aufschreibt

| Protokoll | Wo | Was darin steht |
|---|---|---|
| Änderungsprotokoll | **Verwaltung → Protokoll** (Recht **Protokoll ansehen**) | wer wann welchen Datensatz angelegt, geändert oder gelöscht hat, mit alten und neuen Werten |
| Versandprotokoll | **Versand → Versandprotokoll** | jede Serienmail und Anforderung mit Stand je Empfänger und Fehlermeldung |
| Abgleiche der Onlinekomponente | **Verwaltung → Onlinekomponente** | Hochladen, Abholen und Verbindungstests mit Ergebnis |
| Anwendung | Webspace: `storage/logs/laravel.log`; NAS: `daten/logs/laravel.log` oder `docker compose logs munus` | technische Fehler mit Ursache |

!!! info "Datenschutz im Protokoll"

    Das Protokoll der Anwendung enthält Fehlermeldungen, aber keine Inhalte von Personen.
    Schickst du es jemandem zur Hilfe, sieh es trotzdem vorher durch.

## Häufige Meldungen im Betrieb

| Meldung oder Verhalten | Ursache und Abhilfe |
|---|---|
| Ein Bereich fehlt in der Navigation | Dem Benutzer fehlt das Recht dafür (Kapitel Erste Einrichtung, Anhang). |
| „Zu viele Anmeldeversuche“ | Nach mehreren falschen Kennwörtern sperrt Munus kurz; nach einer Minute erneut versuchen. |
| Passkey funktioniert nicht | Passkeys brauchen https und sind an die Adresse gebunden. Nach einem Wechsel der Adresse neu anlegen. |
| Mails kommen nicht an | `MAIL_MAILER` steht noch auf `log`, oder die Zugangsdaten stimmen nicht. Testmail und Versandprotokoll prüfen (Kapitel Erste Einrichtung). |
| Eine Freizeit oder Person lässt sich nicht löschen | Es hängen Buchungen der EÜR daran; die Meldung nennt die Zahl. Solche Datensätze bleiben aus Gründen der Buchhaltung erhalten. |
| „Das Buchungsjahr 2025 ist abgeschlossen.“ | Buchungen eines abgeschlossenen Jahres werden storniert, nicht geändert (Teil A, Kapitel Buchhaltung). |
| Religion, Krankheiten oder Führungszeugnisse zeigen unlesbaren Text oder einen Fehler | Der Anwendungsschlüssel passt nicht zur Datenbank, z. B. nach einer Wiederherstellung mit falscher `.env`. Den gesicherten Schlüssel eintragen (Kapitel Sichern und Wiederherstellen). |
| Änderungen in der `.env` wirken nicht | Webspace: `php artisan config:cache` ausführen (ohne Kommandozeile `bootstrap/cache/config.php` löschen). NAS: Container neu starten. |
| Das automatische Abholen oder die Löschfristen laufen nicht | Ohne Cronjob erledigt Munus das beim ersten Seitenaufruf des Tages bzw. nach Ablauf des Abstands. Mit Cronjob prüfen, ob `php artisan schedule:run` jede Minute läuft. |

## Fehler melden

Findest du einen Fehler in Munus, beschreibe ihn möglichst genau: Was hast du getan, was hast du
erwartet, was ist passiert, welche Fassung steht unten auf jeder Seite (z. B. „Stand
2026-12-25, 47e232c“)? Schicke keine echten Personendaten mit, auch nicht auf Bildschirmfotos.

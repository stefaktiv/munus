# munus-web – Munus als Webanwendung

Munus ist eine freie Verwaltung für Gemeinden, Verbände und christliche Jugendarbeit:
Personen, Gemeinden, Verbände, Jugendringe, Freizeiten und Anmeldungen, Mitarbeiter mit
Führungszeugnissen und Qualifikationen, Finanzen, Newsletter und Kalender.

munus-web ist die Neuentwicklung als Webanwendung (Laravel, MariaDB). Sie löst munus-access
(Munus 1: Access-Frontend mit SQL-Server-Datenbank und PHP-Onlinekomponente) ab.

## Stand

In Entwicklung, noch nicht für den Echtbetrieb freigegeben. Vorhanden sind:

- Benutzer, Rechte und Rollen, Katalogverwaltung, Protokoll
- Personen mit Kontaktdaten und Beziehungen; Gemeinden, Verbände, Jugendringe und
  Organisationen mit Verknüpfungen; Recherche („Wem gehört diese Angabe?“)
- Freizeiten mit Anmeldungen, Warteliste, Absage und Stornierung, Optionen und Gruppen,
  Aktionen der Freizeit, Bestätigungen und Mahnungen
- Führungszeugnisse und Qualifikationen, auch über die Zentraldatei aller Verbände
- Buchhaltung mit EÜR, Kostenrahmen, Kalkulation, Umsätzen, Barkasse,
  Zuwendungsbestätigungen und Überweisungen (SEPA-Datei, GiroCode)
- Listen, Etiketten, Kuverts, Serienmails, Briefe, Wordvorlagen und Belegaufkleber
- Newsletter mit Abos und Abmeldelink, Kalender mit Terminen und Serien
- Datenschutz (Aussonderung, Anonymisieren, Datenauskunft), Dubletten, Datensicherung, Import
- Onlinekomponente: Anmeldungen, Bestätigungslink, Teilnehmerlisten, Newsletter,
  Rückmeldungen der Gemeindemitarbeiter
- Datenübernahme aus munus-access als Zusatzoption

## Aufbau

- **Verwaltung** im geschützten Netz, z. B. auf einer NAS; Mitarbeiter greifen von außen über
  VPN zu.
- **Onlinekomponente** getrennt auf einem Webspace: Anmeldeformulare, Newsletter,
  Rückmeldelinks. Personendaten liegen dort nur bis zur Abholung durch die Verwaltung.
- **Web-App** „Munus Freizeitanmeldung“ für Teilnehmer: Angaben bleiben nur auf dem eigenen Gerät.

## Installation

- [`docs/installation-docker.md`](docs/installation-docker.md): mit Docker, z. B. auf einer NAS
- [`docs/installation-webspace.md`](docs/installation-webspace.md): auf einem Webspace mit PHP
- [`docs/onlinekomponente.md`](docs/onlinekomponente.md): Onlinekomponente für Anmeldungen
- [`docs/uebernahme.md`](docs/uebernahme.md): Daten aus munus-access übernehmen
- [`docs/buchhaltung-start.md`](docs/buchhaltung-start.md), [`docs/drucken.md`](docs/drucken.md),
  [`docs/mails-freizeit.md`](docs/mails-freizeit.md): Hinweise zu einzelnen Bereichen

## Für Entwickler

Voraussetzungen: PHP ab 8.4, Composer, MariaDB ab 10.11 oder MySQL ab 8.0.

```bash
composer install
cp .env.example .env
php artisan key:generate
```

In der `.env` die Datenbank eintragen, dann:

```bash
php artisan migrate
php artisan munus:musterdaten --nur-wenn-leer
php artisan serve
```

Tests (Datenbank `munus_test` muss vorhanden sein):

```bash
php artisan test
```

Musterbenutzer: `admin@example.org` und `mitarbeiter@example.org`, Kennwort `munus`.

## Lizenz

Copyright © 2008–2026 Stefan Bauer

Munus ist freie Software: Sie können es unter den Bedingungen der
[GNU Affero General Public License, Version 3](LICENSE) (`AGPL-3.0-only`) weitergeben und
verändern. Wer eine veränderte Fassung anderen über ein Netzwerk zur Verfügung stellt, muss
ihnen auch den Quelltext dieser Fassung anbieten. Munus wird ohne jede Gewährleistung
bereitgestellt.

**Widmung** (kein Bestandteil der Lizenz):
„Umsonst habt ihr's empfangen, umsonst gebt es auch.“ (Matthäus 10,8, Luther 1912)

## Fremdbestandteile

- [Laravel](https://laravel.com) und die über Composer eingebundenen Bibliotheken stehen unter
  ihren eigenen Lizenzen (überwiegend MIT); sie werden nicht im Repository mitgeführt. Das
  Grundgerüst stammt aus der Laravel-Projektvorlage (MIT).

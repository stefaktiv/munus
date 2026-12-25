# Überblick für Administratoren

Teil B ist für den, der Munus einrichtet und betreut. Du brauchst keine Kenntnisse in PHP
oder Laravel, aber du solltest dich trauen, Dateien auf einen Server zu laden und ein paar
Befehle einzugeben. Jeder Schritt ist hier ausgeschrieben.

## Woraus Munus besteht

| Baustein | Was er tut | Wo er läuft |
|---|---|---|
| **Verwaltung** | die eigentliche Anwendung mit allen Personen, Freizeiten und Buchungen | auf einem NAS im eigenen Netz oder auf einem Webspace |
| **Datenbank** | speichert alle Daten (MariaDB oder MySQL) | neben der Verwaltung |
| **Onlinekomponente** (wahlweise) | Anmeldeformulare für Freizeiten im Internet; die Anmeldungen liegen dort nur, bis die Verwaltung sie abholt | auf einem Webspace |
| **Zentraldatei** (wahlweise) | gemeinsamer Bestand an Qualifikationen für mehrere Verbände | bei einem der Verbände |

Für den Anfang genügen Verwaltung und Datenbank. Onlinekomponente und Zentraldatei lassen
sich jederzeit später dazunehmen.

## Webspace oder NAS?

Munus gibt es auf zwei Wegen. Beide führen zur selben Anwendung.

| | NAS im eigenen Netz (Docker) | Gemieteter Webspace |
|---|---|---|
| Wo stehen die Daten? | bei dir im Büro oder Gemeindehaus | im Rechenzentrum des Anbieters |
| Zugang von unterwegs | nur über ein VPN des Routers | direkt über das Internet |
| Sicherheit | sehr gut: Die Verwaltung ist aus dem Internet nicht erreichbar | gut, wenn Kennwörter und https stimmen |
| Was du brauchst | ein NAS oder kleinen Server mit Docker (z. B. Synology mit Container Manager) | Webspace mit PHP ab 8.4, Datenbank, SSH und Cronjobs |
| Aufwand bei der Einrichtung | gering: zwei Dateien ablegen, Projekt starten | mittel: Paket hochladen, Einstellungen, Befehle über SSH |
| Aktualisieren | ein Klick bzw. zwei Befehle | neues Paket hochladen, Befehle über SSH |
| Kosten | das Gerät (oft schon vorhanden), Strom | Miete für den Webspace |

!!! tip "Unsere Empfehlung"

    Wenn ein NAS vorhanden ist oder angeschafft werden kann, nimm das NAS. Munus verwaltet
    Personendaten, zum Teil besonders schutzwürdige wie Krankheiten oder Führungszeugnisse.
    Was aus dem Internet nicht erreichbar ist, kann von dort auch nicht angegriffen werden.

## Die Fassung

Fertige Fassungen von Munus stehen im Repository `stefaktiv/munus` auf GitHub unter
**Releases**:

- `munus-web-<Version>.zip`: das Paket für den Webspace mit allen Abhängigkeiten,
- `ghcr.io/stefaktiv/munus-web`: das Container-Abbild für Docker, für Intel/AMD und ARM.

!!! warning "Beta-Fassung"

    Die Fassungen `2.0.0-beta…` sind Vorabversionen. Sie sind zum Ausprobieren gedacht.
    Wenn du sie schon für echte Daten nutzt, erstelle regelmäßig eine Datensicherung.

## Wie es weitergeht

1. Munus installieren: [auf einem Webspace](webspace.md) oder [auf einem NAS](nas.md).
2. Mit dem ersten Benutzer anmelden und das Startkennwort ändern.
3. Die [erste Einrichtung](einrichtung.md) in Munus selbst: Benutzer und Rechte, Einstellungen,
   Mailversand.
4. Bei Bedarf die [Onlinekomponente](onlinekomponente.md) für die Anmeldeformulare einrichten
   und [Kataloge, Brieftexte und Wordvorlagen](kataloge.md) anpassen.
5. Die [Sicherung](sichern.md) einrichten, bevor echte Daten hineinkommen.

Weitere Kapitel: [Zentraldatei](zentraldatei.md) für mehrere Verbände auf einem Server,
[Daten aus Munus 1 übernehmen](uebernahme.md) und [Wenn etwas nicht klappt](fehler.md).

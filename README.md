# Munus

Munus – die offene Gemeindedatenbank / the open church database. Freie Verwaltung für
Kirchen, Gemeinden, Verbände und christliche Jugendarbeit: Personen, Gemeinden, Freizeiten und
Anmeldungen, Mitarbeiter mit Führungszeugnissen, Newsletter, Finanzen.

Dieses Repository enthält zwei Fassungen, jede in ihrem eigenen Ordner:

| Ordner | Fassung | Aufbau | Stand |
|---|---|---|---|
| [`munus-web/`](munus-web/) | **Munus 2**, die Webanwendung | Laravel und MariaDB, im Browser; Betrieb mit Docker (z. B. auf einer NAS) oder auf einem Webspace | in Entwicklung |
| [`munus-access/`](munus-access/) | **Munus 1**, die bisherige Fassung | Access-Frontend mit MS-SQL-Server-Datenbank und PHP-Onlinekomponente | veröffentlicht am 06.12.2026, wird von munus-web abgelöst |

Beide Fassungen haben ihre eigene Onlinekomponente für Anmeldungen im Internet; sie sind nicht
gegeneinander austauschbar. Daten aus munus-access lassen sich in munus-web übernehmen
([`munus-web/docs/uebernahme.md`](munus-web/docs/uebernahme.md)).

## munus-web installieren

- mit Docker, z. B. auf einer NAS: [`munus-web/docs/installation-docker.md`](munus-web/docs/installation-docker.md)
- auf einem Webspace mit PHP: [`munus-web/docs/installation-webspace.md`](munus-web/docs/installation-webspace.md)
- Onlinekomponente: [`munus-web/docs/onlinekomponente.md`](munus-web/docs/onlinekomponente.md)

Fertige Pakete stehen unter *Releases* (`munus-web-<Version>.zip`), das Container-Abbild unter
`ghcr.io/stefaktiv/munus-web`.

## Handbuch

Das Handbuch zu munus-web steht unter <https://stefaktiv.github.io/munus/>, auch als
[PDF](https://stefaktiv.github.io/munus/Handbuch_Munus.pdf). Die Quellen liegen im Ordner
[`handbuch/`](handbuch/). Das Handbuch zu munus-access ist
[`munus-access/docs/Handbuch_Munus.docx`](munus-access/docs/Handbuch_Munus.docx).

## munus-access

Installation und Inbetriebnahme beschreibt [`munus-access/README.md`](munus-access/README.md).

## Lizenz

Copyright © 2008–2026 Stefan Bauer

Munus ist freie Software: Sie können es unter den Bedingungen der
[GNU Affero General Public License, Version 3](LICENSE) (`AGPL-3.0-only`) weitergeben und
verändern. Wer eine veränderte Fassung anderen über ein Netzwerk zur Verfügung stellt, muss
ihnen auch den Quelltext dieser Fassung anbieten. Munus wird ohne jede Gewährleistung
bereitgestellt.

**Widmung** (kein Bestandteil der Lizenz):
„Umsonst habt ihr's empfangen, umsonst gebt es auch.“ (Matthäus 10,8, Luther 1912)

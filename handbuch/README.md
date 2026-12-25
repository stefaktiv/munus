# Handbuch zu Munus 2

Das Handbuch zur Webanwendung Munus 2 (Ordner [`munus-web/`](../munus-web/)).

- **Lesen:** <https://stefaktiv.github.io/munus/>
- **Als PDF:** <https://stefaktiv.github.io/munus/Handbuch_Munus.pdf>

Das Handbuch zu Munus 1 (Access) liegt weiterhin unter
[`munus-access/docs/Handbuch_Munus.docx`](../munus-access/docs/Handbuch_Munus.docx).

## Aufbau

| Teil | Für wen | Inhalt |
|---|---|---|
| Teil A: Arbeiten mit Munus | alle Benutzer | Anmelden, Personen, Stammdaten, Kalender, Freizeiten und Anmeldungen, Listen und Mails, Onlineanmeldungen, Führungszeugnisse, Buchhaltung, Zuwendungsbestätigungen, Datenschutz |
| Teil B: Für Administratoren | wer Munus einrichtet und betreut | Installation auf einem NAS (mit VPN) oder einem Webspace, erste Einrichtung, Onlinekomponente, Kataloge und Vorlagen, Sichern, Zentraldatei, Übernahme aus Munus 1, Fehlersuche |
| Anhang | zum Nachschlagen | Listen, Platzhalter, Rechte und Rollen |

Die Texte stehen als Markdown in [`docs/`](docs/), die Reihenfolge der Kapitel in
[`zensical.toml`](zensical.toml). Alle Bildschirmfotos stammen aus einer Installation mit
Musterdaten (Musterjugendverband e.V., Musterstadt, Adressen unter `example.org`).

## Selbst bauen

Website mit [Zensical](https://zensical.org), PDF mit [WeasyPrint](https://weasyprint.org):

```bash
cd handbuch
pip install -r anforderungen.txt
python3 werkzeuge/pdf.py . docs/Handbuch_Munus.pdf     # PDF (Schrift: fonts-liberation)
zensical build                                          # Website in site/
zensical serve                                          # Vorschau unter http://localhost:8000
```

Bei jeder Änderung in diesem Ordner baut GitHub Actions Website und PDF neu und stellt beides
auf GitHub Pages bereit (`.github/workflows/handbuch.yml`).

## Regeln für Beiträge

- Deutsch, Anrede „du“, generisches Maskulinum (Teilnehmer, Mitarbeiter, Benutzer), keine
  Partizip- oder Sonderzeichenformen.
- Keine echten Daten, weder im Text noch auf Bildern: nur Musternamen und `example.org`.
- Bildschirmfotos mit doppelter Auflösung (Fensterbreite 1280, Faktor 2) als PNG in
  `docs/bilder/<Kapitel>/`, eingebunden mit `{ .bild }`.

## Lizenz

Das Handbuch gehört zu Munus und steht wie Munus unter der
[GNU Affero General Public License, Version 3](../LICENSE).

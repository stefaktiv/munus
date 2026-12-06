# Word-Vorlagen

| Datei | Verwendung in Munus |
|---|---|
| `Verband offizielles Schreiben.dotx` | Formbrief an eine Person (Anschrift, Betreff, Anrede, Absenderangaben des Benutzers) |
| `Verband Fahrtkostenabrechnung.dotx` | Fahrtkostenabrechnung einer Person (Name, Anschrift, Bankverbindung, Ort und Datum) |

Munus füllt die Vorlagen über Textformularfelder; deren Namen dürfen nicht geändert werden.
Die Texte in eckigen Klammern (Logo, Name, Anschrift und Bankverbindung des Verbands) ersetzt
jeder Verband einmal durch seine eigenen Angaben. Die Vorlagen liegen im Programmordner von
Munus; das Installationsprogramm legt sie dort an, überschreibt aber keine angepassten Fassungen.

Neu erzeugen: `python3 -I tools/vorlagen/erzeugen.py` (benötigt python-docx).

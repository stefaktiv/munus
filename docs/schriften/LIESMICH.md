# Schriften

Formulare und Berichte verwenden nur Schriften, die bei Windows und Office ohnehin
vorhanden sind (vor allem Calibri, Tahoma, Arial, Wingdings). Die einzige Ausnahme ist
die Barcodeschrift.

## Libre Barcode 39

`LibreBarcode39-Regular.ttf` ist eine freie Schrift für Code-39-Barcodes (Lizenz: SIL
Open Font License 1.1, siehe `OFL.txt`; Quelle: Google Fonts / Libre Barcode Project). Sie
darf mit Munus weitergegeben werden.

Verwendet wird sie in den Berichten mit Barcodes (Anmeldungen, Freizeitticket,
Teilnehmerlisten). Der Barcode-Text steht wie bisher zwischen Sternchen, z. B.
`="*ANE" & [PersFZ_ID] & "*"`.

**Installation** auf jedem Rechner, der diese Berichte druckt: Datei mit der rechten
Maustaste anklicken → *Installieren* (bzw. *Für alle Benutzer installieren*). Danach
Access neu starten. Ohne die Schrift erscheint statt des Barcodes normaler Text.

## Prüfen

Im VBA-Direktfenster listet `Schriftarten_auflisten` (Entwicklung_Modul) alle verwendeten
Schriften auf und markiert jede, die nicht zu den Standardschriften gehört.

"""Erzeugt tools/testlauf/Dateien/Kalender_Import.xlsx: eine kleine Excelliste für den
Kalenderimport (Kalender_Modul.Kalender_Excelimport, Hauptmenü "Termine aus Excel einlesen").
Aufbau wie die Lebenslauf-Liste: A Datum (echtes Datum, TT.MM.JJJJ), B Wochentag (wird nicht
gelesen), C Typ (Katalog 45), D Person (Pers_ID, mehrere durch Semikolon), E Titel, F Beschreibung.
Erwartung im Testlauf: 3 Einträge "Testlauf Import…", 3 Personenverknüpfungen.
Aufruf (aus dem Repository-Wurzelordner): python3 -I tools/testlauf/kalender_import_test.py ."""
import datetime, os, sys
import openpyxl

REPO = sys.argv[1] if len(sys.argv) > 1 else '.'
ZIEL = os.path.join(REPO, 'tools', 'testlauf', 'Dateien', 'Kalender_Import.xlsx')

ZEILEN = [
    (datetime.date(2000, 9, 1), 'Freitag', 'Schule', 4001, 'Testlauf Import Einschulung', 'Erster Schultag'),
    (datetime.date(2013, 6, 15), 'Samstag', 'Feier', '4001; 4002', 'Testlauf Import Feier', None),
    (datetime.date(2005, 10, 3), 'Montag', None, None, 'Testlauf Import ohne Typ', 'Beschreibung'),
]

mappe = openpyxl.Workbook()
blatt = mappe.active
blatt.title = 'Termine'
blatt.append(['Zeitraum von\nZeitpunkt', 'Wochentag', 'Typ', 'Person', 'Beschreibung', 'Beschreibung'])
for zeile in ZEILEN:
    blatt.append(list(zeile))
for nr in range(2, len(ZEILEN) + 2):
    blatt.cell(row=nr, column=1).number_format = 'DD.MM.YYYY'
for spalte, breite in zip('ABCDEF', (14, 12, 12, 12, 32, 24)):
    blatt.column_dimensions[spalte].width = breite

# Feste Zeitstempel, damit die Datei bei jedem Lauf gleich bleibt
mappe.properties.created = mappe.properties.modified = datetime.datetime(2026, 12, 3)
mappe.properties.creator = mappe.properties.lastModifiedBy = 'Munus'
mappe.save(ZIEL)
print('geschrieben:', ZIEL)

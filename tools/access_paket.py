"""Baut das Importpaket für Access (munus_access_update.zip).

Access liest Module als Windows-1252 und Formulare/Berichte/Makros als UTF-16. Git
speichert sie intern als UTF-8; nur ein Checkout mit .gitattributes erzeugt die richtigen
Kodierungen. Dieses Skript holt die Dateien per "git checkout-index" (also immer in
Access-Kodierung) und packt alle Objekte aus access-export/ zusammen mit
docs/MunusImport.bas.

Aufruf aus dem Repository-Wurzelordner:
  python3 -I tools/access_paket.py <zielordner>
"""
import os, shutil, subprocess, sys, tempfile, zipfile

ziel = os.path.abspath(sys.argv[1])
repo = subprocess.check_output(['git', 'rev-parse', '--show-toplevel'], text=True).strip()

ORDNER = {'module': '.bas', 'formulare': '.form.txt', 'berichte': '.report.txt',
          'makros': '.macro.txt', 'abfragen': '.sql'}

with tempfile.TemporaryDirectory() as tmp:
    subprocess.check_call(['git', 'checkout-index', '-a', '--prefix=' + tmp + '/'], cwd=repo)
    basis = os.path.join(tmp, 'paket', 'munus_access_update')
    anzahl = {}
    for ordner, endung in ORDNER.items():
        os.makedirs(os.path.join(basis, ordner))
        quelle = os.path.join(tmp, 'access-export', ordner)
        dateien = sorted(f for f in os.listdir(quelle) if f.endswith(endung))
        for f in dateien:
            b = open(os.path.join(quelle, f), 'rb').read()
            # Kodierungen prüfen
            assert b.count(b'\n') == b.count(b'\r\n') or ordner != 'module', f
            if ordner == 'module':
                assert not b.startswith(b'\xef\xbb\xbf'), f
                b.decode('cp1252')
            elif ordner == 'abfragen':
                b.decode('utf-8-sig')
            else:
                assert b[:2] == b'\xff\xfe', f
            shutil.copy(os.path.join(quelle, f), os.path.join(basis, ordner))
        anzahl[ordner] = len(dateien)
    for m in ('MunusImport.bas',):
        b = open(os.path.join(tmp, 'docs', m), 'rb').read()
        b.decode('ascii')
        shutil.copy(os.path.join(tmp, 'docs', m), basis)
    # Testlauf: Raster und Beispiel der lokalen Einstellungen (tools/testlauf/README.md)
    os.makedirs(os.path.join(basis, 'Testlauf'))
    for f in ('Testraster.csv', 'Testlauf.ini.beispiel', 'Testlauf_Waechter.ps1'):
        b = open(os.path.join(tmp, 'tools', 'testlauf', f), 'rb').read()
        b.decode('utf-8-sig' if f.endswith('.ps1') else 'cp1252')
        shutil.copy(os.path.join(tmp, 'tools', 'testlauf', f), os.path.join(basis, 'Testlauf'))
    # Testdateien für die Dateiauswahl im Testlauf (Testlauf_Datei)
    shutil.copytree(os.path.join(tmp, 'tools', 'testlauf', 'Dateien'), os.path.join(basis, 'Testlauf', 'Dateien'))
    with open(os.path.join(basis, 'LIESMICH.txt'), 'w', encoding='ascii', newline='\r\n') as d:
        d.write('Munus - Update der Access-Datenbank\n\n'
                '1. Kopie der .accdb anlegen.\n'
                '2. Diesen Ordner entpacken, z.B. nach C:\\Munus\\munus_access_update\n'
                '3. VBA-Editor (Alt+F11): Datei -> Datei importieren -> MunusImport.bas\n'
                '   (vorhandenes Modul MunusImport vorher entfernen)\n'
                '4. Direktfenster (Strg+G):  Munus_Import "C:\\Munus\\munus_access_update"\n'
                '5. Debuggen -> Kompilieren, Access neu starten.\n'
                '6. Testlauf (optional): Ordner Testlauf neben die .accdb kopieren,\n'
                '   Testlauf.ini.beispiel als Testlauf.ini anpassen, nach der Anmeldung\n'
                '   im Direktfenster:  ? Testlauf_starten(True)\n\n'
                'Ausfuehrlich: docs/access-inbetriebnahme.md im Repository.\n')
    os.makedirs(ziel, exist_ok=True)
    zipname = os.path.join(ziel, 'munus_access_update.zip')
    with zipfile.ZipFile(zipname, 'w', zipfile.ZIP_DEFLATED) as z:
        for d, _, fs in os.walk(basis):
            for f in sorted(fs):
                voll = os.path.join(d, f)
                z.write(voll, os.path.relpath(voll, os.path.dirname(basis)))
print(zipname, '-', ', '.join(f'{n} {o}' for o, n in anzahl.items()))

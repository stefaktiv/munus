"""Macht die Ereignisse Klick, Doppelklick und Nach Aktualisierung der Formulare öffentlich
(Private Sub X_Click/X_DblClick/X_AfterUpdate -> Public Sub), damit der Testlauf eine Schaltfläche
auslösen bzw. nach einer Eingabe das Ereignis wie bei einem Benutzer ausführen kann:
CallByName Forms("<Formular>"), "<Steuerelement>_Click", VbMethod. Am Verhalten ändert sich nichts.

Aufruf aus dem Repository-Wurzelordner:
  python3 -I tools/testlauf/ereignisse_oeffentlich.py [--trocken]
"""
import os, re, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
trocken = '--trocken' in sys.argv
anzahl = dateien = 0
p = os.path.join(REPO, 'access-export', 'formulare')
for f in sorted(os.listdir(p)):
    pfad = os.path.join(p, f)
    b = open(pfad, 'rb').read()
    t = b[2:].decode('utf-16-le')
    if 'CodeBehindForm' not in t: continue
    i = t.index('CodeBehindForm')
    code, n = re.subn(r'(?mi)^Private Sub (\w+_(?:Click|DblClick|AfterUpdate)\(\))', r'Public Sub \1', t[i:])
    if n:
        anzahl += n; dateien += 1
        if not trocken:
            open(pfad, 'wb').write(b'\xff\xfe' + (t[:i] + code).encode('utf-16-le'))
print(f'{anzahl} Ereignisse in {dateien} Formularen öffentlich', '(trocken)' if trocken else '')

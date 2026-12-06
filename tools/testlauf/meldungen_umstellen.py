"""Stellt MsgBox auf Meldung und InputBox auf Eingabe um (Modul Testlauf_Modul), damit ein
Testlauf nicht an Meldefenstern hängen bleibt. Ersetzt werden nur Bezeichner im Code, nicht
in Texten und Kommentaren. Ausgenommen: Testlauf_Modul (enthält die echten Aufrufe) und die
Importhilfen in docs/ (laufen, bevor das Modul vorhanden ist). docs/MunusZugang.bas wird
gleich mit access-export/module/MunusZugang.bas gehalten.

Aufruf aus dem Repository-Wurzelordner:
  python3 -I tools/testlauf/meldungen_umstellen.py [--trocken]
"""
import os, re, sys, collections

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ERSATZ = {'MsgBox': 'Meldung', 'InputBox': 'Eingabe'}
AUSNAHMEN = {'Testlauf_Modul.bas'}
WORT = re.compile(r'\b(MsgBox|InputBox)\b')


def umstellen_zeile(zeile, zähl):
    """Ersetzt außerhalb von Texten und Kommentaren."""
    aus = []; i = 0; im_text = False; start = 0
    while i < len(zeile):
        c = zeile[i]
        if im_text:
            if c == '"':
                if zeile[i + 1:i + 2] == '"': i += 2; continue
                im_text = False
                aus.append(zeile[start:i + 1]); start = i + 1
            i += 1; continue
        if c == '"':
            aus.append(ersetzen(zeile[start:i], zähl)); start = i; im_text = True
        elif c == "'" or (zeile[i:i + 4].lower() == 'rem ' and zeile[:i].strip() == ''):
            aus.append(ersetzen(zeile[start:i], zähl)); aus.append(zeile[i:]); return ''.join(aus)
        i += 1
    aus.append(zeile[start:] if im_text else ersetzen(zeile[start:], zähl))
    return ''.join(aus)


def ersetzen(code, zähl):
    def f(m):
        zähl[m.group(1)] += 1
        return ERSATZ[m.group(1)]
    return WORT.sub(f, code)


def datei(pfad, art, trocken, gesamt):
    b = open(pfad, 'rb').read()
    if art == 'modul':
        t = b.decode('cp1252')
        kopf, code = '', t
    else:
        t = b[2:].decode('utf-16-le')
        if 'CodeBehindForm' not in t: return
        i = t.index('CodeBehindForm'); kopf, code = t[:i], t[i:]
    zähl = collections.Counter()
    neu = '\r\n'.join(umstellen_zeile(z, zähl) for z in code.split('\r\n'))
    if not zähl: return
    gesamt.update(zähl); gesamt['Dateien'] += 1
    if trocken: return
    t2 = kopf + neu
    if art == 'modul':
        open(pfad, 'wb').write(t2.encode('cp1252'))
    else:
        open(pfad, 'wb').write(b'\xff\xfe' + t2.encode('utf-16-le'))


trocken = '--trocken' in sys.argv
gesamt = collections.Counter()
for ordner, art in (('module', 'modul'), ('formulare', 'form'), ('berichte', 'form')):
    p = os.path.join(REPO, 'access-export', ordner)
    for f in sorted(os.listdir(p)):
        if f in AUSNAHMEN: continue
        datei(os.path.join(p, f), art, trocken, gesamt)
# MunusZugang.bas in docs/ gleich halten
if not trocken:
    a = os.path.join(REPO, 'access-export', 'module', 'MunusZugang.bas')
    open(os.path.join(REPO, 'docs', 'MunusZugang.bas'), 'wb').write(open(a, 'rb').read())
print(dict(gesamt), '(trocken)' if trocken else '')

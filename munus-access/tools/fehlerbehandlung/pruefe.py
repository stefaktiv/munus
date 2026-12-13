"""Prüft die VBA-Fehlerbehandlung: Sprungmarken, Exit-Art, Fehler()-Angaben, Exit vor der Marke.
Aufruf aus dem Repository-Wurzelordner: python3 -I tools/fehlerbehandlung/pruefe.py <module|formulare|alle>"""
import os, re, sys, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
BEREICH = sys.argv[1] if len(sys.argv) > 1 else 'module'
from procs import KOPF, ohne_kommentar
AE = 'access-export'
def dateien():
    if BEREICH in ('module', 'alle'):
        for f in sorted(os.listdir(AE + '/module')):
            yield f[:-4], open(f'{AE}/module/{f}', 'rb').read().decode('cp1252').replace('\r\n', '\n')
    if BEREICH in ('formulare', 'alle'):
        for d, end, pre in (('formulare', '.form.txt', 'Form_'), ('berichte', '.report.txt', 'Report_')):
            for f in sorted(os.listdir(f'{AE}/{d}')):
                t = open(f'{AE}/{d}/{f}', 'rb').read()[2:].decode('utf-16-le').replace('\r\n', '\n')
                if 'CodeBehind' in t: yield pre + f[:-len(end)], t[t.index('CodeBehind'):]
P = collections.Counter(); F = collections.defaultdict(list)
for modul, t in dateien():
    z = t.split('\n'); i = 0
    while i < len(z):
        c = ohne_kommentar(z[i]); m = KOPF.match(c)
        if not m or re.match(r'^(public |private )?declare\b', c, re.I): i += 1; continue
        name, typ = m.group(3), m.group(2).split()[0].lower()
        j = i
        while z[j].rstrip().endswith(' _'): j += 1
        k = j + 1
        while not re.match(r'^\s*End\s+(Sub|Function|Property)\b', z[k], re.I):
            if KOPF.match(ohne_kommentar(z[k])): F['Prozedur ohne Ende'].append(f'{modul}.{name}'); break
            k += 1
        st = [ohne_kommentar(x) for x in z[j + 1:k]]; st = [x for x in st if x]
        P['Prozeduren'] += 1
        labels = [x[:-1].strip() for x in st if re.match(r'^[\wÄÖÜäöüß]+:$', x)]
        for l, n in collections.Counter(l.lower() for l in labels).items():
            if n > 1: F['Sprungmarke doppelt'].append(f'{modul}.{name}: {l}')
        gotos = [re.match(r'on error goto (\w+)', x, re.I).group(1) for x in st if re.match(r'on error goto (?!0\b)\w+', x, re.I)]
        for g in set(gotos):
            if g.lower() not in (l.lower() for l in labels): F['Sprungziel fehlt'].append(f'{modul}.{name}: {g}')
        for x in st:
            for w in re.findall(r'\bExit\s+(Sub|Function|Property)\b', x, re.I):
                if w.lower() != typ: F['Exit passt nicht'].append(f'{modul}.{name}: Exit {w}')
        if any(re.match(r'^(.*:\s*)?resume(\s|$)', x, re.I) or re.search(r'then stop: resume$', x, re.I) for x in st) and not gotos:
            F['Resume ohne Behandlung'].append(f'{modul}.{name}')
        for x in st:
            for fm, fr in re.findall(r'(?<![\wÄÖÜäöüß])Fehler\s*\(\s*"([^"]*)"\s*,\s*"([^"]*)"', x):
                if (fm, fr) != (modul, name): F['Fehler() falsch'].append(f'{modul}.{name}: {fm}/{fr}')
        if gotos:
            P['mit Behandlung'] += 1
            lab = gotos[0]
            li = next((n for n, x in enumerate(st) if x.lower() == lab.lower() + ':'), None)
            if li is not None and li > 0:
                vor = st[li - 1].lower()
                if not re.search(r'(exit (sub|function|property)|^end$|^goto \w+|^resume\b|end (sub|function))$', vor) and not vor.startswith('goto '):
                    F['kein Exit vor der Sprungmarke'].append(f'{modul}.{name}: {st[li-1][:60]}')
            if 'fehler_entwickler()' in ' '.join(st).lower():
                P['ruft Fehler_Entwickler'] += 1
        elif any(x.lower().startswith('on error resume next') for x in st):
            P['nur Resume Next'] += 1
        else:
            P['ohne Behandlung'] += 1
        i = k + 1
for k, v in P.items(): print(f'{v:6}  {k}')
for k, v in F.items():
    print(f'--- {k}: {len(v)}'); [print('   ', x) for x in v[:25]]

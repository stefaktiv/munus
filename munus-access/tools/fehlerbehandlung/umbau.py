"""VBA-Fehlerbehandlung vereinheitlichen (Muster siehe Kopf von access-export/module/Fehlerbehandlung_Modul.bas).
Ersetzt den alten Entwicklerblock, berichtigt Modul/Routine in Fehler(...), ersetzt On Error GoTo 0
mitten im Ablauf, schaltet vorhandene, nie eingeschaltete Behandlungen ein und baut die Behandlung
in Prozeduren ein, die eine brauchen. Jede Änderung wird gezählt.
Aufruf aus dem Repository-Wurzelordner:
  python3 -I tools/fehlerbehandlung/umbau.py . <module|formulare|alle> [--trocken]"""
import os, re, sys, collections, json
REPO, BEREICH = sys.argv[1], sys.argv[2]
TROCKEN = '--trocken' in sys.argv
AE = os.path.join(REPO, 'access-export')
NL = '\n'
STAT = collections.Counter()
BERICHT = collections.defaultdict(list)

AUSNAHMEN = {('Fehlerbehandlung_Modul', '*'), ('Form_Infofenster Fehlermeldung', '*'), ('Funktionen_Modul', 'isloaded'), ('Funktionen_Modul', 'Benutzername')}

# ---------- Dateien lesen/schreiben ----------
def dateien():
    for f in sorted(os.listdir(os.path.join(AE, 'module'))):
        if f.endswith('.bas'):
            yield 'Modul', os.path.join(AE, 'module', f), f[:-4], 'cp1252'
    for art, ordner, endung, praefix in (('Formular', 'formulare', '.form.txt', 'Form_'), ('Bericht', 'berichte', '.report.txt', 'Report_')):
        for f in sorted(os.listdir(os.path.join(AE, ordner))):
            yield art, os.path.join(AE, ordner, f), praefix + f[:-len(endung)], 'utf16'

def lesen(p, enc):
    raw = open(p, 'rb').read()
    t = raw[2:].decode('utf-16-le') if enc == 'utf16' else raw.decode('cp1252')
    assert '\n' not in t.replace('\r\n', ''), p
    return t.replace('\r\n', '\n')

def schreiben(p, enc, t):
    t = t.replace('\n', '\r\n')
    open(p, 'wb').write(b'\xff\xfe' + t.encode('utf-16-le') if enc == 'utf16' else t.encode('cp1252'))

# ---------- Prozeduren finden ----------
KOPF = re.compile(r'^(?:(Public|Private|Friend)\s+)?(?:Static\s+)?(Sub|Function|Property\s+(?:Get|Let|Set))\s+([\wÄÖÜäöüß]+)', re.I)
ENDE = re.compile(r'^\s*End\s+(Sub|Function|Property)\b', re.I)

def ohne_kommentar(z):
    s, instr = [], False
    for ch in z:
        if ch == '"': instr = not instr
        if ch == "'" and not instr: break
        s.append(ch)
    return ''.join(s).strip()

def prozeduren(zeilen, start):
    """Liefert dict(name, typ, kopf_von, kopf_bis, ende) mit Zeilenindizes."""
    res, i, n = [], start, len(zeilen)
    while i < n:
        c = ohne_kommentar(zeilen[i])
        m = KOPF.match(c)
        if m and not re.match(r'^(public |private )?declare\b', c, re.I):
            j = i
            kopf = c
            while zeilen[j].rstrip().endswith(' _'):
                j += 1; kopf = kopf[:-1] + ' ' + ohne_kommentar(zeilen[j])
            k = j + 1
            while k < n and not ENDE.match(ohne_kommentar(zeilen[k])):
                k += 1
            typ = m.group(2).split()[0].capitalize()
            res.append(dict(name=m.group(3), typ=typ, kopf=kopf, von=i, kopf_bis=j, ende=k))
            i = k + 1; continue
        i += 1
    return res

def anweisungen(zeilen, p):
    st, buf = [], ''
    for z in zeilen[p['kopf_bis'] + 1:p['ende']]:
        r = z.rstrip()
        if r.endswith(' _'): buf += r[:-2] + ' '; continue
        c = ohne_kommentar(buf + r); buf = ''
        if c: st.append(c)
    return st

# ---------- Muster ----------
DEV_ISL = re.compile(r'^([ \t]*)If isloaded\("Hauptmenü"\) = False Then GoTo (\w+)[ \t]*\n(?:[ \t]*\n)*'
                     r'[ \t]*If TempVars\("Benutzer_Entwickler"\)\.Value = -1 And TempVars\("Frontend_gesperrt"\)\.Value = False Then[ \t]*\n'
                     r'(?:[ \t]*\'[^\n]*\n)?[ \t]*Debug\.Print Err\.Description[ \t]*\n[ \t]*Stop[ \t]*\n(?:[ \t]*Resume[ \t]*\n)?[ \t]*End If[ \t]*\n', re.M | re.I)
DEV_OHNE = re.compile(r'^([ \t]*)If TempVars\("Benutzer_Entwickler"\)\.Value = -1 And TempVars\("Frontend_gesperrt"\)\.Value = False Then[ \t]*\n'
                      r'(?:[ \t]*\'[^\n]*\n)?[ \t]*Debug\.Print Err\.Description[ \t]*\n[ \t]*Stop[ \t]*\n(?:[ \t]*Resume[ \t]*\n)?[ \t]*End If[ \t]*\n', re.M | re.I)
EINZEILER = 'If Fehler_Entwickler() = True Then Stop: Resume\n'
FEHLERAUFRUF = re.compile(r'(?<![\wÄÖÜäöüß])Fehler\s*\(\s*"([^"]*)"\s*,\s*"([^"]*)"')

# ---------- Analyse über alle Dateien (für die Regel "nur sichere Aufrufe") ----------
alle = []
for art, pfad, modul, enc in dateien():
    t = lesen(pfad, enc)
    start = 0
    if art != 'Modul':
        if 'CodeBehind' not in t: continue
        start = t[:t.index('CodeBehind')].count('\n')
    z = t.split('\n')
    for p in prozeduren(z, start):
        st = anweisungen(z, p)
        low = [s.lower() for s in st]
        p.update(art=art, modul=modul, st=st,
                 goto=any(re.match(r'on error goto (?!0\b)\w+', s) for s in low),
                 next=any(s.startswith('on error resume next') for s in low),
                 fehler=any(FEHLERAUFRUF.search(s) for s in st))
        alle.append(p)

# Einstiegspunkte: Menüband-Rückrufe und Funktionen, die in Eigenschaften/Makros mit =Name( stehen
einstieg = set()
for art, pfad, modul, enc in dateien():
    if art == 'Modul': continue
    t = lesen(pfad, enc)
    for m in re.finditer(r'="?=\s*([A-Za-zÄÖÜäöüß_][\wÄÖÜäöüß]*)\s*\(', t):
        einstieg.add(m.group(1).lower())
for f in os.listdir(os.path.join(AE, 'makros')):
    t = open(os.path.join(AE, 'makros', f), 'rb').read()[2:].decode('utf-16-le')
    for m in re.finditer(r'([A-Za-zÄÖÜäöüß_][\wÄÖÜäöüß]*)\s*\(', t):
        einstieg.add(m.group(1).lower())

SICHER = re.compile(r'^(exit (sub|function|property)|end if|else|end select|case .*|select case .*|end)$', re.I)

def ausgenommen(p):
    return (p['modul'], '*') in AUSNAHMEN or (p['modul'], p['name']) in AUSNAHMEN

def ist_rueckruf(p):
    return 'iribboncontrol' in p['kopf'].lower() or p['name'].lower() in einstieg

def bekommt_behandlung(p, mitB):
    if p['goto'] or p['next'] or ausgenommen(p) or not p['st']:
        return False
    def sicher(c):
        if SICHER.match(c): return True
        m = re.match(r'^(?:call\s+)?([\wäöüßÄÖÜ]+)\s*(\(.*\))?$', c, re.I)
        if m and m.group(1).lower() in mitB: return True
        m = re.match(r'^if\s+(?:not\s+)?([\wäöüßÄÖÜ]+)\s*\(.*\)\s*(=\s*(false|true|0|""))?\s*then(\s+(exit (sub|function)|goto \w+))?$', c, re.I)
        if m and m.group(1).lower() in mitB: return True
        return False
    if all(sicher(c) for c in p['st']):
        return False
    if p['art'] == 'Modul' and len(p['st']) <= 3 and not ist_rueckruf(p):
        return False
    return True

# Routinen mit eigener Behandlung (auch bewusst stummer) geben keinen Fehler an den Aufrufer weiter
mitB = {p['name'].lower() for p in alle if p['goto']} | {'erfolgsmeldung', 'formular_datenänderung', 'fehler'}
while True:
    neu = {p['name'].lower() for p in alle if bekommt_behandlung(p, mitB)}
    if neu <= mitB: break
    mitB |= neu
NEU = {(p['modul'], p['name'], p['von']) for p in alle if bekommt_behandlung(p, mitB)}

# ---------- Umbau ----------
def umbau_datei(art, pfad, modul, enc):
    t = lesen(pfad, enc)
    code_ab = 0
    if art != 'Modul':
        if 'CodeBehind' not in t: return
        code_ab = t.index('CodeBehind')
    kopf_teil, code = t[:code_ab], t[code_ab:]
    vorher = code

    # 1. Entwicklerblöcke
    code, n1 = DEV_ISL.subn(lambda m: m.group(1) + EINZEILER, code)
    code, n2 = DEV_OHNE.subn(lambda m: m.group(1) + EINZEILER, code)
    STAT['Entwicklerblock ersetzt'] += n1 + n2

    z = code.split('\n')
    procs = prozeduren(z, 0)
    # Von hinten nach vorn, damit Indizes gültig bleiben
    for p in reversed(procs):
        if ausgenommen(dict(modul=modul, name=p['name'])): continue
        body = z[p['kopf_bis'] + 1:p['ende']]
        st = anweisungen(z, p)
        low = [s.lower() for s in st]
        gotos = [re.match(r'on error goto (\w+)', s, re.I).group(1) for s in st if re.match(r'on error goto (?!0\b)\w+', s, re.I)]
        label = gotos[0] if gotos else None

        # 2. Fehler()-Angaben berichtigen
        for i, zl in enumerate(body):
            def ers(m):
                if m.group(1) != modul or m.group(2) != p['name']:
                    STAT['Fehler(): Modul/Routine berichtigt'] += 1
                    BERICHT['berichtigt'].append(f'{modul}.{p["name"]}: "{m.group(1)}", "{m.group(2)}"')
                return f'Fehler("{modul}", "{p["name"]}"'
            if ohne_kommentar(zl):
                body[i] = FEHLERAUFRUF.sub(ers, zl)

        # 3. Sprungmarke sprKeinHauptmenü entfernen, wenn nicht mehr angesprungen
        for lab in set(re.findall(r'^\s*(sprKeinHauptmen\w*):\s*$', '\n'.join(body), re.M)):
            if not any(re.search(r'\bGoTo\s+' + lab + r'\b', ohne_kommentar(x), re.I) for x in body):
                vor = len(body)
                body = [x for x in body if not re.match(r'^\s*' + lab + r':\s*$', x)]
                STAT['Sprungmarke sprKeinHauptmenü entfernt'] += vor - len(body)

        # 4. On Error GoTo 0 mitten im Ablauf -> zurück zur eigenen Behandlung
        if label:
            li = next((i for i, x in enumerate(body) if re.match(r'^\s*' + re.escape(label) + r':\s*$', x, re.I)), None)
            if li is not None:
                for i in range(li):
                    if re.match(r'^\s*On Error GoTo 0\b', body[i], re.I):
                        rest = [ohne_kommentar(x).lower() for x in body[i + 1:li]]
                        rest = [x for x in rest if x and not re.match(r'^(exit (sub|function|property)|\w+:|set \w+ = nothing|end if|end with)$', x)]
                        if rest:
                            einz = re.match(r'^(\s*)', body[i]).group(1)
                            body[i] = f'{einz}On Error GoTo {label}   \'zurück zur Fehlerbehandlung (statt GoTo 0)'
                            STAT['On Error GoTo 0 -> eigene Behandlung'] += 1
                            BERICHT['goto0'].append(f'{modul}.{p["name"]}')

        # 5. Fehlende Behandlung einbauen
        if (modul, p['name'], None) and any(k[0] == modul and k[1] == p['name'] for k in NEU) and not gotos and not any(s.startswith('on error') and not s.startswith('on error goto 0') for s in low):
            li = next((i for i, x in enumerate(body) if re.match(r'^\s*sprFehler\s*:', x, re.I)), None)
            if li is not None:
                # Behandlung vorhanden, aber nie eingeschaltet: einschalten, wenn vor der Marke ein Exit steht
                vor = [ohne_kommentar(x).lower() for x in body[:li] if ohne_kommentar(x)]
                if vor and re.match(r'^exit (sub|function|property)$', vor[-1]) and any('fehler' in ohne_kommentar(x).lower() for x in body[li:]):
                    body = ['On Error GoTo sprFehler', ''] + body
                    STAT['vorhandene Behandlung eingeschaltet'] += 1
                    BERICHT['eingeschaltet'].append(f'{modul}.{p["name"]}')
                else:
                    BERICHT['übersprungen (Sprungmarke vorhanden)'].append(f'{modul}.{p["name"]}')
            else:
                exit_wort = {'Sub': 'Sub', 'Function': 'Function', 'Property': 'Property'}[p['typ']]
                boolsch = p['typ'] == 'Function' and re.search(r'\bAs\s+Boolean\s*$', p['kopf'], re.I)
                while body and not body[-1].strip(): body.pop()
                block = ['', f'Exit {exit_wort}', '', 'sprFehler:', EINZEILER.rstrip('\n')]
                if boolsch: block.append(f'{p["name"]} = False')
                block.append(f'Call Fehler("{modul}", "{p["name"]}")')
                block.append('')
                body = ['On Error GoTo sprFehler', ''] + body + block
                STAT[f'Behandlung eingebaut ({art})'] += 1

        z[p['kopf_bis'] + 1:p['ende']] = body

    code = '\n'.join(z)
    if code != vorher:
        STAT['Dateien geändert'] += 1
        if not TROCKEN:
            schreiben(pfad, enc, kopf_teil + code)

for art, pfad, modul, enc in dateien():
    if BEREICH == 'module' and art != 'Modul': continue
    if BEREICH == 'formulare' and art == 'Modul': continue
    umbau_datei(art, pfad, modul, enc)

for k, v in sorted(STAT.items()): print(f'{v:6}  {k}')
for k, v in BERICHT.items():
    if k != 'berichtigt': print(k, v[:20])

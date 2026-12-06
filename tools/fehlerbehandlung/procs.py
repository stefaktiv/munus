"""Hilfsfunktionen: VBA-Prozeduren in den Modulen von access-export finden."""
import re, os
KOPF = re.compile(r'^(?:(Public|Private|Friend)\s+)?(?:Static\s+)?(Sub|Function|Property\s+(?:Get|Let|Set))\s+([\wÄÖÜäöüß]+)', re.I)
def ohne_kommentar(z):
    s, instr = [], False
    for ch in z:
        if ch == '"': instr = not instr
        if ch == "'" and not instr: break
        s.append(ch)
    return ''.join(s).strip()
def modul_procs(modul):
    t = open(f'access-export/module/{modul}.bas', 'rb').read().decode('cp1252').replace('\r', '')
    z = t.split('\n'); i = 0; res = []
    while i < len(z):
        c = ohne_kommentar(z[i]); m = KOPF.match(c)
        if m and not re.match(r'^(public |private )?declare\b', c, re.I):
            k = i + 1
            while not re.match(r'^\s*End\s+(Sub|Function|Property)\b', z[k], re.I): k += 1
            res.append((m.group(3), i, k, z[i:k + 1])); i = k + 1; continue
        i += 1
    return res

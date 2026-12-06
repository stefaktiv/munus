"""INSERT-Anweisungen aus SSMS-Datenexporten lesen und schreiben."""
import re

class Roh(str):
    """Unveränderter SQL-Ausdruck (z.B. CAST(... AS DateTime), 0x..., Zahl)."""

def _werte(s, i):
    werte = []
    while True:
        while s[i] in ' \t': i += 1
        if s.startswith("N'", i) or s[i] == "'":
            i += 2 if s[i] == 'N' else 1
            buf = []
            while True:
                j = s.index("'", i)
                buf.append(s[i:j])
                if j + 1 < len(s) and s[j + 1] == "'":
                    buf.append("'"); i = j + 2
                else:
                    i = j + 1; break
            werte.append(''.join(buf))
        elif s.startswith('NULL', i):
            werte.append(None); i += 4
        else:
            tiefe, j = 0, i
            while True:
                c = s[j]
                if c == "'":
                    j = s.index("'", j + 1)
                elif c == '(':
                    tiefe += 1
                elif c == ')':
                    if tiefe == 0: break
                    tiefe -= 1
                elif c == ',' and tiefe == 0:
                    break
                j += 1
            werte.append(Roh(s[i:j].strip())); i = j
        while s[i] in ' \t': i += 1
        if s[i] == ',':
            i += 1; continue
        if s[i] == ')':
            return werte, i + 1
        raise ValueError(s[i:i + 40])

def lesen(pfad):
    """-> (tabelle, spalten, zeilen); zeilen = Liste von dicts"""
    t = open(pfad, encoding='utf-8-sig', newline='').read()
    tabelle, spalten, zeilen = None, None, []
    for m in re.finditer(r"INSERT \[dbo\]\.\[([^\]]+)\] \(([^)]*)\) VALUES \(", t):
        tabelle = m.group(1)
        sp = [x.strip()[1:-1] for x in m.group(2).split(',')]
        spalten = spalten or sp
        w, _ = _werte(t, m.end())
        assert len(w) == len(sp), (tabelle, len(w), len(sp))
        zeilen.append(dict(zip(sp, w)))
    return tabelle, spalten, zeilen

def sqlwert(v):
    if v is None: return 'NULL'
    if isinstance(v, Roh): return str(v)
    if isinstance(v, bool): return '1' if v else '0'
    if isinstance(v, (int, float)): return repr(v)
    s = str(v)
    teile = re.split(r'([\x00-\x08\x09\x0a\x0b\x0c\x0d\x0e-\x1f])', s)
    if len(teile) == 1:
        return "N'" + s.replace("'", "''") + "'"
    # Steuerzeichen (Tabulator, Zeilenumbruch) als NCHAR(n), damit die Datei reine CRLF-Zeilen hat
    aus = []
    for x in teile:
        if not x: continue
        aus.append(f"NCHAR({ord(x)})" if len(x) == 1 and ord(x) < 32 else "N'" + x.replace("'", "''") + "'")
    return ' + '.join(aus)

ZAHLTYPEN = ('int', 'bigint', 'smallint', 'tinyint', 'bit', 'money', 'decimal', 'numeric', 'float', 'real')
DATUMTYPEN = ('date', 'datetime', 'datetime2', 'smalldatetime', 'time')


def _pruefen(tabelle, d, v):
    """Wert gegen die Spaltendefinition prüfen; liefert den zu schreibenden SQL-Ausdruck."""
    typ = d['typ'].split('(')[0].lower()
    if v is None:
        if d['notnull']:
            if d['default'] or d['ident']:
                return 'DEFAULT'
            raise SystemExit(f"{tabelle}.{d['name']}: NOT NULL ohne Standardwert, aber kein Wert")
        return 'NULL'
    if isinstance(v, Roh):
        s = str(v).strip()
        if typ in ZAHLTYPEN and not re.fullmatch(r'-?\d+(\.\d+)?', s):
            raise SystemExit(f"{tabelle}.{d['name']} ({typ}): kein Zahlwert: {s[:30]}")
        return s
    if typ in ZAHLTYPEN or typ in DATUMTYPEN:
        raise SystemExit(f"{tabelle}.{d['name']} ({typ}): Text statt Zahl/Datum")
    return sqlwert(v)


def inserts(tabelle, spalten, zeilen, identity=True, defs=None):
    """INSERT-Block. Mit defs (tabdef.spalten) werden Typen geprüft und fehlende
    Werte als DEFAULT geschrieben. IDENTITY_INSERT OFF steht in einem eigenen Batch,
    damit ein abgebrochener Insert-Batch keine Folgefehler auslöst."""
    dmap = {d['name']: d for d in (defs or [])}
    teile = []
    if identity: teile.append(f"SET IDENTITY_INSERT [dbo].[{tabelle}] ON\r\n")
    kopf = f"INSERT [dbo].[{tabelle}] (" + ", ".join(f"[{s}]" for s in spalten) + ") VALUES ("
    for z in zeilen:
        if dmap:
            werte = [_pruefen(tabelle, dmap[s], z.get(s)) for s in spalten]
        else:
            werte = [sqlwert(z.get(s)) for s in spalten]
        teile.append(kopf + ", ".join(werte) + ")\r\n")
    teile.append("GO\r\n")
    if identity: teile.append(f"SET IDENTITY_INSERT [dbo].[{tabelle}] OFF\r\nGO\r\n")
    return ''.join(teile)

def maske(v):
    if v is None or isinstance(v, Roh): return v
    s = str(v)
    return s[:2] + '***' if len(s) > 2 else s

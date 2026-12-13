"""Erzeugt sql-server/munus_aufbau.sql: alle Objekte in einer Reihenfolge, die ihre Abhängigkeiten erfüllt.
Aufruf: python3 -I aufbauskript.py <verzeichnis> [ausgabedatei] [titel]
  Hauptdatenbank: aufbauskript.py sql-server
  Zentraldatei:   aufbauskript.py sql-server/zentral ../zentral_aufbau.sql "Zentraldatei" """
import os, re, sys

ROOT = sys.argv[1]
AUSGABE = sys.argv[2] if len(sys.argv) > 2 else 'munus_aufbau.sql'
TITEL = sys.argv[3] if len(sys.argv) > 3 else 'SQL-Server-Datenbank'
ARTEN = [a for a in ['typen', 'tabellen', 'sichten', 'funktionen', 'prozeduren'] if os.path.isdir(os.path.join(ROOT, a))]

obj = {}
for art in ARTEN:
    for f in sorted(os.listdir(os.path.join(ROOT, art))):
        obj[f[:-4]] = (art, open(os.path.join(ROOT, art, f), encoding='utf-8-sig').read())


def abhaengigkeiten(text):
    code = re.sub(r'--[^\n]*', '', re.sub(r'/\*.*?\*/', '', text, flags=re.S))
    refs = set()
    for a, b in re.findall(r'\[dbo\]\.\[([^\]]+)\]|\bdbo\.(\w+)', code):
        refs.add(a or b)
    # Prozeduraufrufe ohne Schema, z.B. EXEC Prod_Suche_Adresse
    for a in re.findall(r'(?i)\bEXEC(?:UTE)?\s+(?:@\w+\s*=\s*)?\[?(\w+)\]?', code):
        refs.add(a)
    return refs


dep = {n: {r for r in abhaengigkeiten(t) if r in obj and r != n} for n, (_, t) in obj.items()}

reihenfolge, status = [], {}


def besuche(n):
    if status.get(n) == 2:
        return
    if status.get(n) == 1:
        if obj[n][0] == 'prozeduren':           # gegenseitige Prozeduraufrufe sind erlaubt
            return
        raise SystemExit("Zyklische Abhängigkeit bei " + n)
    status[n] = 1
    for r in sorted(dep[n], key=lambda x: (ARTEN.index(obj[x][0]), x)):
        # Prozeduren nach den von ihnen aufgerufenen Prozeduren erstellen (sonst nur Hinweise in SSMS);
        # Tabellen, Sichten und Funktionen hängen nie von Prozeduren ab
        if obj[n][0] == 'prozeduren' or obj[r][0] != 'prozeduren':
            besuche(r)
    status[n] = 2
    reihenfolge.append(n)


for art in ARTEN:
    for n in sorted(x for x in obj if obj[x][0] == art):
        besuche(n)

kopf = ("/*****************************************************************************\r\n"
        " * Munus - kompletter Aufbau der " + TITEL + "\r\n"
        " *\r\n"
        " * Automatisch erzeugt aus den Einzelskripten in diesem Ordner. Reihenfolge:\r\n"
        " * Datenbank, Typen, Tabellen, Sichten und Funktionen (nach Abhängigkeiten),\r\n"
        " * gespeicherte Prozeduren. Nur für eine NEUE, leere Datenbank gedacht.\r\n"
        " *\r\n"
        " * Ausführen in SSMS (Datei öffnen, F5) oder mit:\r\n"
        " *   sqlcmd -S SERVER -E -i " + os.path.basename(AUSGABE) + "\r\n"
        " *****************************************************************************/\r\n"
        "GO\r\n\r\n")
teile = [kopf, open(os.path.join(ROOT, 'datenbank.sql'), encoding='utf-8-sig').read().strip() + "\r\n\r\n"]
for n in reihenfolge:
    art, t = obj[n]
    teile.append("-- ===== " + art + "/" + n + ".sql =====\r\n" + t.strip() + "\r\nGO\r\n\r\n")
ausgabe = ''.join(teile).replace('\r\n', '\n').replace('\n', '\r\n')
open(os.path.join(ROOT, AUSGABE), 'wb').write(b'\xef\xbb\xbf' + ausgabe.encode('utf-8'))
print(len(reihenfolge), "Objekte in", AUSGABE + ",", round(len(ausgabe) / 1e6, 1), "MB")

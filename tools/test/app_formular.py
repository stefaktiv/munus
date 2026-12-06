"""Tests für die App-Anbindung von formular.php: Aufruf per GET und POST, Vorbelegung,
Hinweisfeld, Mitarbeitercode und Bremse bei Fehlversuchen.

Voraussetzung: lokaler Testserver wie in tools/README.md (Datenbank munus_test mit
sql/schema.sql und sql/testdaten.sql, php -S 127.0.0.1:8088).
Aufruf: python3 -I tools/test/app_formular.py [Basisadresse]
"""
import os, re, sys, subprocess, urllib.request, urllib.parse, http.cookiejar
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from anmeldung import Formular, STANDARD

B = (sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8088").rstrip("/") + "/"
fehler = 0

def hol(datei, query=None, post=None):
    url = B + datei + ("?" + urllib.parse.urlencode(query) if query else "")
    daten = urllib.parse.urlencode(post).encode() if post is not None else None
    with urllib.request.urlopen(urllib.request.Request(url, data=daten)) as r:
        return r.read().decode("utf-8")

letzte = ""
def pruef(name, bed):
    global fehler
    print(("OK    " if bed else "FEHLER") + "  " + name)
    if not bed:
        fehler += 1
        print("   letzte Seite:", re.sub(r"\s+", " ", re.sub("<[^>]+>", " ", letzte))[-700:])

def formular(html):
    f = Formular(); f.feed(html); return f

def sql(s):
    return subprocess.run(["mysql", "-uroot", "--default-character-set=utf8mb4", "-N", "munus_test", "-e", s],
                          capture_output=True, text=True).stdout.strip()

sql("DELETE FROM Fehlversuche; DELETE FROM Anmeldung;")

person = {"PNN": "Beispiel", "PVN": "Jona", "PGT": "20141231", "PGS": "weiblich", "PRL": "FEG - Freie evangelische Gemeinde",
          "AST": "Lindenweg", "ANR": "12", "APL": "77777", "AOR": "Musterstadt", "EMA": "jona@example.org",
          "HIN": "Notfall: Pat Beispiel, 0171 1234567"}

# 1. GET wie bisher
g = hol("formular.php", dict(fz=1001, **person))
f = formular(g)
pruef("GET: Nachname vorbelegt", f.felder.get("nachname") == "Beispiel")
pruef("GET: Hinweis vorbelegt", f.felder.get("hinweis") == person["HIN"])
pruef("GET: Religion vorausgewählt", "<option selected='selected'>FEG - Freie evangelische Gemeinde</option>" in g)
pruef("GET: Geburtsjahr 2014", "2014" in g)
pruef("GET: kein Mitarbeiterstatus, kein ma_code", "<option>Mitarbeiter</option>" not in g and "ma_code" not in f.felder)
pruef("Hinweis bis 250 Zeichen", "name='hinweis' MAXLENGTH=250" in g)

# 2. POST liefert dasselbe Formular
p = hol("formular.php", post=dict(fz=1001, **person))
pruef("POST: gleiche Felder wie GET", formular(p).felder == f.felder)
pruef("Direktaufruf ohne Daten", "name='nachname' value=''" in hol("formular.php", {"fz": 1001}))

# 3. Mitarbeiteranmeldung
h = hol("formular.php", {"fz": 1001, "sp": "ma", "PNN": "Beispiel"})
pruef("ma ohne Code: Codeabfrage", "name='mc'" in h and "nachname" not in h and "value='Beispiel'" in h)
h = hol("formular.php", post={"fz": 1001, "sp": "ma", "mc": "FALSCH99"})
pruef("ma mit falschem Code: Hinweis", "Der Code ist nicht richtig" in h)
h = hol("formular.php", post={"fz": 1001, "sp": "ma", "mc": "muster-23", "PNN": "Beispiel", "PVN": "Alex"})
fm = formular(h)
pruef("ma mit richtigem Code (Schreibweise egal): Formular", fm.felder.get("ma_code") == "MUSTER23" and "<option>Mitarbeiter</option>" in h)
pruef("ma: Vorbelegung bleibt erhalten", fm.felder.get("vorname") == "Alex")
pruef("ma bei Freizeit ohne Code gesperrt", "keine Mitarbeiteranmeldung freigeschaltet" in hol("formular.php", {"fz": 1002, "sp": "ma"}))
pruef("anderer sp-Wert wird ignoriert", "name='status' value='Teilnehmer'" in hol("formular.php", {"fz": 1002, "sp": "xx"}))

# 4. Vollständige Mitarbeiteranmeldung (1001 hat Freizeitoptionen -> zusatzoption.php)
def durchlauf(seite, extra):
    """Formularschritte wie tools/test/anmeldung.py durchlaufen (Auswahl, Pflichtfelder, Haken)."""
    global letzte
    for _ in range(6):
        f = formular(seite)
        if not f.action:
            break
        daten = dict(f.felder)
        for name, opts in f.auswahl.items():
            if not daten.get(name):
                gueltig = [o for o in opts if o not in (None, "", "0", "-1", "Bitte auswählen")]
                daten[name] = gueltig[0] if gueltig else ""
        for k, v in STANDARD.items():
            if k in daten and daten[k] == "":
                daten[k] = v
        for k in list(daten):
            if k.lower().startswith(("datenschutz", "agb", "einverst", "teilnahmebed")):
                daten[k] = daten[k] or "on"
        daten.update(extra)
        seite = hol(f.action, post=daten)
    letzte = seite
    return seite

ende = durchlauf(h, {"status": "Mitarbeiter", "nachname": "Mitarbeiterin" if False else "Helfer", "vorname": "Alex"})
pruef("Mitarbeiteranmeldung gespeichert (Status 300)", sql("SELECT Anmeldung_Status_Person FROM Anmeldung WHERE Pers_Nachname='Helfer'") == "300")

# 5. Manipulation: Status Mitarbeiter ohne Code direkt an die Überprüfung (1002 ohne Optionen)
t = formular(hol("formular.php", {"fz": 1002}))
daten = dict(t.felders) if hasattr(t, "felders") else dict(t.felder)
daten.update(STANDARD); daten["status"] = "Mitarbeiter"; daten["geschlecht"] = "männlich"
r = hol(t.action, post=daten)
pruef("Manipulierter Status ohne Code abgewiesen", "nur mit einem gültigen Code" in r)

# 6. Teilnehmeranmeldung mit Hinweis aus der App, per POST gestartet
ende = durchlauf(hol("formular.php", post=dict(fz=1002, **person)), {"geschlecht": "weiblich"})
pruef("Teilnehmeranmeldung mit Hinweis gespeichert",
      sql("SELECT CONCAT(Anmeldung_Status_Person,'|',Anmeldung_Zusatz,'|',Pers_Religion) FROM Anmeldung WHERE Pers_Vorname='Jona'").startswith("100|Notfall: Pat Beispiel, 0171 1234567|"))

# 7. Bremse nach 10 Fehlversuchen
for i in range(10):
    hol("formular.php", post={"fz": 1001, "sp": "ma", "mc": "FALSCH%02d" % i})
pruef("Nach 10 Fehlversuchen gesperrt", "zu oft ein falscher Code" in hol("formular.php", post={"fz": 1001, "sp": "ma", "mc": "MUSTER23"}))
pruef("IP-Adresse nicht im Klartext gespeichert", "127.0.0.1" not in sql("SELECT GROUP_CONCAT(FV_Schluessel) FROM Fehlversuche"))
sql("DELETE FROM Fehlversuche;")

print("\nFehler:", fehler)
sys.exit(1 if fehler else 0)

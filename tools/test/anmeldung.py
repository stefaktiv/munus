"""Durchläuft die Online-Anmeldung wie ein Browser: Formular lesen, ausfüllen, absenden.
Aufruf: python3 -I anmeldung.py "<GET-Query für formular.php>" [Name] [Feld=Wert ...]"""
import sys, re, html, urllib.request, urllib.parse
from html.parser import HTMLParser

BASIS = "http://127.0.0.1:8088/"

class Formular(HTMLParser):
    def __init__(self):
        super().__init__(); self.action = None; self.felder = {}; self.select = None; self.auswahl = {}
        self.textarea = None
    def handle_starttag(self, tag, a):
        a = dict(a)
        if tag == "form" and self.action is None: self.action = a.get("action", "")
        if tag == "input":
            typ = (a.get("type") or "text").lower(); name = a.get("name")
            if not name: return
            if typ in ("checkbox", "radio"):
                if name not in self.felder or "checked" in a: self.felder[name] = a.get("value", "on")
            elif typ != "submit":
                self.felder[name] = a.get("value", "")
        if tag == "select": self.select = a.get("name"); self.auswahl[self.select] = []
        if tag == "option" and self.select:
            self.auswahl[self.select].append(a.get("value"))
            self._option = True
        if tag == "textarea": self.textarea = a.get("name"); self.felder[self.textarea] = ""
    def handle_data(self, d):
        if self.select and getattr(self, "_option", False):
            if self.auswahl[self.select][-1] is None: self.auswahl[self.select][-1] = d.strip()
            self._option = False
    def handle_endtag(self, tag):
        if tag == "select": self.select = None
        if tag == "textarea": self.textarea = None

STANDARD = {
    "nachname": "Beispiel", "vorname": "Kim", "strasse": "Teststraße", "hausnummer": "5", "plz": "77777",
    "ort": "Musterstadt", "email": "kim.beispiel@example.org", "geburtstag": "3", "geburtsmonat": "4",
    "geburtsjahr": "2014", "vorwahl": "0777", "rufnummer": "123456",
}

def abrufen(url, daten=None):
    req = urllib.request.Request(url, data=urllib.parse.urlencode(daten).encode() if daten is not None else None)
    with urllib.request.urlopen(req) as r:
        return r.read().decode("utf-8")

def main():
    query = sys.argv[1]
    extra = dict(x.split("=", 1) for x in sys.argv[2:])
    seite = abrufen(BASIS + "formular.php?" + query)
    for schritt in range(6):
        f = Formular(); f.feed(seite)
        titel = re.search(r"<title>(.*?)</title>", seite, re.S)
        fehler = re.findall(r'class="error_p">(.*?)</p>|<font color=#FF0000>(.*?)</font>', seite, re.S)
        print(f"--- Schritt {schritt}: {titel.group(1) if titel else '?'} -> {f.action}")
        for fe in fehler: print("   FEHLER:", html.unescape(" ".join(fe)).strip()[:200])
        if not f.action: return seite
        daten = dict(f.felder)
        for name, opts in f.auswahl.items():
            if not daten.get(name):
                gueltig = [o for o in opts if o not in (None, "", "0", "-1", "Bitte auswählen")]
                daten[name] = gueltig[0] if gueltig else ""
        for k, v in STANDARD.items():
            if k in daten and daten[k] == "": daten[k] = v
        for k in list(daten):
            if k.lower().startswith(("datenschutz", "agb", "einverst", "teilnahmebed")): daten[k] = daten[k] or "on"
        daten.update(extra)
        seite = abrufen(BASIS + f.action, daten)
    return seite

if __name__ == "__main__":
    s = main()
    print(re.sub(r"<[^>]+>", " ", s or "")[-1200:])

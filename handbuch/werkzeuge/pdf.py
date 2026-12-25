#!/usr/bin/env python3
"""
Handbuch zu Munus als PDF.

Nimmt dieselben Markdown-Dateien und dieselbe Reihenfolge wie die Website (zensical.toml) und
setzt sie mit WeasyPrint als druckfertiges PDF: Titelseite, Inhaltsverzeichnis mit
Seitenzahlen, jedes Kapitel auf einer neuen Seite, Lesezeichen für Kapitel und Abschnitte.

Aufruf (im Ordner des Handbuchs):
    python3 werkzeuge/pdf.py . Handbuch_Munus.pdf

Benötigt: Python ab 3.11, markdown, pymdown-extensions, beautifulsoup4, Pillow, weasyprint
und die Schrift „Liberation Sans“ (Paket fonts-liberation).
"""

import html
import io
import re
import sys
import tomllib
from datetime import date
from pathlib import Path

import markdown
from bs4 import BeautifulSoup
from PIL import Image
from weasyprint import HTML

ERWEITERUNGEN = ["abbr", "admonition", "attr_list", "def_list", "md_in_html", "tables", "toc",
                 "pymdownx.details", "pymdownx.keys", "pymdownx.superfences", "pymdownx.tabbed"]
EINSTELLUNGEN = {"pymdownx.tabbed": {"alternate_style": True}, "toc": {"permalink": False}}

# Bildschirmfotos sind mit doppelter Auflösung aufgenommen. Für den Druck genügt eine Breite
# von 1600 Bildpunkten (bei 16 cm Satzbreite gut 250 dpi).
BILDBREITE = 1600

TITEL_ADMONITION = {"note": "Hinweis", "info": "Info", "tip": "Tipp", "warning": "Achtung",
                    "danger": "Vorsicht", "example": "Beispiel"}


def seiten(nav):
    """Navigation aus zensical.toml in eine Liste (Teil, Datei) auflösen."""
    for eintrag in nav:
        for titel, ziel in eintrag.items():
            if isinstance(ziel, str):
                yield None, ziel
            else:
                for datei in ziel:
                    yield titel, datei


def kennung(datei: str) -> str:
    return "s-" + re.sub(r"[^a-z0-9]+", "-", datei.removesuffix(".md").lower()).strip("-")


class Bilder:
    """Verkleinert Bilder einmal in einen Zwischenordner und liefert den Pfad als file://-Adresse."""

    def __init__(self, ordner: Path):
        self.ordner = ordner
        ordner.mkdir(parents=True, exist_ok=True)
        self.fertig: dict[Path, str] = {}

    def __call__(self, datei: Path) -> str:
        if datei in self.fertig:
            return self.fertig[datei]
        bild = Image.open(datei)
        if bild.width > BILDBREITE:
            hoehe = round(bild.height * BILDBREITE / bild.width)
            bild = bild.resize((BILDBREITE, hoehe), Image.LANCZOS)
        if bild.mode == "P" and "transparency" in bild.info:
            bild = bild.convert("RGBA")
        durchsichtig = bild.mode in ("RGBA", "LA") and bild.getchannel("A").getextrema()[0] < 255
        if durchsichtig:
            # Bilder mit Transparenz (Logo) bleiben PNG
            ziel = self.ordner / f"{len(self.fertig):03d}-{datei.stem}.png"
            bild.save(ziel, "PNG")
        else:
            # Bildschirmfotos als JPEG: WeasyPrint übernimmt JPEG unverändert, PNG dagegen
            # als unkomprimierte Pixel. Das PDF wird dadurch deutlich kleiner.
            ziel = self.ordner / f"{len(self.fertig):03d}-{datei.stem}.jpg"
            bild.convert("RGB").save(ziel, "JPEG", quality=90, subsampling=0, optimize=True)
        self.fertig[datei] = ziel.resolve().as_uri()
        return self.fertig[datei]


def kapitel_html(pfad: Path, datei: str, sid: str, bekannte: dict, bilder: Bilder) -> str:
    text = pfad.read_text(encoding="utf-8")
    text = re.sub(r"^---\n.*?\n---\n", "", text, flags=re.S)  # Vorspann entfernen
    md = markdown.Markdown(extensions=ERWEITERUNGEN, extension_configs=EINSTELLUNGEN)
    soup = BeautifulSoup(md.convert(text), "html.parser")

    # Anker je Kapitel eindeutig machen
    for tag in soup.find_all(id=True):
        tag["id"] = f"{sid}--{tag['id']}"

    # Bilder: verkleinert und als Datei einbinden
    for img in soup.find_all("img"):
        src = img.get("src", "")
        if not src.startswith(("http:", "https:", "data:")):
            img["src"] = bilder((pfad.parent / src).resolve())

    # Verweise zwischen Kapiteln auf Sprungmarken im PDF umstellen
    for a in soup.find_all("a", href=True):
        href = a["href"]
        if href.startswith("#"):
            a["href"] = f"#{sid}--{href[1:]}"
        elif not href.startswith(("http:", "https:", "mailto:")):
            ziel_datei, _, anker = href.partition("#")
            gesamt = (Path(datei).parent / ziel_datei).as_posix()
            while re.search(r"[^/]+/\.\./", gesamt):
                gesamt = re.sub(r"[^/]+/\.\./", "", gesamt, count=1)
            if gesamt in bekannte:
                a["href"] = f"#{bekannte[gesamt]}--{anker}" if anker else f"#{bekannte[gesamt]}"

    # Reiter (=== "Webspace" …) im Druck untereinander, jeweils mit Überschrift
    for satz in soup.select("div.tabbed-set"):
        namen = [label.get_text(" ", strip=True) for label in satz.select(".tabbed-labels > label")]
        bloecke = satz.select(".tabbed-content > .tabbed-block")
        neu = soup.new_tag("div", attrs={"class": "reiter"})
        for name, block in zip(namen, bloecke):
            kopf = soup.new_tag("p", attrs={"class": "reiter-titel"})
            kopf.string = name
            neu.append(kopf)
            block.name = "div"
            block["class"] = "reiter-inhalt"
            neu.append(block)
        satz.replace_with(neu)

    # Hinweiskästen ohne eigenen Titel bekommen einen deutschen
    for kasten in soup.select("div.admonition"):
        if not kasten.select_one(".admonition-title"):
            art = next((k for k in kasten["class"] if k in TITEL_ADMONITION), "note")
            titel = soup.new_tag("p", attrs={"class": "admonition-title"})
            titel.string = TITEL_ADMONITION[art]
            kasten.insert(0, titel)

    # Karten der Startseite (Verweise auf die Teile) und Hinweise nur für die Website
    # braucht das PDF nicht
    for weg in soup.select("div.grid.cards, .nur-web"):
        weg.decompose()

    return str(soup)


def main() -> int:
    quelle = Path(sys.argv[1]).resolve()
    ziel = Path(sys.argv[2]).resolve()
    konf = tomllib.loads((quelle / "zensical.toml").read_text(encoding="utf-8"))["project"]
    docs = quelle / konf.get("docs_dir", "docs")
    liste = list(seiten(konf["nav"]))
    bekannte = {d: kennung(d) for _, d in liste}
    bilder = Bilder(quelle / "site-pdf" / "bilder")
    stand = sys.argv[3] if len(sys.argv) > 3 else date.today().strftime("%d.%m.%Y")

    titelseite, verzeichnis, inhalt = "", [], []
    letzter_teil = object()
    for teil, datei in liste:
        sid = bekannte[datei]
        teil_html = kapitel_html(docs / datei, datei, sid, bekannte, bilder)
        if datei == "index.md":
            titelseite = teil_html
            continue
        if teil != letzter_teil:
            tid = "t-" + re.sub(r"[^a-z0-9]+", "-", (teil or "anhang").lower()).strip("-")
            name = teil or "Anhang"
            if teil:
                inhalt.append(f'<section class="teil" id="{tid}"><h1 class="teil">{html.escape(teil)}</h1></section>')
            verzeichnis.append(f'<li class="vz-teil"><a href="#{tid if teil else sid}">{html.escape(name)}</a></li>')
            letzter_teil = teil
        soup = BeautifulSoup(teil_html, "html.parser")
        h1 = soup.find("h1")
        titel = h1.get_text(" ", strip=True) if h1 else datei
        if h1:
            h1["id"] = sid
            if not teil:
                h1["class"] = "oberste"  # z. B. Anhang: eigenes Lesezeichen auf oberster Ebene
        abschnitte = [(h2["id"], h2.get_text(" ", strip=True)) for h2 in soup.find_all("h2") if h2.get("id")]
        if teil:
            unter = "".join(f'<li class="vz-abschnitt"><a href="#{i}">{html.escape(t)}</a></li>' for i, t in abschnitte)
            verzeichnis.append(f'<li class="vz-kapitel"><a href="#{sid}">{html.escape(titel)}</a>'
                               + (f"<ul>{unter}</ul>" if unter else "") + "</li>")
        inhalt.append(f'<section class="kapitel">{soup}</section>')

    seite = VORLAGE.format(
        titel=html.escape(konf["site_name"]),
        stand=html.escape(stand),
        titelseite=titelseite,
        verzeichnis="\n".join(verzeichnis),
        inhalt="\n".join(inhalt),
    )
    (quelle / "site-pdf").mkdir(exist_ok=True)
    (quelle / "site-pdf" / "handbuch.html").write_text(seite, encoding="utf-8")
    HTML(string=seite, base_url=str(docs)).write_pdf(ziel)
    print(f"{ziel}: {ziel.stat().st_size // 1024} KB")
    return 0


VORLAGE = """<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<title>{titel}</title>
<meta name="author" content="Munus">
<meta name="description" content="Handbuch zu Munus 2, Stand {stand}">
<style>
@page {{
  size: A4; margin: 22mm 20mm 20mm 22mm;
  @top-left {{ content: string(kapitel); font-size: 8.5pt; color: #6b6255; }}
  @top-right {{ content: "Munus – Handbuch"; font-size: 8.5pt; color: #6b6255; }}
  @bottom-right {{ content: counter(page); font-size: 9pt; color: #6b6255; }}
  @bottom-left {{ content: "Stand {stand}"; font-size: 8.5pt; color: #9a9184; }}
}}
@page titel {{ @top-left {{ content: none; }} @top-right {{ content: none; }} @bottom-right {{ content: none; }} @bottom-left {{ content: none; }} }}
@page leer {{ @top-left {{ content: none; }} @top-right {{ content: none; }} }}
html {{ font-family: "Liberation Sans", "DejaVu Sans", Arial, sans-serif; font-size: 10pt; line-height: 1.45; color: #1f1a12; }}
body {{ margin: 0; }}
a {{ color: #8a6420; text-decoration: none; }}
h1, h2, h3, h4 {{ color: #1f1a12; line-height: 1.2; break-after: avoid; }}
h1 {{ font-size: 21pt; margin: 0 0 10pt; padding-bottom: 6pt; border-bottom: 2pt solid #8a6420; string-set: kapitel content(text); bookmark-level: 2; }}
h2 {{ font-size: 14pt; margin: 18pt 0 6pt; bookmark-level: 3; }}
h3 {{ font-size: 11.5pt; margin: 14pt 0 4pt; bookmark-level: none; }}
h4, h5, h6 {{ bookmark-level: none; }}
h1.oberste {{ bookmark-level: 1; }}
p, li {{ orphans: 3; widows: 3; }}
code {{ font-family: "Liberation Mono", "DejaVu Sans Mono", monospace; font-size: 8.8pt; background: #f4efe4; padding: 0 2pt; border-radius: 2pt; }}
pre {{ background: #f4efe4; border: 0.5pt solid #e1d8c6; border-radius: 3pt; padding: 6pt 8pt; white-space: pre-wrap; word-break: break-all; break-inside: avoid; }}
pre code {{ background: none; padding: 0; }}
img {{ max-width: 100%; height: auto; }}
img.bild {{ display: block; margin: 8pt 0; border: 0.5pt solid #cfc6b6; break-inside: avoid; max-height: 205mm; object-fit: contain; }}
p:has(> img.bild) {{ break-inside: avoid; }}
table {{ border-collapse: collapse; width: 100%; margin: 8pt 0; font-size: 8.8pt; }}
th, td {{ border-bottom: 0.5pt solid #d9d0c0; padding: 3pt 5pt; text-align: left; vertical-align: top; }}
th {{ background: #f4efe4; }}
tr {{ break-inside: avoid; }}
thead {{ display: table-header-group; }}
.admonition {{ border-left: 3pt solid #8a6420; background: #faf6ee; padding: 2pt 9pt 4pt; margin: 9pt 0; break-inside: avoid; }}
.admonition-title {{ font-weight: bold; margin: 4pt 0 2pt; }}
.admonition.tip {{ border-color: #1f9d7a; background: #eff8f4; }}
.admonition.info {{ border-color: #2b7bb9; background: #eef5fb; }}
.admonition.warning {{ border-color: #d08a00; background: #fdf5e6; }}
.admonition.danger {{ border-color: #c0392b; background: #fbeeec; }}
.admonition.example {{ border-color: #7a5bc0; background: #f4f0fb; }}
.reiter-titel {{ font-weight: bold; color: #8a6420; margin: 10pt 0 2pt; border-bottom: 0.5pt solid #e1d8c6; }}
.reiter-inhalt {{ margin-left: 8pt; }}
.widmung {{ text-align: center; font-style: italic; margin: 14pt 0; }}
section.kapitel {{ break-before: page; }}
section.teil {{ break-before: page; page: leer; padding-top: 85mm; text-align: center; }}
h1.teil {{ font-size: 26pt; border: none; color: #8a6420; string-set: kapitel ""; bookmark-level: 1; }}

/* Titelseite */
section.titelseite {{ page: titel; text-align: center; padding-top: 30mm; }}
section.titelseite img.logo-start {{ width: 55mm; margin: 0 auto 12mm; display: block; }}
section.titelseite h1 {{ border: none; font-size: 30pt; string-set: kapitel ""; bookmark-level: 1; }}
section.titelseite p {{ max-width: 135mm; margin: 6pt auto; font-size: 11pt; }}
section.titelseite .stand {{ margin-top: 16mm; color: #6b6255; }}
section.titelseite .admonition {{ text-align: left; max-width: 135mm; margin: 14mm auto 0; }}

/* Inhaltsverzeichnis */
section.verzeichnis {{ break-before: page; }}
section.verzeichnis h1 {{ bookmark-level: 1; }}
section.verzeichnis ul {{ list-style: none; margin: 0; padding: 0; }}
section.verzeichnis li a {{ color: #1f1a12; }}
section.verzeichnis li a::after {{ content: leader(".") target-counter(attr(href), page); color: #6b6255; }}
li.vz-teil {{ font-weight: bold; font-size: 12pt; margin: 12pt 0 4pt; }}
li.vz-teil a {{ color: #8a6420 !important; }}
li.vz-kapitel {{ font-weight: bold; margin: 5pt 0 1pt; }}
li.vz-abschnitt {{ font-weight: normal; font-size: 9pt; margin: 0 0 0 12pt; }}
</style>
</head>
<body>
<section class="titelseite">
{titelseite}
<p class="stand">Stand {stand}</p>
</section>
<section class="verzeichnis">
<h1>Inhalt</h1>
<ul>
{verzeichnis}
</ul>
</section>
{inhalt}
</body>
</html>
"""

if __name__ == "__main__":
    sys.exit(main())
